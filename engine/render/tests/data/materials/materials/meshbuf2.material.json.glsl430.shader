{
  "format": "factoria.shader/1",
  "engine": "0.55.0",
  "template": "1b17f85e66d62f33f6fb898f0b6ade923de7878e63787bba1e71c134113eaf73",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4930[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8078;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8078 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8078 = uv;\n    }\n    return _8078;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1608 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1647 = vec4(world_pos, 1.0);\n    float _1653 = dot(fa_mesh_fs_params[16], _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1675 = vec2(dot(fa_mesh_fs_params[14], _1647), dot(fa_mesh_fs_params[15], _1647)) / vec2(_1653);\n    int _1679 = int(fa_mesh_fs_params[18].x);\n    int _1683 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1679 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1759 = fa_cluster_texel(param);\n    return ivec2(int(_1759.x), int(_1759.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6859 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6888 = fa_cluster_lookup(param);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8062 = fa_linear_to_srgb(param);\n        c = _8062;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8070 = fa_srgb_to_linear(param_1);\n            c = _8070;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _553;\n    if (i.front_facing)\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    vec3 _577 = normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    vec3 _604 = normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    vec3 _607;\n    if (i.front_facing)\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8210 = fa_tex_fix(param_2, param_3);\n    vec4 _10733 = base_t;\n    _10733.x = _8210.x;\n    _10733.y = _8210.y;\n    _10733.z = _8210.z;\n    base_t = _10733;\n    vec4 _8224 = (_10733 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10460 = i.world_normal;\n    vec2 _10483 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8259 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8259 * 2.0) - vec3(1.0);\n        bool _8266 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8273;\n        if (_8266)\n        {\n            _8273 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8273 = _8266;\n        }\n        if (_8273)\n        {\n            _10483 = m.xy;\n        }\n        else\n        {\n            vec3 _8282 = m;\n            vec2 _8284 = _8282.xy * fa_mesh_fs_params[6].x;\n            vec3 _10741 = _8282;\n            _10741.x = _8284.x;\n            _10741.y = _8284.y;\n            m = _10741;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10741;\n            _10460 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8314 = fa_tex_fix(param_12, param_13);\n    vec4 _10744 = mrt;\n    _10744.x = _8314.x;\n    _10744.y = _8314.y;\n    _10744.z = _8314.z;\n    mrt = _10744;\n    vec4 _8344 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8344.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8355 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8387 = fa_tex_fix(param_20, param_21);\n    float _10465 = fa_mesh_fs_params[20].x;\n    float _10466 = fa_mesh_fs_params[20].y;\n    float _10469 = fa_mesh_fs_params[20].z;\n    float _10468 = fa_mesh_fs_params[21].w;\n    float _10471 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10465 *= _8355.y;\n            _10466 *= _8355.z;\n            _10468 *= _8344.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10469 *= mrt.x;\n            _10471 *= mrt.w;\n        }\n    }\n    return Surface(_8224.xyz, _8224.w, _10460, clamp(fa_mesh_fs_params[5].x * _8314.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8314.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8355.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8387), _10465, _10466, fa_mesh_fs_params[21].xyz, _10468, _10469, fa_mesh_fs_params[20].w, _10471, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10483);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1839 = rect.zw - rect.xy;\n    vec2 _1843 = _1839 * atlas;\n    vec2 _1847 = ddx * _1843;\n    vec2 _1851 = ddy * _1843;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1839), clamp(0.5 * log2(max(max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1884 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    vec3 _1897 = dFdx(world_pos);\n    vec3 _1900 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1904 = fa_cluster_texel(param);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1918;\n    vec4 _1922 = fa_light_texel(param_1);\n    vec2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    vec4 _1934 = fa_light_texel(param_2);\n    float _1935 = _1934.x;\n    int _1941 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    vec3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        vec4 _1980 = fa_light_texel(param_4);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        vec4 _1995 = fa_light_texel(param_5);\n        int param_6 = _1975 + 1;\n        vec4 _2000 = fa_light_texel(param_6);\n        int param_7 = _1975 + 2;\n        vec4 _2005 = fa_light_texel(param_7);\n        vec3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        vec3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        vec3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = clamp(dot(geo_normal, normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        vec2 _2091 = vec2(_2013 + 0.5, 0.5 - _2020);\n        vec2 _2101 = vec2(dot(_2008, _1897), dot(_2015, _1897));\n        vec2 _2111 = vec2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        vec4 _2116 = fa_light_texel(param_8);\n        int param_9 = _1975 + 3;\n        vec4 _2121 = fa_light_texel(param_9);\n        int param_10 = _1975 + 4;\n        vec4 _2126 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            vec4 param_11 = _2121;\n            vec2 param_12 = _2091;\n            vec2 param_13 = _1925;\n            vec2 param_14 = _2101;\n            vec2 param_15 = _2111;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2162 = fa_dc_to_linear(param_16);\n                vec4 _10560 = tx;\n                _10560.x = _2162.x;\n                _10560.y = _2162.y;\n                _10560.z = _2162.z;\n                tx = _10560;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            vec4 param_17 = _2126;\n            vec2 param_18 = _2091;\n            vec2 param_19 = _1925;\n            vec2 param_20 = _2101;\n            vec2 param_21 = _2111;\n            vec4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1935 > 1.5)\n            {\n                vec3 param_22 = _2206.xyz;\n                vec3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            vec3 _2225 = (_2210 * 2.0) - vec3(1.0);\n            vec2 _2230 = _2225.xy * _1980.y;\n            vec3 _2252 = (normalize(_2008) * _2230.x) + (normalize(_2015) * _2230.y);\n            vec3 _2255 = normalize(normal);\n            normal = normalize(mix(_2255, normalize((_2255 * max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), vec3(clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4855 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10369 = false;\n    float _10370 = 1.0;\n    float _10371 = 1.0;\n    float _10372 = 1.0;\n    float _10373 = 0.0;\n    float _10374 = 0.0;\n    float _10375 = 0.0;\n    float _10376 = 0.0;\n    float _10378 = 1.0;\n    bool _10379 = false;\n    vec3 _10380 = vec3(0.0);\n    float _10381 = 1.0;\n    float _10382 = 1.0;\n    float _10383 = 1.0;\n    float _10384 = 0.0;\n    float _10385 = 0.0;\n    vec3 _10386 = vec3(1.0, 0.0, 0.0);\n    vec3 _10387 = vec3(0.0, 0.0, 1.0);\n    float _10388 = 1.0;\n    float _10389 = 1.0;\n    bool _10390 = false;\n    float _10391 = 0.0;\n    vec3 _10392 = vec3(1.0, 0.0, 0.0);\n    float _10393 = 0.0;\n    float _10394 = 0.0;\n    vec3 _10395 = vec3(1.0);\n    float _10396 = 0.0;\n    float _5014 = clamp(s.specular, 0.0, 1.0);\n    float _5018 = clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(min(vec3(_5040 * _5040) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5014, s.albedo, vec3(metallic));\n        _10370 = mix(_5014, 1.0, metallic);\n        _10369 = true;\n    }\n    float _5067 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10373 = _5067;\n        _10374 = _5075;\n        float _5082 = _5075 * _5075;\n        _10375 = _5082;\n        _10376 = _5082 * _5082;\n        float _5094 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10378 = _5094;\n        _10371 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10369 = true;\n    }\n    vec3 _5113 = max(s.sheen_color, vec3(0.0));\n    float _5122 = max(_5113.x, max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10379 = true;\n        _10380 = _5113;\n        _10381 = _5130;\n        _10382 = _5130 * _5130;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10384 = _5147;\n        _10383 = 1.0 - min(_5122 * _5147, 1.0);\n        _10369 = true;\n    }\n    _10372 = _10371 * _10383;\n    float _5166 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        vec3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5193 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5193.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5193.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5193.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5197 = t;\n        vec3 _5198 = normalize(_5197);\n        t = _5198;\n        vec3 _5223 = normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10386 = _5223;\n        _10387 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10388 = _5241 ? _5239 : _5233;\n        _10389 = _5241 ? _5233 : _5239;\n        _10385 = _5166;\n        _10369 = true;\n    }\n    float _5258 = clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        vec3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5288 = t_1;\n        vec3 _5289 = normalize(_5288);\n        t_1 = _5289;\n        vec3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10392 = normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10392 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10390 = true;\n        _10391 = _5258;\n        _10393 = clamp(s.hair_shift, -1.0, 1.0);\n        _10394 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10395 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10396 = clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10369 = true;\n    }\n    return FaLayers(_10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, i.world_normal, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, _10392, _10393, _10394, _10395, _10396);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4022 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4022;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4668 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4673 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4668;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4668;\n        }\n    }\n    bool _4724 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4755 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4042 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    vec2 e = vec2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8525 = fa_light_texel(param_3);\n    bool _8528 = _8525.z < 0.5;\n    bool _8536;\n    if (!_8528)\n    {\n        _8536 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8536 = _8528;\n    }\n    if (_8536)\n    {\n        return vec3(0.0);\n    }\n    float _8543 = max(_8510.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8546 = _8515.xyz;\n    vec3 _8550 = _8510.xyz;\n    vec3 _8554 = (fa_world_pos - _8550) / vec3(_8543);\n    vec3 _8563 = min(_8554 + vec3(0.5), (_8546 - vec3(0.5)) - _8554);\n    float _8572 = min(_8563.x, min(_8563.y, _8563.z));\n    if (!(_8572 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8587 = _8546 - vec3(1.0);\n    vec3 _8588 = clamp(_8554, vec3(0.0), _8587);\n    vec3 _8596 = min(floor(_8588), max(_8546 - vec3(2.0), vec3(0.0)));\n    vec3 _8600 = _8588 - _8596;\n    vec3 _8611 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8543));\n    int _8616 = int(_8520.y + 0.5);\n    float _8621 = 0.3257350027561187744140625 * n.y;\n    float _8625 = 0.3257350027561187744140625 * n.z;\n    float _8629 = 0.3257350027561187744140625 * n.x;\n    float _8636 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8643 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8652 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8659 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8672 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8679 = 8 + int(_8525.w);\n    float _8706;\n    float _8719;\n    float _8733;\n    for (int k = 0; k < _8679; k++)\n    {\n        float _8692 = float(k & 1);\n        float _8696 = float((k >> 1) & 1);\n        float _8700 = float((k >> 2) & 1);\n        if (_8692 > 0.5)\n        {\n            _8706 = _8600.x;\n        }\n        else\n        {\n            _8706 = 1.0 - _8600.x;\n        }\n        if (_8696 > 0.5)\n        {\n            _8719 = _8600.y;\n        }\n        else\n        {\n            _8719 = 1.0 - _8600.y;\n        }\n        if (_8700 > 0.5)\n        {\n            _8733 = _8600.z;\n        }\n        else\n        {\n            _8733 = 1.0 - _8600.z;\n        }\n        float _8743 = (_8706 * _8719) * _8733;\n        if (!(_8743 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8756 = min(_8596 + vec3(_8692, _8696, _8700), _8587);\n        int _8776 = int(((_8520.x + _8756.x) + (_8515.x * (_8756.y + (_8515.y * _8756.z)))) + 0.5);\n        vec2 _8791 = vec2(float(_8776 % _8616) * 10.0, 1024.0 + (float(_8776 / _8616) * 11.0));\n        vec2 param_4 = _8791 + vec2(9.5, 10.5);\n        vec4 _8799 = fa_gi_fetch(param_4);\n        bool _8802 = _8799.y < 0.5;\n        bool _8811;\n        if (!_8802)\n        {\n            _8811 = _8799.x > _8525.y;\n        }\n        else\n        {\n            _8811 = _8802;\n        }\n        if (_8811)\n        {\n            continue;\n        }\n        vec3 _8823 = _8611 - (_8550 + (_8756 * _8543));\n        float _8826 = length(_8823);\n        vec3 _8832 = _8823 / vec3(max(_8826, 9.9999997473787516355514526367188e-05));\n        float _8842 = max(9.9999997473787516355514526367188e-05, (dot(-_8832, n) + 1.0) * 0.5);\n        float w = _8743 * (_8842 * _8842);\n        vec3 param_5 = _8832;\n        vec2 param_6 = (_8791 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8861 = fa_gi_fetch(param_6);\n        float _8868 = _8826 / max(_8520.z, 9.9999997473787516355514526367188e-05);\n        float _8871 = _8861.x;\n        if (_8868 > _8871)\n        {\n            float _8884 = max(_8861.y - (_8871 * _8871), 0.0);\n            float _8889 = _8868 - _8871;\n            float _8898 = _8884 / max(_8884 + (_8889 * _8889), 9.9999999600419720025001879548654e-13);\n            w *= ((_8898 * _8898) * _8898);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8791 + vec2(0.5, 10.5);\n        vec2 param_8 = _8791 + vec2(1.5, 10.5);\n        vec2 param_9 = _8791 + vec2(2.5, 10.5);\n        vec2 param_10 = _8791 + vec2(3.5, 10.5);\n        vec2 param_11 = _8791 + vec2(4.5, 10.5);\n        vec2 param_12 = _8791 + vec2(5.5, 10.5);\n        vec2 param_13 = _8791 + vec2(6.5, 10.5);\n        vec2 param_14 = _8791 + vec2(7.5, 10.5);\n        vec2 param_15 = _8791 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8621)) + (fa_gi_fetch(param_9).xyz * _8625)) + (fa_gi_fetch(param_10).xyz * _8629)) + (fa_gi_fetch(param_11).xyz * _8636)) + (fa_gi_fetch(param_12).xyz * _8643)) + (fa_gi_fetch(param_13).xyz * _8652)) + (fa_gi_fetch(param_14).xyz * _8659)) + (fa_gi_fetch(param_15).xyz * _8672)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8572 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9023;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9023 = _8525.x;\n    }\n    else\n    {\n        _9023 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8520.w * _9023);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9047 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9052 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9057 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9057) && (k < 8); k++)\n    {\n        int param = _9052 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9047;\n        vec3 _9082 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9087 = param_3 * left;\n        acc += (_9082 * _9087);\n        left -= _9087;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9116 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9116;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9158 = vec4(fa_world_pos, 1.0);\n        vec2 _9177 = vec2(dot(fa_mesh_fs_params[26], _9158), dot(fa_mesh_fs_params[27], _9158)) / vec2(max(dot(fa_mesh_fs_params[28], _9158), 9.9999997473787516355514526367188e-05));\n        float _9186;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9186 = (_9177.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9186 = 0.5 - (_9177.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9177.x * 0.5) + 0.5, _9186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _870 = (c - (ru * hx)) - p;\n        vec3 _876 = ru * (2.0 * hx);\n        float _882 = max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    vec3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    vec3 _970 = q - c;\n    vec2 xy = vec2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = atan(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1023 = fa_light_base(param);\n    bool _1027 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1023;\n    vec4 _1031 = fa_light_texel(param_1);\n    int param_2 = _1023 + 1;\n    vec4 _1036 = fa_light_texel(param_2);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    vec3 l;\n    if (_1053)\n    {\n        l = normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            vec4 _1067 = fa_light_texel(param_3);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                vec4 _1077 = fa_light_texel(param_4);\n                int param_5 = _1023 + 5;\n                vec4 _1082 = fa_light_texel(param_5);\n                vec2 param_6 = _1067.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1112 = _1031.xyz;\n        vec3 _1114 = _1112 - world_pos;\n        vec3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = max(_1117 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1023 + 4;\n            vec4 _1141 = fa_light_texel(param_9);\n            int param_10 = _1023 + 5;\n            vec4 _1146 = fa_light_texel(param_10);\n            int param_11 = _1023 + 6;\n            vec4 _1151 = fa_light_texel(param_11);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            vec3 _1159 = normalize(fa_light_texel(param_12).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            vec3 r = vec3(0.0);\n            vec3 _1178 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            vec3 param_13 = _1112;\n            vec3 param_14 = _1159;\n            vec3 param_15 = _1141.xyz;\n            vec3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / vec3(max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            vec4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            vec4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            vec4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5)\n            {\n                vec3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                vec3 _1329 = fa_light_texel(param_25).xyz;\n                vec3 _1333 = fa_light_texel(param_26).xyz;\n                vec3 _1342 = vec3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                vec3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1373 = vec2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / vec2(max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                vec2 param_31 = _1307.xy + (vec2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1023 + 7;\n            vec4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                vec2 param_37 = _1407.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                vec4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1023 + 7;\n                vec4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    vec4 _1476 = fa_light_texel(param_44);\n                    vec3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    vec4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1023 + 5;\n                    vec4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        vec3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / max(dot(_1498, _1480) * (sqrt(max(1.0 - (_1505 * _1505), 0.0)) / max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1454.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        vec2 param_49 = _1459.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1480;\n                        vec3 param_52 = _1485.xyz;\n                        vec3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10357 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10357 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10357, atten, 1.0, dist, _1590);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2346 = fa_shadows[24].w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2429 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2435 = vec2(cos(_2429), sin(_2429));\n    vec2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2482));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = clamp(((max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2579));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2625 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2630 = clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = min(_2636 / max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2649 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2649 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2674 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < fa_shadows[ci * 1 + 16].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2726 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2726 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2674.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2644, 3.0)) * 0.5) / _2625;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(fa_shadows[25].x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3212 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3231 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3119 - (fa_shadow_split_at(param_7) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3399 = vec4(fa_world_pos, 1.0);\n        float _3405 = dot(fa_mesh_fs_params[28], _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3424 = vec2(dot(fa_mesh_fs_params[26], _3399), dot(fa_mesh_fs_params[27], _3399)) / vec2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                vec4 _3492 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3429, _3433) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3541 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3564 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2784 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2804 = fa_light_texel(param);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    vec4 _2818 = fa_light_texel(param_1);\n    int param_2 = _2814 + 1;\n    vec4 _2823 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - fa_shadows[27].xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    vec4 _2881 = fa_light_texel(param_6);\n    int param_7 = _2867 + 4;\n    vec4 _2886 = fa_light_texel(param_7);\n    int param_8 = _2867 + 5;\n    vec4 _2891 = fa_light_texel(param_8);\n    float _2903 = _2891.x * max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = min(sqrt(1.0 - (_2931 * _2931)) / max(abs(dot(n, world - lpos)) / max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    vec4 _2975 = vec4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    vec2 _2997 = vec2(dot(fa_light_texel(param_4), _2975), dot(fa_light_texel(param_5), _2975)) / vec2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    vec2 param_9 = _2997;\n    vec4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * min(_2950, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3621 = fa_light_texel(param);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3647 = vec4(world, 1.0);\n            float _3652 = dot(fa_mesh_fs_params[28], _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3669 = vec2(dot(fa_mesh_fs_params[26], _3647), dot(fa_mesh_fs_params[27], _3647)) / vec2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    ivec2 _3719 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3730 = clamp(ivec2(vec2(_3674, _3678) * fa_mesh_fs_params[24].zw), ivec2(0), _3719 - ivec2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3749 = texelFetch(fa_screen_tex_fa_shadow_smp, _3730, 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3730 + ivec2(-1);\n                        ivec2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3788;\n                        ivec2 param_7 = _3730 + ivec2(0, -1);\n                        ivec2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3803;\n                        ivec2 param_13 = _3730 + ivec2(1, -1);\n                        ivec2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3818;\n                        ivec2 param_19 = _3730 + ivec2(-1, 0);\n                        ivec2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3833;\n                        ivec2 param_25 = _3730 + ivec2(1, 0);\n                        ivec2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3848;\n                        ivec2 param_31 = _3730 + ivec2(-1, 1);\n                        ivec2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3863;\n                        ivec2 param_37 = _3730 + ivec2(0, 1);\n                        ivec2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3878;\n                        ivec2 param_43 = _3730 + ivec2(1);\n                        ivec2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6043 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6063 = fa_light_texel(param);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    vec3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        vec3 _6135 = _6110 + (l * (_6127 * len));\n        vec4 _6141 = vec4(_6135, 1.0);\n        float _6146 = dot(fa_mesh_fs_params[28], _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6164 = vec2(dot(fa_mesh_fs_params[26], _6141), dot(fa_mesh_fs_params[27], _6141)) / vec2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        vec4 _6234 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6169, _6173) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(fa_mesh_fs_params[29].xyz, _6135) + fa_mesh_fs_params[29].w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6169, 0.5 - _6168), min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10440 = _6940.color;\n    float _10441 = _6940.attenuation;\n    float _10442 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6);\n        _10442 = _6954;\n        _10440 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10441 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10442 = _6990;\n            _10440 *= _6990;\n        }\n    }\n    bool _7000 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10441 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10442 *= _7031;\n        _10440 *= _7031;\n    }\n    float _7044 = _10441;\n    float _7045 = _7044 * _6914;\n    _10441 = _7045;\n    vec3 _7049 = _10440;\n    vec3 _7050 = _7049 * _6914;\n    _10440 = _7050;\n    return LightSample(_6940.direction, _7050, _7045, _10442, _6940._distance, _6940.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7084 = v - (n * dot(v, n));\n    vec3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7151 = a * inversesqrt(_7133);\n    vec3 _7156 = b * inversesqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            vec3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7259;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7308 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7334 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7360 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7386 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7308;\n    vec3 param_1 = _7334;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7334;\n    vec3 param_7 = _7360;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7360;\n    vec3 param_13 = _7386;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7386;\n    vec3 param_19 = _7308;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7655 = bvec4(_7569);\n        vec4 param_16 = vec4(_7655.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7655.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7655.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7655.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            vec2 _10710 = sum;\n            _10710.y = _10710.y + _7666;\n            sum = _10710;\n        }\n        else\n        {\n            vec2 _10713 = sum;\n            _10713.x = _10713.x + _7666;\n            sum = _10713;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7690 = fa_light_base(param);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    vec4 _7712 = fa_light_texel(param_4);\n    int param_5 = _7690 + 5;\n    vec4 _7717 = fa_light_texel(param_5);\n    int param_6 = _7690 + 6;\n    vec4 _7722 = fa_light_texel(param_6);\n    float _7723 = _7722.w;\n    vec3 _7728 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(normalize(fa_light_texel(param_3).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return vec3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    vec3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    vec3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        vec3 _7795 = cross(_7753, -_7728);\n        vec3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        vec3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * inversesqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = max(_7769, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7833 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7833;\n    vec3 param_10 = n;\n    vec3 param_11 = _7728;\n    vec3 param_12 = _7833;\n    vec3 param_13 = n;\n    vec3 param_14 = _7753 * (_7755 * _7750);\n    vec3 param_15 = _7833;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7864;\n    vec2 param_21 = _7864 + vec2(64.0, 0.0);\n    vec4 _7874 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7723;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((vec3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5689 = max(dot(L.nc, l), 0.0);\n    float _5695 = max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7923;\n    if (L.sheen_on)\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7923);\n    vec3 _7936 = normalize(l + v);\n    int param = li;\n    vec3 _7947 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7956 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7936;\n        float param_8 = max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5757 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = max(_5757 * 0.25, 1.0);\n    float _5783 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * pow(sqrt(max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * pow(sqrt(max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5847 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4819 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = min(_4384, min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    vec3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4094, _4104)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    vec3 param = d;\n    vec2 _4181 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    vec2 param_4 = _4181;\n    vec3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    vec2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4177));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4437 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    vec4 _4549;\n    vec4 _4570;\n    vec4 _4584;\n    vec4 _4598;\n    vec4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4549 = fa_mesh_fs_params[47];\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4570 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4584 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4584 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4598 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4598 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4612 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4612 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4570;\n                vec4 param_2 = _4584;\n                vec4 param_3 = _4598;\n                vec4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5377), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5405, v), _5405), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5436 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5436.x) + (vec3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5506 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6356 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6360 = fa_xm_origin(param_1);\n    vec2 _6366 = (uv * _6356) - vec2(0.5);\n    vec2 _6369 = fract(_6366);\n    vec2 _6372 = floor(_6366);\n    vec2 param_2 = _6356;\n    vec2 param_3 = _6360;\n    vec2 param_4 = _6372;\n    vec2 param_5 = _6356;\n    vec2 param_6 = _6360;\n    vec2 param_7 = _6372 + vec2(1.0, 0.0);\n    vec2 param_8 = _6356;\n    vec2 param_9 = _6360;\n    vec2 param_10 = _6372 + vec2(0.0, 1.0);\n    vec2 param_11 = _6356;\n    vec2 param_12 = _6360;\n    vec2 param_13 = _6372 + vec2(1.0);\n    vec3 _6414 = vec3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6414), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6414), vec3(_6369.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6433 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6437 = clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6452));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6487 = fa_env_brdf(param, param_1);\n    vec3 _6511 = ((vec3(1.0) - clamp((f0 * _6487.x) + (vec3(f90) * _6487.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6511;\n    float _6517 = max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6575 = vec4(fa_world_pos, 1.0);\n    float _6580 = dot(fa_mesh_fs_params[28], _6575);\n    vec2 uv0 = vec2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6598 = vec2(dot(fa_mesh_fs_params[26], _6575), dot(fa_mesh_fs_params[27], _6575)) / vec2(_6580);\n        float _6606;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = vec2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6627 = fa_xm_size(param_2);\n        vec2 _6635 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6627);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6635), 0).w > 0.5)\n        {\n            int _6655 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    vec4 _6707 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6635 + vec2(float(dx), float(dy)), vec2(0.0), _6627 - vec2(1.0))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6522)\n    {\n        vec4 _6755 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(fa_mesh_fs_params[28], _6755);\n        uv = vec2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6777 = vec2(dot(fa_mesh_fs_params[26], _6755), dot(fa_mesh_fs_params[27], _6755)) / vec2(_6760);\n            float _6785;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = vec2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(fa_shadows[25].x + 0.5);\n    float _3301 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8094 = ivec2(frag) & ivec2(3);\n    int _8097 = _8094.x;\n    int _8100 = _8094.y;\n    int _8101 = _8100 & 1;\n    int _8114 = _8100 >> 1;\n    return (float((4 * ((2 * ((_8097 & 1) ^ _8101)) + _8101)) + ((2 * ((_8097 >> 1) ^ _8114)) + _8114)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8137 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8137)\n    {\n        vec3 param = c;\n        vec3 _8142 = fa_linear_to_srgb(param);\n        c = _8142;\n    }\n    float _8147 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8152;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8152 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8152 = 0.5;\n    }\n    c = floor((c * _8147) + vec3(_8152)) / vec3(_8147);\n    if (_8137)\n    {\n        vec3 param_2 = c;\n        vec3 _8178 = fa_srgb_to_linear(param_2);\n        c = _8178;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10014 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10014 = -_10014;\n    }\n    vec2 param = fa_uv;\n    vec2 _9291 = fa_retro_uv(param);\n    vec3 _9301 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface _9309 = fa_standard_surface(param_2);\n    vec3 _10045 = _9309.albedo;\n    float _10046 = _9309.alpha;\n    vec3 _10047 = _9309.normal;\n    float _10048 = _9309.metallic;\n    float _10049 = _9309.roughness;\n    float _10050 = _9309.occlusion;\n    vec3 _10051 = _9309.emission;\n    float _10052 = _9309.clearcoat;\n    float _10053 = _9309.clearcoat_roughness;\n    vec3 _10054 = _9309.sheen_color;\n    float _10055 = _9309.sheen_roughness;\n    float _10056 = _9309.anisotropy;\n    float _10057 = _9309.anisotropy_rotation;\n    float _10058 = _9309.specular;\n    float _10059 = _9309.ior;\n    vec3 _10060 = _9309.specular_color;\n    float _10061 = _9309.transmission;\n    float _10062 = _9309.thickness;\n    vec3 _10063 = _9309.attenuation_color;\n    float _10064 = _9309.attenuation_distance;\n    float _10065 = _9309.hair;\n    float _10066 = _9309.hair_shift;\n    float _10067 = _9309.hair_secondary_shift;\n    vec3 _10068 = _9309.hair_secondary_color;\n    float _10069 = _9309.hair_wrap;\n    vec2 _10070 = _9309.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface param_4 = _9309;\n    surface(param_3, param_4);\n    _10045 = param_4.albedo;\n    _10046 = param_4.alpha;\n    _10047 = param_4.normal;\n    _10048 = param_4.metallic;\n    _10049 = param_4.roughness;\n    _10050 = param_4.occlusion;\n    _10051 = param_4.emission;\n    _10052 = param_4.clearcoat;\n    _10053 = param_4.clearcoat_roughness;\n    _10054 = param_4.sheen_color;\n    _10055 = param_4.sheen_roughness;\n    _10056 = param_4.anisotropy;\n    _10057 = param_4.anisotropy_rotation;\n    _10058 = param_4.specular;\n    _10059 = param_4.ior;\n    _10060 = param_4.specular_color;\n    _10061 = param_4.transmission;\n    _10062 = param_4.thickness;\n    _10063 = param_4.attenuation_color;\n    _10064 = param_4.attenuation_distance;\n    _10065 = param_4.hair;\n    _10066 = param_4.hair_shift;\n    _10067 = param_4.hair_secondary_shift;\n    _10068 = param_4.hair_secondary_color;\n    _10069 = param_4.hair_wrap;\n    _10070 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10014;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10045 = param_7;\n    _10047 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10045;\n    }\n    else\n    {\n        vec3 _9349 = normalize(_10047);\n        float _9356 = clamp(_10048, 0.0, 1.0);\n        float _9360 = clamp(_10049, 0.0500000007450580596923828125, 1.0);\n        float _9364 = _9360 * _9360;\n        float _9368 = _9364 * _9364;\n        float _9373 = max(dot(_9349, _9301), 9.9999997473787516355514526367188e-05);\n        float _9379 = 1.0 - _9356;\n        float _9380 = clamp(_10061, 0.0, 1.0) * _9379;\n        vec3 _9389 = (_10045 * _9379) * (1.0 - _9380);\n        vec3 _9396 = mix(vec3(0.039999999105930328369140625), _10045, vec3(_9356));\n        vec3 f0 = _9396;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n        Surface param_10 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n        vec3 param_11 = _9349;\n        vec3 param_12 = _9301;\n        float param_13 = _9356;\n        float param_14 = _9360;\n        vec3 param_15 = _9396;\n        FaLayers _9412 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9349;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9389) * _10050;\n        if (_9412.on)\n        {\n            lit *= _9412.base_scale;\n        }\n        int _9434 = fa_cl_ndir + fa_cl_local;\n        float _9499;\n        for (int ln = 0; ln < _9434; ln++)\n        {\n            int param_17 = ln;\n            int _9447 = fa_cl_light(param_17);\n            int param_18 = _9447;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9447;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10014;\n            LightSample _9463 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9471 = max(dot(_9349, _9463.direction), 0.0);\n            float _9477 = _9463.attenuation * _9463.shadow;\n            vec3 _9482 = normalize(_9463.direction + _9301);\n            float _9487 = max(dot(_9349, _9482), 0.0);\n            float _9492 = max(dot(_9301, _9482), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9412.on)\n                {\n                    _9499 = _9412.f90;\n                }\n                else\n                {\n                    _9499 = 1.0;\n                }\n                int param_22 = _9447;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9349;\n                vec3 param_25 = _9301;\n                vec3 param_26 = _9389;\n                vec3 param_27 = f0;\n                float param_28 = _9499;\n                float param_29 = _9360;\n                float param_30 = _9373;\n                float param_31 = _9477;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9412.on)\n                {\n                    FaLayers param_32 = _9412;\n                    vec3 param_33 = area;\n                    int param_34 = _9447;\n                    vec3 param_35 = _9349;\n                    vec3 param_36 = _9301;\n                    vec3 param_37 = _9463.direction;\n                    float param_38 = _9373;\n                    float param_39 = _9477;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9412.on)\n                {\n                    FaLayers param_40 = _9412;\n                    vec3 param_41 = _9389;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9349;\n                    vec3 param_44 = _9301;\n                    vec3 param_45 = _9463.direction;\n                    vec3 param_46 = _9482;\n                    float param_47 = _9471;\n                    float param_48 = _9373;\n                    float param_49 = _9487;\n                    float param_50 = _9492;\n                    float param_51 = _9364;\n                    float param_52 = _9368;\n                    int param_53 = _9447;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9477));\n                }\n                else\n                {\n                    float _9601 = ((_9487 * _9487) * (_9368 - 1.0)) + 1.0;\n                    int param_54 = _9447;\n                    lit += (((_9389 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9492, 5.0))) * (((_9368 / ((3.1415927410125732421875 * _9601) * _9601)) * (0.5 / max(mix((2.0 * _9471) * _9373, _9471 + _9373, _9364), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9471))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9471 * _9477));\n                }\n            }\n        }\n        FaLayers param_55 = _9412;\n        vec3 param_56 = _9349;\n        vec3 param_57 = _9301;\n        vec3 param_58 = f0;\n        float param_59 = _9360;\n        float param_60 = _10050;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9380 > 0.0)\n        {\n            float _9680;\n            if (_9412.on)\n            {\n                _9680 = _9412.f90;\n            }\n            else\n            {\n                _9680 = 1.0;\n            }\n            float _9688;\n            if (_9412.on)\n            {\n                _9688 = _9412.base_scale;\n            }\n            else\n            {\n                _9688 = 1.0;\n            }\n            Surface param_61 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n            vec3 param_62 = _9349;\n            vec3 param_63 = _9301;\n            float param_64 = _9360;\n            vec3 param_65 = f0;\n            float param_66 = _9680;\n            float param_67 = _9688;\n            float param_68 = _9380;\n            float param_69 = fa_tr_blend;\n            vec3 _9712 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9712;\n        }\n        result = lit;\n    }\n    vec3 _9719 = result;\n    vec3 _9720 = _9719 + _10051;\n    result = _9720;\n    vec3 param_70 = _9720;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9729 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9736;\n    if (!_9729)\n    {\n        _9736 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9736 = _9729;\n    }\n    if (_9736)\n    {\n        vec3 _9745 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9751 = dot(_9745, fa_mesh_fs_params[9].xyz);\n        bool _9755 = fa_mesh_fs_params[9].w > 0.5;\n        float _9756;\n        if (_9755)\n        {\n            _9756 = _9751;\n        }\n        else\n        {\n            _9756 = length(_9745);\n        }\n        float _9768 = _9756 - fa_mesh_fs_params[8].x;\n        if (_9768 > 0.0)\n        {\n            float _9777 = fa_mesh_fs_params[7].w * _9768;\n            float tau = _9777 * _9777;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9793;\n                if (_9755)\n                {\n                    _9793 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9751);\n                }\n                else\n                {\n                    _9793 = fa_mesh_fs_params[0].y;\n                }\n                float _9814 = mix(_9793, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9756, 0.0, 1.0));\n                float _9818 = fa_world_pos.y - _9814;\n                float _9823 = _9814 - fa_mesh_fs_params[8].z;\n                float _9828 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9831 = _9823 <= 0.0;\n                bool _9832 = !_9831;\n                bool _9838;\n                if (_9832)\n                {\n                    _9838 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9838 = _9831;\n                }\n                float _9839;\n                if (_9838)\n                {\n                    _9839 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9839 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0));\n                }\n                bool _9866;\n                if (_9832)\n                {\n                    _9866 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9866 = _9831;\n                }\n                float _9867;\n                if (_9866)\n                {\n                    _9867 = fa_mesh_fs_params[8].y * _9823;\n                }\n                else\n                {\n                    _9867 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9892 = _9828 <= 0.0;\n                bool _9899;\n                if (!_9892)\n                {\n                    _9899 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9899 = _9892;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = fa_mesh_fs_params[8].y * _9828;\n                }\n                else\n                {\n                    _9900 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9828, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9927;\n                if (abs(_9818) < 0.001000000047497451305389404296875)\n                {\n                    _9927 = _9839;\n                }\n                else\n                {\n                    _9927 = (_9900 - _9867) / _9818;\n                }\n                tau += (_9768 * max(_9927, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9756 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9980 = 1.0 - fa_tr_blend;\n        result /= vec3(_9980);\n        _10046 *= _9980;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9997 = fa_retro_depth(param_72);\n        result = _9997;\n    }\n    fa_frag_color = vec4(result, _10046);\n}\n\n",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2332",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _331 = int(fa_skin[0].y);\n    if (_331 < 0)\n    {\n        return;\n    }\n    int param = _331;\n    vec4 _340 = fa_pal_texel(param);\n    int _346 = min(int(_340.x), 64);\n    int _350 = int(_340.y);\n    int _355 = max(int(_340.z), 1);\n    int _359 = int(_340.w);\n    int _362 = _359 & 1;\n    int _363 = 1 + _362;\n    int _367 = _363 + ((_359 >> 1) & 1);\n    if (gl_VertexID >= _350)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _406;\n    for (int i = 0; i < _346; i++)\n    {\n        int param_1 = (_331 + 1) + (i >> 1);\n        vec4 _401 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _406 = _401.xy;\n        }\n        else\n        {\n            _406 = _401.zw;\n        }\n        int _424 = ((int(_406.x) * _350) + gl_VertexID) * _367;\n        int param_2 = _424;\n        int param_3 = _355;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _406.y);\n        if (shading)\n        {\n            if (_362 != 0)\n            {\n                int param_4 = _424 + 1;\n                int param_5 = _355;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _406.y);\n            }\n            if ((_359 & 2) != 0)\n            {\n                int param_6 = _424 + _363;\n                int param_7 = _355;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _406.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _483 = tangent;\n    vec3 _485 = _483.xyz + dt;\n    tangent.x = _485.x;\n    tangent.y = _485.y;\n    tangent.z = _485.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _163 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _177;\n    if (!_163)\n    {\n        _177 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _177 = _163;\n    }\n    if (_177)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _517 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _628 = _517.uv;\n    VertexData param_6 = _517;\n    vertex(param_6);\n    _628 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _550 = fa_retro_snap(param_7);\n    vec2 param_8 = _628;\n    vec4 param_9 = _550;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _550;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4930[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8078;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8078 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8078 = uv;\n    }\n    return _8078;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1608 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1647 = vec4(world_pos, 1.0);\n    float _1653 = dot(fa_mesh_fs_params[16], _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1675 = vec2(dot(fa_mesh_fs_params[14], _1647), dot(fa_mesh_fs_params[15], _1647)) / vec2(_1653);\n    int _1679 = int(fa_mesh_fs_params[18].x);\n    int _1683 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1679 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1759 = fa_cluster_texel(param);\n    return ivec2(int(_1759.x), int(_1759.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6859 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6888 = fa_cluster_lookup(param);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8062 = fa_linear_to_srgb(param);\n        c = _8062;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8070 = fa_srgb_to_linear(param_1);\n            c = _8070;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _553;\n    if (i.front_facing)\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    vec3 _577 = normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    vec3 _604 = normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    vec3 _607;\n    if (i.front_facing)\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8210 = fa_tex_fix(param_2, param_3);\n    vec4 _10733 = base_t;\n    _10733.x = _8210.x;\n    _10733.y = _8210.y;\n    _10733.z = _8210.z;\n    base_t = _10733;\n    vec4 _8224 = (_10733 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10460 = i.world_normal;\n    vec2 _10483 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8259 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8259 * 2.0) - vec3(1.0);\n        bool _8266 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8273;\n        if (_8266)\n        {\n            _8273 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8273 = _8266;\n        }\n        if (_8273)\n        {\n            _10483 = m.xy;\n        }\n        else\n        {\n            vec3 _8282 = m;\n            vec2 _8284 = _8282.xy * fa_mesh_fs_params[6].x;\n            vec3 _10741 = _8282;\n            _10741.x = _8284.x;\n            _10741.y = _8284.y;\n            m = _10741;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10741;\n            _10460 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8314 = fa_tex_fix(param_12, param_13);\n    vec4 _10744 = mrt;\n    _10744.x = _8314.x;\n    _10744.y = _8314.y;\n    _10744.z = _8314.z;\n    mrt = _10744;\n    vec4 _8344 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8344.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8355 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8387 = fa_tex_fix(param_20, param_21);\n    float _10465 = fa_mesh_fs_params[20].x;\n    float _10466 = fa_mesh_fs_params[20].y;\n    float _10469 = fa_mesh_fs_params[20].z;\n    float _10468 = fa_mesh_fs_params[21].w;\n    float _10471 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10465 *= _8355.y;\n            _10466 *= _8355.z;\n            _10468 *= _8344.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10469 *= mrt.x;\n            _10471 *= mrt.w;\n        }\n    }\n    return Surface(_8224.xyz, _8224.w, _10460, clamp(fa_mesh_fs_params[5].x * _8314.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8314.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8355.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8387), _10465, _10466, fa_mesh_fs_params[21].xyz, _10468, _10469, fa_mesh_fs_params[20].w, _10471, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10483);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1839 = rect.zw - rect.xy;\n    vec2 _1843 = _1839 * atlas;\n    vec2 _1847 = ddx * _1843;\n    vec2 _1851 = ddy * _1843;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1839), clamp(0.5 * log2(max(max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1884 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    vec3 _1897 = dFdx(world_pos);\n    vec3 _1900 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1904 = fa_cluster_texel(param);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1918;\n    vec4 _1922 = fa_light_texel(param_1);\n    vec2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    vec4 _1934 = fa_light_texel(param_2);\n    float _1935 = _1934.x;\n    int _1941 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    vec3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        vec4 _1980 = fa_light_texel(param_4);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        vec4 _1995 = fa_light_texel(param_5);\n        int param_6 = _1975 + 1;\n        vec4 _2000 = fa_light_texel(param_6);\n        int param_7 = _1975 + 2;\n        vec4 _2005 = fa_light_texel(param_7);\n        vec3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        vec3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        vec3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = clamp(dot(geo_normal, normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        vec2 _2091 = vec2(_2013 + 0.5, 0.5 - _2020);\n        vec2 _2101 = vec2(dot(_2008, _1897), dot(_2015, _1897));\n        vec2 _2111 = vec2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        vec4 _2116 = fa_light_texel(param_8);\n        int param_9 = _1975 + 3;\n        vec4 _2121 = fa_light_texel(param_9);\n        int param_10 = _1975 + 4;\n        vec4 _2126 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            vec4 param_11 = _2121;\n            vec2 param_12 = _2091;\n            vec2 param_13 = _1925;\n            vec2 param_14 = _2101;\n            vec2 param_15 = _2111;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2162 = fa_dc_to_linear(param_16);\n                vec4 _10560 = tx;\n                _10560.x = _2162.x;\n                _10560.y = _2162.y;\n                _10560.z = _2162.z;\n                tx = _10560;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            vec4 param_17 = _2126;\n            vec2 param_18 = _2091;\n            vec2 param_19 = _1925;\n            vec2 param_20 = _2101;\n            vec2 param_21 = _2111;\n            vec4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1935 > 1.5)\n            {\n                vec3 param_22 = _2206.xyz;\n                vec3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            vec3 _2225 = (_2210 * 2.0) - vec3(1.0);\n            vec2 _2230 = _2225.xy * _1980.y;\n            vec3 _2252 = (normalize(_2008) * _2230.x) + (normalize(_2015) * _2230.y);\n            vec3 _2255 = normalize(normal);\n            normal = normalize(mix(_2255, normalize((_2255 * max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), vec3(clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4855 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10369 = false;\n    float _10370 = 1.0;\n    float _10371 = 1.0;\n    float _10372 = 1.0;\n    float _10373 = 0.0;\n    float _10374 = 0.0;\n    float _10375 = 0.0;\n    float _10376 = 0.0;\n    float _10378 = 1.0;\n    bool _10379 = false;\n    vec3 _10380 = vec3(0.0);\n    float _10381 = 1.0;\n    float _10382 = 1.0;\n    float _10383 = 1.0;\n    float _10384 = 0.0;\n    float _10385 = 0.0;\n    vec3 _10386 = vec3(1.0, 0.0, 0.0);\n    vec3 _10387 = vec3(0.0, 0.0, 1.0);\n    float _10388 = 1.0;\n    float _10389 = 1.0;\n    bool _10390 = false;\n    float _10391 = 0.0;\n    vec3 _10392 = vec3(1.0, 0.0, 0.0);\n    float _10393 = 0.0;\n    float _10394 = 0.0;\n    vec3 _10395 = vec3(1.0);\n    float _10396 = 0.0;\n    float _5014 = clamp(s.specular, 0.0, 1.0);\n    float _5018 = clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(min(vec3(_5040 * _5040) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5014, s.albedo, vec3(metallic));\n        _10370 = mix(_5014, 1.0, metallic);\n        _10369 = true;\n    }\n    float _5067 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10373 = _5067;\n        _10374 = _5075;\n        float _5082 = _5075 * _5075;\n        _10375 = _5082;\n        _10376 = _5082 * _5082;\n        float _5094 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10378 = _5094;\n        _10371 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10369 = true;\n    }\n    vec3 _5113 = max(s.sheen_color, vec3(0.0));\n    float _5122 = max(_5113.x, max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10379 = true;\n        _10380 = _5113;\n        _10381 = _5130;\n        _10382 = _5130 * _5130;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10384 = _5147;\n        _10383 = 1.0 - min(_5122 * _5147, 1.0);\n        _10369 = true;\n    }\n    _10372 = _10371 * _10383;\n    float _5166 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        vec3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5193 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5193.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5193.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5193.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5197 = t;\n        vec3 _5198 = normalize(_5197);\n        t = _5198;\n        vec3 _5223 = normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10386 = _5223;\n        _10387 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10388 = _5241 ? _5239 : _5233;\n        _10389 = _5241 ? _5233 : _5239;\n        _10385 = _5166;\n        _10369 = true;\n    }\n    float _5258 = clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        vec3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5288 = t_1;\n        vec3 _5289 = normalize(_5288);\n        t_1 = _5289;\n        vec3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10392 = normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10392 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10390 = true;\n        _10391 = _5258;\n        _10393 = clamp(s.hair_shift, -1.0, 1.0);\n        _10394 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10395 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10396 = clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10369 = true;\n    }\n    return FaLayers(_10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, i.world_normal, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, _10392, _10393, _10394, _10395, _10396);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4022 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4022;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4668 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4673 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4668;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4668;\n        }\n    }\n    bool _4724 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4755 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4042 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    vec2 e = vec2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8525 = fa_light_texel(param_3);\n    bool _8528 = _8525.z < 0.5;\n    bool _8536;\n    if (!_8528)\n    {\n        _8536 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8536 = _8528;\n    }\n    if (_8536)\n    {\n        return vec3(0.0);\n    }\n    float _8543 = max(_8510.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8546 = _8515.xyz;\n    vec3 _8550 = _8510.xyz;\n    vec3 _8554 = (fa_world_pos - _8550) / vec3(_8543);\n    vec3 _8563 = min(_8554 + vec3(0.5), (_8546 - vec3(0.5)) - _8554);\n    float _8572 = min(_8563.x, min(_8563.y, _8563.z));\n    if (!(_8572 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8587 = _8546 - vec3(1.0);\n    vec3 _8588 = clamp(_8554, vec3(0.0), _8587);\n    vec3 _8596 = min(floor(_8588), max(_8546 - vec3(2.0), vec3(0.0)));\n    vec3 _8600 = _8588 - _8596;\n    vec3 _8611 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8543));\n    int _8616 = int(_8520.y + 0.5);\n    float _8621 = 0.3257350027561187744140625 * n.y;\n    float _8625 = 0.3257350027561187744140625 * n.z;\n    float _8629 = 0.3257350027561187744140625 * n.x;\n    float _8636 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8643 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8652 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8659 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8672 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8679 = 8 + int(_8525.w);\n    float _8706;\n    float _8719;\n    float _8733;\n    for (int k = 0; k < _8679; k++)\n    {\n        float _8692 = float(k & 1);\n        float _8696 = float((k >> 1) & 1);\n        float _8700 = float((k >> 2) & 1);\n        if (_8692 > 0.5)\n        {\n            _8706 = _8600.x;\n        }\n        else\n        {\n            _8706 = 1.0 - _8600.x;\n        }\n        if (_8696 > 0.5)\n        {\n            _8719 = _8600.y;\n        }\n        else\n        {\n            _8719 = 1.0 - _8600.y;\n        }\n        if (_8700 > 0.5)\n        {\n            _8733 = _8600.z;\n        }\n        else\n        {\n            _8733 = 1.0 - _8600.z;\n        }\n        float _8743 = (_8706 * _8719) * _8733;\n        if (!(_8743 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8756 = min(_8596 + vec3(_8692, _8696, _8700), _8587);\n        int _8776 = int(((_8520.x + _8756.x) + (_8515.x * (_8756.y + (_8515.y * _8756.z)))) + 0.5);\n        vec2 _8791 = vec2(float(_8776 % _8616) * 10.0, 1024.0 + (float(_8776 / _8616) * 11.0));\n        vec2 param_4 = _8791 + vec2(9.5, 10.5);\n        vec4 _8799 = fa_gi_fetch(param_4);\n        bool _8802 = _8799.y < 0.5;\n        bool _8811;\n        if (!_8802)\n        {\n            _8811 = _8799.x > _8525.y;\n        }\n        else\n        {\n            _8811 = _8802;\n        }\n        if (_8811)\n        {\n            continue;\n        }\n        vec3 _8823 = _8611 - (_8550 + (_8756 * _8543));\n        float _8826 = length(_8823);\n        vec3 _8832 = _8823 / vec3(max(_8826, 9.9999997473787516355514526367188e-05));\n        float _8842 = max(9.9999997473787516355514526367188e-05, (dot(-_8832, n) + 1.0) * 0.5);\n        float w = _8743 * (_8842 * _8842);\n        vec3 param_5 = _8832;\n        vec2 param_6 = (_8791 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8861 = fa_gi_fetch(param_6);\n        float _8868 = _8826 / max(_8520.z, 9.9999997473787516355514526367188e-05);\n        float _8871 = _8861.x;\n        if (_8868 > _8871)\n        {\n            float _8884 = max(_8861.y - (_8871 * _8871), 0.0);\n            float _8889 = _8868 - _8871;\n            float _8898 = _8884 / max(_8884 + (_8889 * _8889), 9.9999999600419720025001879548654e-13);\n            w *= ((_8898 * _8898) * _8898);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8791 + vec2(0.5, 10.5);\n        vec2 param_8 = _8791 + vec2(1.5, 10.5);\n        vec2 param_9 = _8791 + vec2(2.5, 10.5);\n        vec2 param_10 = _8791 + vec2(3.5, 10.5);\n        vec2 param_11 = _8791 + vec2(4.5, 10.5);\n        vec2 param_12 = _8791 + vec2(5.5, 10.5);\n        vec2 param_13 = _8791 + vec2(6.5, 10.5);\n        vec2 param_14 = _8791 + vec2(7.5, 10.5);\n        vec2 param_15 = _8791 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8621)) + (fa_gi_fetch(param_9).xyz * _8625)) + (fa_gi_fetch(param_10).xyz * _8629)) + (fa_gi_fetch(param_11).xyz * _8636)) + (fa_gi_fetch(param_12).xyz * _8643)) + (fa_gi_fetch(param_13).xyz * _8652)) + (fa_gi_fetch(param_14).xyz * _8659)) + (fa_gi_fetch(param_15).xyz * _8672)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8572 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9023;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9023 = _8525.x;\n    }\n    else\n    {\n        _9023 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8520.w * _9023);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9047 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9052 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9057 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9057) && (k < 8); k++)\n    {\n        int param = _9052 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9047;\n        vec3 _9082 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9087 = param_3 * left;\n        acc += (_9082 * _9087);\n        left -= _9087;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9116 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9116;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9158 = vec4(fa_world_pos, 1.0);\n        vec2 _9177 = vec2(dot(fa_mesh_fs_params[26], _9158), dot(fa_mesh_fs_params[27], _9158)) / vec2(max(dot(fa_mesh_fs_params[28], _9158), 9.9999997473787516355514526367188e-05));\n        float _9186;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9186 = (_9177.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9186 = 0.5 - (_9177.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9177.x * 0.5) + 0.5, _9186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _870 = (c - (ru * hx)) - p;\n        vec3 _876 = ru * (2.0 * hx);\n        float _882 = max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    vec3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    vec3 _970 = q - c;\n    vec2 xy = vec2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = atan(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1023 = fa_light_base(param);\n    bool _1027 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1023;\n    vec4 _1031 = fa_light_texel(param_1);\n    int param_2 = _1023 + 1;\n    vec4 _1036 = fa_light_texel(param_2);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    vec3 l;\n    if (_1053)\n    {\n        l = normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            vec4 _1067 = fa_light_texel(param_3);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                vec4 _1077 = fa_light_texel(param_4);\n                int param_5 = _1023 + 5;\n                vec4 _1082 = fa_light_texel(param_5);\n                vec2 param_6 = _1067.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1112 = _1031.xyz;\n        vec3 _1114 = _1112 - world_pos;\n        vec3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = max(_1117 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1023 + 4;\n            vec4 _1141 = fa_light_texel(param_9);\n            int param_10 = _1023 + 5;\n            vec4 _1146 = fa_light_texel(param_10);\n            int param_11 = _1023 + 6;\n            vec4 _1151 = fa_light_texel(param_11);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            vec3 _1159 = normalize(fa_light_texel(param_12).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            vec3 r = vec3(0.0);\n            vec3 _1178 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            vec3 param_13 = _1112;\n            vec3 param_14 = _1159;\n            vec3 param_15 = _1141.xyz;\n            vec3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / vec3(max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            vec4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            vec4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            vec4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5)\n            {\n                vec3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                vec3 _1329 = fa_light_texel(param_25).xyz;\n                vec3 _1333 = fa_light_texel(param_26).xyz;\n                vec3 _1342 = vec3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                vec3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1373 = vec2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / vec2(max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                vec2 param_31 = _1307.xy + (vec2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1023 + 7;\n            vec4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                vec2 param_37 = _1407.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                vec4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1023 + 7;\n                vec4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    vec4 _1476 = fa_light_texel(param_44);\n                    vec3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    vec4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1023 + 5;\n                    vec4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        vec3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / max(dot(_1498, _1480) * (sqrt(max(1.0 - (_1505 * _1505), 0.0)) / max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1454.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        vec2 param_49 = _1459.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1480;\n                        vec3 param_52 = _1485.xyz;\n                        vec3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10357 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10357 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10357, atten, 1.0, dist, _1590);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2346 = fa_shadows[24].w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2429 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2435 = vec2(cos(_2429), sin(_2429));\n    vec2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2482));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = clamp(((max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2579));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2625 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2630 = clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = min(_2636 / max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2649 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2649 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2674 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < fa_shadows[ci * 1 + 16].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2726 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2726 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2674.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2644, 3.0)) * 0.5) / _2625;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(fa_shadows[25].x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3212 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3231 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3119 - (fa_shadow_split_at(param_7) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3399 = vec4(fa_world_pos, 1.0);\n        float _3405 = dot(fa_mesh_fs_params[28], _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3424 = vec2(dot(fa_mesh_fs_params[26], _3399), dot(fa_mesh_fs_params[27], _3399)) / vec2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                vec4 _3492 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3429, _3433) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3541 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3564 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2784 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2804 = fa_light_texel(param);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    vec4 _2818 = fa_light_texel(param_1);\n    int param_2 = _2814 + 1;\n    vec4 _2823 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - fa_shadows[27].xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    vec4 _2881 = fa_light_texel(param_6);\n    int param_7 = _2867 + 4;\n    vec4 _2886 = fa_light_texel(param_7);\n    int param_8 = _2867 + 5;\n    vec4 _2891 = fa_light_texel(param_8);\n    float _2903 = _2891.x * max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = min(sqrt(1.0 - (_2931 * _2931)) / max(abs(dot(n, world - lpos)) / max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    vec4 _2975 = vec4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    vec2 _2997 = vec2(dot(fa_light_texel(param_4), _2975), dot(fa_light_texel(param_5), _2975)) / vec2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    vec2 param_9 = _2997;\n    vec4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * min(_2950, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3621 = fa_light_texel(param);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3647 = vec4(world, 1.0);\n            float _3652 = dot(fa_mesh_fs_params[28], _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3669 = vec2(dot(fa_mesh_fs_params[26], _3647), dot(fa_mesh_fs_params[27], _3647)) / vec2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    ivec2 _3719 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3730 = clamp(ivec2(vec2(_3674, _3678) * fa_mesh_fs_params[24].zw), ivec2(0), _3719 - ivec2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3749 = texelFetch(fa_screen_tex_fa_shadow_smp, _3730, 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3730 + ivec2(-1);\n                        ivec2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3788;\n                        ivec2 param_7 = _3730 + ivec2(0, -1);\n                        ivec2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3803;\n                        ivec2 param_13 = _3730 + ivec2(1, -1);\n                        ivec2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3818;\n                        ivec2 param_19 = _3730 + ivec2(-1, 0);\n                        ivec2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3833;\n                        ivec2 param_25 = _3730 + ivec2(1, 0);\n                        ivec2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3848;\n                        ivec2 param_31 = _3730 + ivec2(-1, 1);\n                        ivec2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3863;\n                        ivec2 param_37 = _3730 + ivec2(0, 1);\n                        ivec2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3878;\n                        ivec2 param_43 = _3730 + ivec2(1);\n                        ivec2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6043 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6063 = fa_light_texel(param);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    vec3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        vec3 _6135 = _6110 + (l * (_6127 * len));\n        vec4 _6141 = vec4(_6135, 1.0);\n        float _6146 = dot(fa_mesh_fs_params[28], _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6164 = vec2(dot(fa_mesh_fs_params[26], _6141), dot(fa_mesh_fs_params[27], _6141)) / vec2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        vec4 _6234 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6169, _6173) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(fa_mesh_fs_params[29].xyz, _6135) + fa_mesh_fs_params[29].w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6169, 0.5 - _6168), min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10440 = _6940.color;\n    float _10441 = _6940.attenuation;\n    float _10442 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6);\n        _10442 = _6954;\n        _10440 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10441 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10442 = _6990;\n            _10440 *= _6990;\n        }\n    }\n    bool _7000 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10441 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10442 *= _7031;\n        _10440 *= _7031;\n    }\n    float _7044 = _10441;\n    float _7045 = _7044 * _6914;\n    _10441 = _7045;\n    vec3 _7049 = _10440;\n    vec3 _7050 = _7049 * _6914;\n    _10440 = _7050;\n    return LightSample(_6940.direction, _7050, _7045, _10442, _6940._distance, _6940.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7084 = v - (n * dot(v, n));\n    vec3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7151 = a * inversesqrt(_7133);\n    vec3 _7156 = b * inversesqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            vec3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7259;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7308 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7334 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7360 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7386 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7308;\n    vec3 param_1 = _7334;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7334;\n    vec3 param_7 = _7360;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7360;\n    vec3 param_13 = _7386;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7386;\n    vec3 param_19 = _7308;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7655 = bvec4(_7569);\n        vec4 param_16 = vec4(_7655.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7655.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7655.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7655.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            vec2 _10710 = sum;\n            _10710.y = _10710.y + _7666;\n            sum = _10710;\n        }\n        else\n        {\n            vec2 _10713 = sum;\n            _10713.x = _10713.x + _7666;\n            sum = _10713;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7690 = fa_light_base(param);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    vec4 _7712 = fa_light_texel(param_4);\n    int param_5 = _7690 + 5;\n    vec4 _7717 = fa_light_texel(param_5);\n    int param_6 = _7690 + 6;\n    vec4 _7722 = fa_light_texel(param_6);\n    float _7723 = _7722.w;\n    vec3 _7728 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(normalize(fa_light_texel(param_3).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return vec3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    vec3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    vec3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        vec3 _7795 = cross(_7753, -_7728);\n        vec3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        vec3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * inversesqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = max(_7769, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7833 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7833;\n    vec3 param_10 = n;\n    vec3 param_11 = _7728;\n    vec3 param_12 = _7833;\n    vec3 param_13 = n;\n    vec3 param_14 = _7753 * (_7755 * _7750);\n    vec3 param_15 = _7833;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7864;\n    vec2 param_21 = _7864 + vec2(64.0, 0.0);\n    vec4 _7874 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7723;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((vec3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5689 = max(dot(L.nc, l), 0.0);\n    float _5695 = max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7923;\n    if (L.sheen_on)\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7923);\n    vec3 _7936 = normalize(l + v);\n    int param = li;\n    vec3 _7947 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7956 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7936;\n        float param_8 = max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5757 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = max(_5757 * 0.25, 1.0);\n    float _5783 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * pow(sqrt(max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * pow(sqrt(max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5847 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4819 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = min(_4384, min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    vec3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4094, _4104)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    vec3 param = d;\n    vec2 _4181 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    vec2 param_4 = _4181;\n    vec3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    vec2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4177));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4437 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    vec4 _4549;\n    vec4 _4570;\n    vec4 _4584;\n    vec4 _4598;\n    vec4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4549 = fa_mesh_fs_params[47];\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4570 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4584 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4584 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4598 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4598 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4612 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4612 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4570;\n                vec4 param_2 = _4584;\n                vec4 param_3 = _4598;\n                vec4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5377), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5405, v), _5405), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5436 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5436.x) + (vec3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5506 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6356 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6360 = fa_xm_origin(param_1);\n    vec2 _6366 = (uv * _6356) - vec2(0.5);\n    vec2 _6369 = fract(_6366);\n    vec2 _6372 = floor(_6366);\n    vec2 param_2 = _6356;\n    vec2 param_3 = _6360;\n    vec2 param_4 = _6372;\n    vec2 param_5 = _6356;\n    vec2 param_6 = _6360;\n    vec2 param_7 = _6372 + vec2(1.0, 0.0);\n    vec2 param_8 = _6356;\n    vec2 param_9 = _6360;\n    vec2 param_10 = _6372 + vec2(0.0, 1.0);\n    vec2 param_11 = _6356;\n    vec2 param_12 = _6360;\n    vec2 param_13 = _6372 + vec2(1.0);\n    vec3 _6414 = vec3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6414), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6414), vec3(_6369.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6433 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6437 = clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6452));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6487 = fa_env_brdf(param, param_1);\n    vec3 _6511 = ((vec3(1.0) - clamp((f0 * _6487.x) + (vec3(f90) * _6487.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6511;\n    float _6517 = max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6575 = vec4(fa_world_pos, 1.0);\n    float _6580 = dot(fa_mesh_fs_params[28], _6575);\n    vec2 uv0 = vec2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6598 = vec2(dot(fa_mesh_fs_params[26], _6575), dot(fa_mesh_fs_params[27], _6575)) / vec2(_6580);\n        float _6606;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = vec2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6627 = fa_xm_size(param_2);\n        vec2 _6635 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6627);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6635), 0).w > 0.5)\n        {\n            int _6655 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    vec4 _6707 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6635 + vec2(float(dx), float(dy)), vec2(0.0), _6627 - vec2(1.0))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6522)\n    {\n        vec4 _6755 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(fa_mesh_fs_params[28], _6755);\n        uv = vec2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6777 = vec2(dot(fa_mesh_fs_params[26], _6755), dot(fa_mesh_fs_params[27], _6755)) / vec2(_6760);\n            float _6785;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = vec2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(fa_shadows[25].x + 0.5);\n    float _3301 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8094 = ivec2(frag) & ivec2(3);\n    int _8097 = _8094.x;\n    int _8100 = _8094.y;\n    int _8101 = _8100 & 1;\n    int _8114 = _8100 >> 1;\n    return (float((4 * ((2 * ((_8097 & 1) ^ _8101)) + _8101)) + ((2 * ((_8097 >> 1) ^ _8114)) + _8114)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8137 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8137)\n    {\n        vec3 param = c;\n        vec3 _8142 = fa_linear_to_srgb(param);\n        c = _8142;\n    }\n    float _8147 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8152;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8152 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8152 = 0.5;\n    }\n    c = floor((c * _8147) + vec3(_8152)) / vec3(_8147);\n    if (_8137)\n    {\n        vec3 param_2 = c;\n        vec3 _8178 = fa_srgb_to_linear(param_2);\n        c = _8178;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10014 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10014 = -_10014;\n    }\n    vec2 param = fa_uv;\n    vec2 _9291 = fa_retro_uv(param);\n    vec3 _9301 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface _9309 = fa_standard_surface(param_2);\n    vec3 _10045 = _9309.albedo;\n    float _10046 = _9309.alpha;\n    vec3 _10047 = _9309.normal;\n    float _10048 = _9309.metallic;\n    float _10049 = _9309.roughness;\n    float _10050 = _9309.occlusion;\n    vec3 _10051 = _9309.emission;\n    float _10052 = _9309.clearcoat;\n    float _10053 = _9309.clearcoat_roughness;\n    vec3 _10054 = _9309.sheen_color;\n    float _10055 = _9309.sheen_roughness;\n    float _10056 = _9309.anisotropy;\n    float _10057 = _9309.anisotropy_rotation;\n    float _10058 = _9309.specular;\n    float _10059 = _9309.ior;\n    vec3 _10060 = _9309.specular_color;\n    float _10061 = _9309.transmission;\n    float _10062 = _9309.thickness;\n    vec3 _10063 = _9309.attenuation_color;\n    float _10064 = _9309.attenuation_distance;\n    float _10065 = _9309.hair;\n    float _10066 = _9309.hair_shift;\n    float _10067 = _9309.hair_secondary_shift;\n    vec3 _10068 = _9309.hair_secondary_color;\n    float _10069 = _9309.hair_wrap;\n    vec2 _10070 = _9309.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface param_4 = _9309;\n    surface(param_3, param_4);\n    _10045 = param_4.albedo;\n    _10046 = param_4.alpha;\n    _10047 = param_4.normal;\n    _10048 = param_4.metallic;\n    _10049 = param_4.roughness;\n    _10050 = param_4.occlusion;\n    _10051 = param_4.emission;\n    _10052 = param_4.clearcoat;\n    _10053 = param_4.clearcoat_roughness;\n    _10054 = param_4.sheen_color;\n    _10055 = param_4.sheen_roughness;\n    _10056 = param_4.anisotropy;\n    _10057 = param_4.anisotropy_rotation;\n    _10058 = param_4.specular;\n    _10059 = param_4.ior;\n    _10060 = param_4.specular_color;\n    _10061 = param_4.transmission;\n    _10062 = param_4.thickness;\n    _10063 = param_4.attenuation_color;\n    _10064 = param_4.attenuation_distance;\n    _10065 = param_4.hair;\n    _10066 = param_4.hair_shift;\n    _10067 = param_4.hair_secondary_shift;\n    _10068 = param_4.hair_secondary_color;\n    _10069 = param_4.hair_wrap;\n    _10070 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10014;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10045 = param_7;\n    _10047 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10045;\n    }\n    else\n    {\n        vec3 _9349 = normalize(_10047);\n        float _9356 = clamp(_10048, 0.0, 1.0);\n        float _9360 = clamp(_10049, 0.0500000007450580596923828125, 1.0);\n        float _9364 = _9360 * _9360;\n        float _9368 = _9364 * _9364;\n        float _9373 = max(dot(_9349, _9301), 9.9999997473787516355514526367188e-05);\n        float _9379 = 1.0 - _9356;\n        float _9380 = clamp(_10061, 0.0, 1.0) * _9379;\n        vec3 _9389 = (_10045 * _9379) * (1.0 - _9380);\n        vec3 _9396 = mix(vec3(0.039999999105930328369140625), _10045, vec3(_9356));\n        vec3 f0 = _9396;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n        Surface param_10 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n        vec3 param_11 = _9349;\n        vec3 param_12 = _9301;\n        float param_13 = _9356;\n        float param_14 = _9360;\n        vec3 param_15 = _9396;\n        FaLayers _9412 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9349;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9389) * _10050;\n        if (_9412.on)\n        {\n            lit *= _9412.base_scale;\n        }\n        int _9434 = fa_cl_ndir + fa_cl_local;\n        float _9499;\n        for (int ln = 0; ln < _9434; ln++)\n        {\n            int param_17 = ln;\n            int _9447 = fa_cl_light(param_17);\n            int param_18 = _9447;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9447;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10014;\n            LightSample _9463 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9471 = max(dot(_9349, _9463.direction), 0.0);\n            float _9477 = _9463.attenuation * _9463.shadow;\n            vec3 _9482 = normalize(_9463.direction + _9301);\n            float _9487 = max(dot(_9349, _9482), 0.0);\n            float _9492 = max(dot(_9301, _9482), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9412.on)\n                {\n                    _9499 = _9412.f90;\n                }\n                else\n                {\n                    _9499 = 1.0;\n                }\n                int param_22 = _9447;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9349;\n                vec3 param_25 = _9301;\n                vec3 param_26 = _9389;\n                vec3 param_27 = f0;\n                float param_28 = _9499;\n                float param_29 = _9360;\n                float param_30 = _9373;\n                float param_31 = _9477;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9412.on)\n                {\n                    FaLayers param_32 = _9412;\n                    vec3 param_33 = area;\n                    int param_34 = _9447;\n                    vec3 param_35 = _9349;\n                    vec3 param_36 = _9301;\n                    vec3 param_37 = _9463.direction;\n                    float param_38 = _9373;\n                    float param_39 = _9477;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9412.on)\n                {\n                    FaLayers param_40 = _9412;\n                    vec3 param_41 = _9389;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9349;\n                    vec3 param_44 = _9301;\n                    vec3 param_45 = _9463.direction;\n                    vec3 param_46 = _9482;\n                    float param_47 = _9471;\n                    float param_48 = _9373;\n                    float param_49 = _9487;\n                    float param_50 = _9492;\n                    float param_51 = _9364;\n                    float param_52 = _9368;\n                    int param_53 = _9447;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9477));\n                }\n                else\n                {\n                    float _9601 = ((_9487 * _9487) * (_9368 - 1.0)) + 1.0;\n                    int param_54 = _9447;\n                    lit += (((_9389 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9492, 5.0))) * (((_9368 / ((3.1415927410125732421875 * _9601) * _9601)) * (0.5 / max(mix((2.0 * _9471) * _9373, _9471 + _9373, _9364), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9471))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9471 * _9477));\n                }\n            }\n        }\n        FaLayers param_55 = _9412;\n        vec3 param_56 = _9349;\n        vec3 param_57 = _9301;\n        vec3 param_58 = f0;\n        float param_59 = _9360;\n        float param_60 = _10050;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9380 > 0.0)\n        {\n            float _9680;\n            if (_9412.on)\n            {\n                _9680 = _9412.f90;\n            }\n            else\n            {\n                _9680 = 1.0;\n            }\n            float _9688;\n            if (_9412.on)\n            {\n                _9688 = _9412.base_scale;\n            }\n            else\n            {\n                _9688 = 1.0;\n            }\n            Surface param_61 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n            vec3 param_62 = _9349;\n            vec3 param_63 = _9301;\n            float param_64 = _9360;\n            vec3 param_65 = f0;\n            float param_66 = _9680;\n            float param_67 = _9688;\n            float param_68 = _9380;\n            float param_69 = fa_tr_blend;\n            vec3 _9712 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9712;\n        }\n        result = lit;\n    }\n    vec3 _9719 = result;\n    vec3 _9720 = _9719 + _10051;\n    result = _9720;\n    vec3 param_70 = _9720;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9729 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9736;\n    if (!_9729)\n    {\n        _9736 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9736 = _9729;\n    }\n    if (_9736)\n    {\n        vec3 _9745 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9751 = dot(_9745, fa_mesh_fs_params[9].xyz);\n        bool _9755 = fa_mesh_fs_params[9].w > 0.5;\n        float _9756;\n        if (_9755)\n        {\n            _9756 = _9751;\n        }\n        else\n        {\n            _9756 = length(_9745);\n        }\n        float _9768 = _9756 - fa_mesh_fs_params[8].x;\n        if (_9768 > 0.0)\n        {\n            float _9777 = fa_mesh_fs_params[7].w * _9768;\n            float tau = _9777 * _9777;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9793;\n                if (_9755)\n                {\n                    _9793 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9751);\n                }\n                else\n                {\n                    _9793 = fa_mesh_fs_params[0].y;\n                }\n                float _9814 = mix(_9793, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9756, 0.0, 1.0));\n                float _9818 = fa_world_pos.y - _9814;\n                float _9823 = _9814 - fa_mesh_fs_params[8].z;\n                float _9828 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9831 = _9823 <= 0.0;\n                bool _9832 = !_9831;\n                bool _9838;\n                if (_9832)\n                {\n                    _9838 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9838 = _9831;\n                }\n                float _9839;\n                if (_9838)\n                {\n                    _9839 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9839 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0));\n                }\n                bool _9866;\n                if (_9832)\n                {\n                    _9866 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9866 = _9831;\n                }\n                float _9867;\n                if (_9866)\n                {\n                    _9867 = fa_mesh_fs_params[8].y * _9823;\n                }\n                else\n                {\n                    _9867 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9892 = _9828 <= 0.0;\n                bool _9899;\n                if (!_9892)\n                {\n                    _9899 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9899 = _9892;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = fa_mesh_fs_params[8].y * _9828;\n                }\n                else\n                {\n                    _9900 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9828, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9927;\n                if (abs(_9818) < 0.001000000047497451305389404296875)\n                {\n                    _9927 = _9839;\n                }\n                else\n                {\n                    _9927 = (_9900 - _9867) / _9818;\n                }\n                tau += (_9768 * max(_9927, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9756 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9980 = 1.0 - fa_tr_blend;\n        result /= vec3(_9980);\n        _10046 *= _9980;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9997 = fa_retro_depth(param_72);\n        result = _9997;\n    }\n    fa_frag_color = vec4(result, _10046);\n}\n\n",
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
            "inst_name": "_328",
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
            "inst_name": "_589",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2332",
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
      }
    },
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _302 = int(fa_skin[0].x);\n    if (_302 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _337 = _302 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _337;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _337 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _337 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _210 = cross(model[1].xyz, model[2].xyz);\n    float _213 = (dot(model[0].xyz, _210) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_210 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _213, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _213), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _149 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _163;\n    if (!_149)\n    {\n        _163 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _163 = _149;\n    }\n    if (_163)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _72 = fa_mesh_vs_params[11].x > 0.0;\n    bool _80;\n    if (_72)\n    {\n        _80 = p.w > 0.0;\n    }\n    else\n    {\n        _80 = _72;\n    }\n    if (_80)\n    {\n        vec2 _94 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _95 = p;\n        float _98 = p.w;\n        float _109 = p.w;\n        vec2 _110 = (floor(((_95.xy / vec2(_98)) * _94) + vec2(0.5)) / _94) * _109;\n        p.x = _110.x;\n        p.y = _110.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _122;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _122 = uv * p.w;\n    }\n    else\n    {\n        _122 = uv;\n    }\n    return _122;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _431 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _535 = _431.uv;\n    VertexData param_6 = _431;\n    vertex(param_6);\n    _535 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _464 = fa_retro_snap(param_7);\n    vec2 param_8 = _535;\n    vec4 param_9 = _464;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _464;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    fa_shade_vertex(param_2, param_3, param_4, param_5, param_6, param_7);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4930[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8078;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8078 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8078 = uv;\n    }\n    return _8078;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1608 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1647 = vec4(world_pos, 1.0);\n    float _1653 = dot(fa_mesh_fs_params[16], _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1675 = vec2(dot(fa_mesh_fs_params[14], _1647), dot(fa_mesh_fs_params[15], _1647)) / vec2(_1653);\n    int _1679 = int(fa_mesh_fs_params[18].x);\n    int _1683 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1679 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1759 = fa_cluster_texel(param);\n    return ivec2(int(_1759.x), int(_1759.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6859 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6888 = fa_cluster_lookup(param);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8062 = fa_linear_to_srgb(param);\n        c = _8062;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8070 = fa_srgb_to_linear(param_1);\n            c = _8070;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _553;\n    if (i.front_facing)\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    vec3 _577 = normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    vec3 _604 = normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    vec3 _607;\n    if (i.front_facing)\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8210 = fa_tex_fix(param_2, param_3);\n    vec4 _10733 = base_t;\n    _10733.x = _8210.x;\n    _10733.y = _8210.y;\n    _10733.z = _8210.z;\n    base_t = _10733;\n    vec4 _8224 = (_10733 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10460 = i.world_normal;\n    vec2 _10483 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8259 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8259 * 2.0) - vec3(1.0);\n        bool _8266 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8273;\n        if (_8266)\n        {\n            _8273 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8273 = _8266;\n        }\n        if (_8273)\n        {\n            _10483 = m.xy;\n        }\n        else\n        {\n            vec3 _8282 = m;\n            vec2 _8284 = _8282.xy * fa_mesh_fs_params[6].x;\n            vec3 _10741 = _8282;\n            _10741.x = _8284.x;\n            _10741.y = _8284.y;\n            m = _10741;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10741;\n            _10460 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8314 = fa_tex_fix(param_12, param_13);\n    vec4 _10744 = mrt;\n    _10744.x = _8314.x;\n    _10744.y = _8314.y;\n    _10744.z = _8314.z;\n    mrt = _10744;\n    vec4 _8344 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8344.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8355 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8387 = fa_tex_fix(param_20, param_21);\n    float _10465 = fa_mesh_fs_params[20].x;\n    float _10466 = fa_mesh_fs_params[20].y;\n    float _10469 = fa_mesh_fs_params[20].z;\n    float _10468 = fa_mesh_fs_params[21].w;\n    float _10471 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10465 *= _8355.y;\n            _10466 *= _8355.z;\n            _10468 *= _8344.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10469 *= mrt.x;\n            _10471 *= mrt.w;\n        }\n    }\n    return Surface(_8224.xyz, _8224.w, _10460, clamp(fa_mesh_fs_params[5].x * _8314.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8314.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8355.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8387), _10465, _10466, fa_mesh_fs_params[21].xyz, _10468, _10469, fa_mesh_fs_params[20].w, _10471, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10483);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1839 = rect.zw - rect.xy;\n    vec2 _1843 = _1839 * atlas;\n    vec2 _1847 = ddx * _1843;\n    vec2 _1851 = ddy * _1843;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1839), clamp(0.5 * log2(max(max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1884 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    vec3 _1897 = dFdx(world_pos);\n    vec3 _1900 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1904 = fa_cluster_texel(param);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1918;\n    vec4 _1922 = fa_light_texel(param_1);\n    vec2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    vec4 _1934 = fa_light_texel(param_2);\n    float _1935 = _1934.x;\n    int _1941 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    vec3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        vec4 _1980 = fa_light_texel(param_4);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        vec4 _1995 = fa_light_texel(param_5);\n        int param_6 = _1975 + 1;\n        vec4 _2000 = fa_light_texel(param_6);\n        int param_7 = _1975 + 2;\n        vec4 _2005 = fa_light_texel(param_7);\n        vec3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        vec3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        vec3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = clamp(dot(geo_normal, normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        vec2 _2091 = vec2(_2013 + 0.5, 0.5 - _2020);\n        vec2 _2101 = vec2(dot(_2008, _1897), dot(_2015, _1897));\n        vec2 _2111 = vec2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        vec4 _2116 = fa_light_texel(param_8);\n        int param_9 = _1975 + 3;\n        vec4 _2121 = fa_light_texel(param_9);\n        int param_10 = _1975 + 4;\n        vec4 _2126 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            vec4 param_11 = _2121;\n            vec2 param_12 = _2091;\n            vec2 param_13 = _1925;\n            vec2 param_14 = _2101;\n            vec2 param_15 = _2111;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2162 = fa_dc_to_linear(param_16);\n                vec4 _10560 = tx;\n                _10560.x = _2162.x;\n                _10560.y = _2162.y;\n                _10560.z = _2162.z;\n                tx = _10560;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            vec4 param_17 = _2126;\n            vec2 param_18 = _2091;\n            vec2 param_19 = _1925;\n            vec2 param_20 = _2101;\n            vec2 param_21 = _2111;\n            vec4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1935 > 1.5)\n            {\n                vec3 param_22 = _2206.xyz;\n                vec3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            vec3 _2225 = (_2210 * 2.0) - vec3(1.0);\n            vec2 _2230 = _2225.xy * _1980.y;\n            vec3 _2252 = (normalize(_2008) * _2230.x) + (normalize(_2015) * _2230.y);\n            vec3 _2255 = normalize(normal);\n            normal = normalize(mix(_2255, normalize((_2255 * max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), vec3(clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4855 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10369 = false;\n    float _10370 = 1.0;\n    float _10371 = 1.0;\n    float _10372 = 1.0;\n    float _10373 = 0.0;\n    float _10374 = 0.0;\n    float _10375 = 0.0;\n    float _10376 = 0.0;\n    float _10378 = 1.0;\n    bool _10379 = false;\n    vec3 _10380 = vec3(0.0);\n    float _10381 = 1.0;\n    float _10382 = 1.0;\n    float _10383 = 1.0;\n    float _10384 = 0.0;\n    float _10385 = 0.0;\n    vec3 _10386 = vec3(1.0, 0.0, 0.0);\n    vec3 _10387 = vec3(0.0, 0.0, 1.0);\n    float _10388 = 1.0;\n    float _10389 = 1.0;\n    bool _10390 = false;\n    float _10391 = 0.0;\n    vec3 _10392 = vec3(1.0, 0.0, 0.0);\n    float _10393 = 0.0;\n    float _10394 = 0.0;\n    vec3 _10395 = vec3(1.0);\n    float _10396 = 0.0;\n    float _5014 = clamp(s.specular, 0.0, 1.0);\n    float _5018 = clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(min(vec3(_5040 * _5040) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5014, s.albedo, vec3(metallic));\n        _10370 = mix(_5014, 1.0, metallic);\n        _10369 = true;\n    }\n    float _5067 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10373 = _5067;\n        _10374 = _5075;\n        float _5082 = _5075 * _5075;\n        _10375 = _5082;\n        _10376 = _5082 * _5082;\n        float _5094 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10378 = _5094;\n        _10371 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10369 = true;\n    }\n    vec3 _5113 = max(s.sheen_color, vec3(0.0));\n    float _5122 = max(_5113.x, max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10379 = true;\n        _10380 = _5113;\n        _10381 = _5130;\n        _10382 = _5130 * _5130;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10384 = _5147;\n        _10383 = 1.0 - min(_5122 * _5147, 1.0);\n        _10369 = true;\n    }\n    _10372 = _10371 * _10383;\n    float _5166 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        vec3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5193 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5193.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5193.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5193.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5197 = t;\n        vec3 _5198 = normalize(_5197);\n        t = _5198;\n        vec3 _5223 = normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10386 = _5223;\n        _10387 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10388 = _5241 ? _5239 : _5233;\n        _10389 = _5241 ? _5233 : _5239;\n        _10385 = _5166;\n        _10369 = true;\n    }\n    float _5258 = clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        vec3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5288 = t_1;\n        vec3 _5289 = normalize(_5288);\n        t_1 = _5289;\n        vec3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10392 = normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10392 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10390 = true;\n        _10391 = _5258;\n        _10393 = clamp(s.hair_shift, -1.0, 1.0);\n        _10394 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10395 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10396 = clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10369 = true;\n    }\n    return FaLayers(_10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, i.world_normal, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, _10392, _10393, _10394, _10395, _10396);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4022 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4022;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4668 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4673 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4668;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4668;\n        }\n    }\n    bool _4724 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4755 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4042 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    vec2 e = vec2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8525 = fa_light_texel(param_3);\n    bool _8528 = _8525.z < 0.5;\n    bool _8536;\n    if (!_8528)\n    {\n        _8536 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8536 = _8528;\n    }\n    if (_8536)\n    {\n        return vec3(0.0);\n    }\n    float _8543 = max(_8510.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8546 = _8515.xyz;\n    vec3 _8550 = _8510.xyz;\n    vec3 _8554 = (fa_world_pos - _8550) / vec3(_8543);\n    vec3 _8563 = min(_8554 + vec3(0.5), (_8546 - vec3(0.5)) - _8554);\n    float _8572 = min(_8563.x, min(_8563.y, _8563.z));\n    if (!(_8572 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8587 = _8546 - vec3(1.0);\n    vec3 _8588 = clamp(_8554, vec3(0.0), _8587);\n    vec3 _8596 = min(floor(_8588), max(_8546 - vec3(2.0), vec3(0.0)));\n    vec3 _8600 = _8588 - _8596;\n    vec3 _8611 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8543));\n    int _8616 = int(_8520.y + 0.5);\n    float _8621 = 0.3257350027561187744140625 * n.y;\n    float _8625 = 0.3257350027561187744140625 * n.z;\n    float _8629 = 0.3257350027561187744140625 * n.x;\n    float _8636 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8643 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8652 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8659 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8672 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8679 = 8 + int(_8525.w);\n    float _8706;\n    float _8719;\n    float _8733;\n    for (int k = 0; k < _8679; k++)\n    {\n        float _8692 = float(k & 1);\n        float _8696 = float((k >> 1) & 1);\n        float _8700 = float((k >> 2) & 1);\n        if (_8692 > 0.5)\n        {\n            _8706 = _8600.x;\n        }\n        else\n        {\n            _8706 = 1.0 - _8600.x;\n        }\n        if (_8696 > 0.5)\n        {\n            _8719 = _8600.y;\n        }\n        else\n        {\n            _8719 = 1.0 - _8600.y;\n        }\n        if (_8700 > 0.5)\n        {\n            _8733 = _8600.z;\n        }\n        else\n        {\n            _8733 = 1.0 - _8600.z;\n        }\n        float _8743 = (_8706 * _8719) * _8733;\n        if (!(_8743 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8756 = min(_8596 + vec3(_8692, _8696, _8700), _8587);\n        int _8776 = int(((_8520.x + _8756.x) + (_8515.x * (_8756.y + (_8515.y * _8756.z)))) + 0.5);\n        vec2 _8791 = vec2(float(_8776 % _8616) * 10.0, 1024.0 + (float(_8776 / _8616) * 11.0));\n        vec2 param_4 = _8791 + vec2(9.5, 10.5);\n        vec4 _8799 = fa_gi_fetch(param_4);\n        bool _8802 = _8799.y < 0.5;\n        bool _8811;\n        if (!_8802)\n        {\n            _8811 = _8799.x > _8525.y;\n        }\n        else\n        {\n            _8811 = _8802;\n        }\n        if (_8811)\n        {\n            continue;\n        }\n        vec3 _8823 = _8611 - (_8550 + (_8756 * _8543));\n        float _8826 = length(_8823);\n        vec3 _8832 = _8823 / vec3(max(_8826, 9.9999997473787516355514526367188e-05));\n        float _8842 = max(9.9999997473787516355514526367188e-05, (dot(-_8832, n) + 1.0) * 0.5);\n        float w = _8743 * (_8842 * _8842);\n        vec3 param_5 = _8832;\n        vec2 param_6 = (_8791 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8861 = fa_gi_fetch(param_6);\n        float _8868 = _8826 / max(_8520.z, 9.9999997473787516355514526367188e-05);\n        float _8871 = _8861.x;\n        if (_8868 > _8871)\n        {\n            float _8884 = max(_8861.y - (_8871 * _8871), 0.0);\n            float _8889 = _8868 - _8871;\n            float _8898 = _8884 / max(_8884 + (_8889 * _8889), 9.9999999600419720025001879548654e-13);\n            w *= ((_8898 * _8898) * _8898);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8791 + vec2(0.5, 10.5);\n        vec2 param_8 = _8791 + vec2(1.5, 10.5);\n        vec2 param_9 = _8791 + vec2(2.5, 10.5);\n        vec2 param_10 = _8791 + vec2(3.5, 10.5);\n        vec2 param_11 = _8791 + vec2(4.5, 10.5);\n        vec2 param_12 = _8791 + vec2(5.5, 10.5);\n        vec2 param_13 = _8791 + vec2(6.5, 10.5);\n        vec2 param_14 = _8791 + vec2(7.5, 10.5);\n        vec2 param_15 = _8791 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8621)) + (fa_gi_fetch(param_9).xyz * _8625)) + (fa_gi_fetch(param_10).xyz * _8629)) + (fa_gi_fetch(param_11).xyz * _8636)) + (fa_gi_fetch(param_12).xyz * _8643)) + (fa_gi_fetch(param_13).xyz * _8652)) + (fa_gi_fetch(param_14).xyz * _8659)) + (fa_gi_fetch(param_15).xyz * _8672)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8572 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9023;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9023 = _8525.x;\n    }\n    else\n    {\n        _9023 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8520.w * _9023);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9047 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9052 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9057 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9057) && (k < 8); k++)\n    {\n        int param = _9052 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9047;\n        vec3 _9082 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9087 = param_3 * left;\n        acc += (_9082 * _9087);\n        left -= _9087;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9116 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9116;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9158 = vec4(fa_world_pos, 1.0);\n        vec2 _9177 = vec2(dot(fa_mesh_fs_params[26], _9158), dot(fa_mesh_fs_params[27], _9158)) / vec2(max(dot(fa_mesh_fs_params[28], _9158), 9.9999997473787516355514526367188e-05));\n        float _9186;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9186 = (_9177.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9186 = 0.5 - (_9177.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9177.x * 0.5) + 0.5, _9186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _870 = (c - (ru * hx)) - p;\n        vec3 _876 = ru * (2.0 * hx);\n        float _882 = max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    vec3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    vec3 _970 = q - c;\n    vec2 xy = vec2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = atan(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1023 = fa_light_base(param);\n    bool _1027 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1023;\n    vec4 _1031 = fa_light_texel(param_1);\n    int param_2 = _1023 + 1;\n    vec4 _1036 = fa_light_texel(param_2);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    vec3 l;\n    if (_1053)\n    {\n        l = normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            vec4 _1067 = fa_light_texel(param_3);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                vec4 _1077 = fa_light_texel(param_4);\n                int param_5 = _1023 + 5;\n                vec4 _1082 = fa_light_texel(param_5);\n                vec2 param_6 = _1067.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1112 = _1031.xyz;\n        vec3 _1114 = _1112 - world_pos;\n        vec3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = max(_1117 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1023 + 4;\n            vec4 _1141 = fa_light_texel(param_9);\n            int param_10 = _1023 + 5;\n            vec4 _1146 = fa_light_texel(param_10);\n            int param_11 = _1023 + 6;\n            vec4 _1151 = fa_light_texel(param_11);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            vec3 _1159 = normalize(fa_light_texel(param_12).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            vec3 r = vec3(0.0);\n            vec3 _1178 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            vec3 param_13 = _1112;\n            vec3 param_14 = _1159;\n            vec3 param_15 = _1141.xyz;\n            vec3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / vec3(max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            vec4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            vec4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            vec4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5)\n            {\n                vec3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                vec3 _1329 = fa_light_texel(param_25).xyz;\n                vec3 _1333 = fa_light_texel(param_26).xyz;\n                vec3 _1342 = vec3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                vec3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1373 = vec2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / vec2(max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                vec2 param_31 = _1307.xy + (vec2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1023 + 7;\n            vec4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                vec2 param_37 = _1407.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                vec4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1023 + 7;\n                vec4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    vec4 _1476 = fa_light_texel(param_44);\n                    vec3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    vec4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1023 + 5;\n                    vec4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        vec3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / max(dot(_1498, _1480) * (sqrt(max(1.0 - (_1505 * _1505), 0.0)) / max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1454.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        vec2 param_49 = _1459.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1480;\n                        vec3 param_52 = _1485.xyz;\n                        vec3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10357 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10357 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10357, atten, 1.0, dist, _1590);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2346 = fa_shadows[24].w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2429 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2435 = vec2(cos(_2429), sin(_2429));\n    vec2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2482));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = clamp(((max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2579));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2625 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2630 = clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = min(_2636 / max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2649 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2649 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2674 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < fa_shadows[ci * 1 + 16].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2726 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2726 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2674.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2644, 3.0)) * 0.5) / _2625;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(fa_shadows[25].x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3212 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3231 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3119 - (fa_shadow_split_at(param_7) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3399 = vec4(fa_world_pos, 1.0);\n        float _3405 = dot(fa_mesh_fs_params[28], _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3424 = vec2(dot(fa_mesh_fs_params[26], _3399), dot(fa_mesh_fs_params[27], _3399)) / vec2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                vec4 _3492 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3429, _3433) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3541 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3564 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2784 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2804 = fa_light_texel(param);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    vec4 _2818 = fa_light_texel(param_1);\n    int param_2 = _2814 + 1;\n    vec4 _2823 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - fa_shadows[27].xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    vec4 _2881 = fa_light_texel(param_6);\n    int param_7 = _2867 + 4;\n    vec4 _2886 = fa_light_texel(param_7);\n    int param_8 = _2867 + 5;\n    vec4 _2891 = fa_light_texel(param_8);\n    float _2903 = _2891.x * max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = min(sqrt(1.0 - (_2931 * _2931)) / max(abs(dot(n, world - lpos)) / max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    vec4 _2975 = vec4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    vec2 _2997 = vec2(dot(fa_light_texel(param_4), _2975), dot(fa_light_texel(param_5), _2975)) / vec2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    vec2 param_9 = _2997;\n    vec4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * min(_2950, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3621 = fa_light_texel(param);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3647 = vec4(world, 1.0);\n            float _3652 = dot(fa_mesh_fs_params[28], _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3669 = vec2(dot(fa_mesh_fs_params[26], _3647), dot(fa_mesh_fs_params[27], _3647)) / vec2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    ivec2 _3719 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3730 = clamp(ivec2(vec2(_3674, _3678) * fa_mesh_fs_params[24].zw), ivec2(0), _3719 - ivec2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3749 = texelFetch(fa_screen_tex_fa_shadow_smp, _3730, 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3730 + ivec2(-1);\n                        ivec2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3788;\n                        ivec2 param_7 = _3730 + ivec2(0, -1);\n                        ivec2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3803;\n                        ivec2 param_13 = _3730 + ivec2(1, -1);\n                        ivec2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3818;\n                        ivec2 param_19 = _3730 + ivec2(-1, 0);\n                        ivec2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3833;\n                        ivec2 param_25 = _3730 + ivec2(1, 0);\n                        ivec2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3848;\n                        ivec2 param_31 = _3730 + ivec2(-1, 1);\n                        ivec2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3863;\n                        ivec2 param_37 = _3730 + ivec2(0, 1);\n                        ivec2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3878;\n                        ivec2 param_43 = _3730 + ivec2(1);\n                        ivec2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6043 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6063 = fa_light_texel(param);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    vec3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        vec3 _6135 = _6110 + (l * (_6127 * len));\n        vec4 _6141 = vec4(_6135, 1.0);\n        float _6146 = dot(fa_mesh_fs_params[28], _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6164 = vec2(dot(fa_mesh_fs_params[26], _6141), dot(fa_mesh_fs_params[27], _6141)) / vec2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        vec4 _6234 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6169, _6173) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(fa_mesh_fs_params[29].xyz, _6135) + fa_mesh_fs_params[29].w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6169, 0.5 - _6168), min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10440 = _6940.color;\n    float _10441 = _6940.attenuation;\n    float _10442 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6);\n        _10442 = _6954;\n        _10440 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10441 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10442 = _6990;\n            _10440 *= _6990;\n        }\n    }\n    bool _7000 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10441 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10442 *= _7031;\n        _10440 *= _7031;\n    }\n    float _7044 = _10441;\n    float _7045 = _7044 * _6914;\n    _10441 = _7045;\n    vec3 _7049 = _10440;\n    vec3 _7050 = _7049 * _6914;\n    _10440 = _7050;\n    return LightSample(_6940.direction, _7050, _7045, _10442, _6940._distance, _6940.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7084 = v - (n * dot(v, n));\n    vec3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7151 = a * inversesqrt(_7133);\n    vec3 _7156 = b * inversesqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            vec3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7259;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7308 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7334 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7360 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7386 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7308;\n    vec3 param_1 = _7334;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7334;\n    vec3 param_7 = _7360;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7360;\n    vec3 param_13 = _7386;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7386;\n    vec3 param_19 = _7308;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7655 = bvec4(_7569);\n        vec4 param_16 = vec4(_7655.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7655.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7655.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7655.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            vec2 _10710 = sum;\n            _10710.y = _10710.y + _7666;\n            sum = _10710;\n        }\n        else\n        {\n            vec2 _10713 = sum;\n            _10713.x = _10713.x + _7666;\n            sum = _10713;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7690 = fa_light_base(param);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    vec4 _7712 = fa_light_texel(param_4);\n    int param_5 = _7690 + 5;\n    vec4 _7717 = fa_light_texel(param_5);\n    int param_6 = _7690 + 6;\n    vec4 _7722 = fa_light_texel(param_6);\n    float _7723 = _7722.w;\n    vec3 _7728 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(normalize(fa_light_texel(param_3).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return vec3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    vec3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    vec3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        vec3 _7795 = cross(_7753, -_7728);\n        vec3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        vec3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * inversesqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = max(_7769, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7833 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7833;\n    vec3 param_10 = n;\n    vec3 param_11 = _7728;\n    vec3 param_12 = _7833;\n    vec3 param_13 = n;\n    vec3 param_14 = _7753 * (_7755 * _7750);\n    vec3 param_15 = _7833;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7864;\n    vec2 param_21 = _7864 + vec2(64.0, 0.0);\n    vec4 _7874 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7723;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((vec3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5689 = max(dot(L.nc, l), 0.0);\n    float _5695 = max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7923;\n    if (L.sheen_on)\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7923);\n    vec3 _7936 = normalize(l + v);\n    int param = li;\n    vec3 _7947 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7956 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7936;\n        float param_8 = max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5757 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = max(_5757 * 0.25, 1.0);\n    float _5783 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * pow(sqrt(max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * pow(sqrt(max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5847 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4819 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = min(_4384, min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    vec3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4094, _4104)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    vec3 param = d;\n    vec2 _4181 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    vec2 param_4 = _4181;\n    vec3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    vec2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4177));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4437 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    vec4 _4549;\n    vec4 _4570;\n    vec4 _4584;\n    vec4 _4598;\n    vec4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4549 = fa_mesh_fs_params[47];\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4570 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4584 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4584 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4598 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4598 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4612 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4612 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4570;\n                vec4 param_2 = _4584;\n                vec4 param_3 = _4598;\n                vec4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5377), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5405, v), _5405), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5436 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5436.x) + (vec3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5506 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6356 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6360 = fa_xm_origin(param_1);\n    vec2 _6366 = (uv * _6356) - vec2(0.5);\n    vec2 _6369 = fract(_6366);\n    vec2 _6372 = floor(_6366);\n    vec2 param_2 = _6356;\n    vec2 param_3 = _6360;\n    vec2 param_4 = _6372;\n    vec2 param_5 = _6356;\n    vec2 param_6 = _6360;\n    vec2 param_7 = _6372 + vec2(1.0, 0.0);\n    vec2 param_8 = _6356;\n    vec2 param_9 = _6360;\n    vec2 param_10 = _6372 + vec2(0.0, 1.0);\n    vec2 param_11 = _6356;\n    vec2 param_12 = _6360;\n    vec2 param_13 = _6372 + vec2(1.0);\n    vec3 _6414 = vec3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6414), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6414), vec3(_6369.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6433 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6437 = clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6452));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6487 = fa_env_brdf(param, param_1);\n    vec3 _6511 = ((vec3(1.0) - clamp((f0 * _6487.x) + (vec3(f90) * _6487.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6511;\n    float _6517 = max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6575 = vec4(fa_world_pos, 1.0);\n    float _6580 = dot(fa_mesh_fs_params[28], _6575);\n    vec2 uv0 = vec2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6598 = vec2(dot(fa_mesh_fs_params[26], _6575), dot(fa_mesh_fs_params[27], _6575)) / vec2(_6580);\n        float _6606;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = vec2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6627 = fa_xm_size(param_2);\n        vec2 _6635 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6627);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6635), 0).w > 0.5)\n        {\n            int _6655 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    vec4 _6707 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6635 + vec2(float(dx), float(dy)), vec2(0.0), _6627 - vec2(1.0))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6522)\n    {\n        vec4 _6755 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(fa_mesh_fs_params[28], _6755);\n        uv = vec2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6777 = vec2(dot(fa_mesh_fs_params[26], _6755), dot(fa_mesh_fs_params[27], _6755)) / vec2(_6760);\n            float _6785;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = vec2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(fa_shadows[25].x + 0.5);\n    float _3301 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8094 = ivec2(frag) & ivec2(3);\n    int _8097 = _8094.x;\n    int _8100 = _8094.y;\n    int _8101 = _8100 & 1;\n    int _8114 = _8100 >> 1;\n    return (float((4 * ((2 * ((_8097 & 1) ^ _8101)) + _8101)) + ((2 * ((_8097 >> 1) ^ _8114)) + _8114)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8137 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8137)\n    {\n        vec3 param = c;\n        vec3 _8142 = fa_linear_to_srgb(param);\n        c = _8142;\n    }\n    float _8147 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8152;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8152 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8152 = 0.5;\n    }\n    c = floor((c * _8147) + vec3(_8152)) / vec3(_8147);\n    if (_8137)\n    {\n        vec3 param_2 = c;\n        vec3 _8178 = fa_srgb_to_linear(param_2);\n        c = _8178;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10014 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10014 = -_10014;\n    }\n    vec2 param = fa_uv;\n    vec2 _9291 = fa_retro_uv(param);\n    vec3 _9301 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface _9309 = fa_standard_surface(param_2);\n    vec3 _10045 = _9309.albedo;\n    float _10046 = _9309.alpha;\n    vec3 _10047 = _9309.normal;\n    float _10048 = _9309.metallic;\n    float _10049 = _9309.roughness;\n    float _10050 = _9309.occlusion;\n    vec3 _10051 = _9309.emission;\n    float _10052 = _9309.clearcoat;\n    float _10053 = _9309.clearcoat_roughness;\n    vec3 _10054 = _9309.sheen_color;\n    float _10055 = _9309.sheen_roughness;\n    float _10056 = _9309.anisotropy;\n    float _10057 = _9309.anisotropy_rotation;\n    float _10058 = _9309.specular;\n    float _10059 = _9309.ior;\n    vec3 _10060 = _9309.specular_color;\n    float _10061 = _9309.transmission;\n    float _10062 = _9309.thickness;\n    vec3 _10063 = _9309.attenuation_color;\n    float _10064 = _9309.attenuation_distance;\n    float _10065 = _9309.hair;\n    float _10066 = _9309.hair_shift;\n    float _10067 = _9309.hair_secondary_shift;\n    vec3 _10068 = _9309.hair_secondary_color;\n    float _10069 = _9309.hair_wrap;\n    vec2 _10070 = _9309.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface param_4 = _9309;\n    surface(param_3, param_4);\n    _10045 = param_4.albedo;\n    _10046 = param_4.alpha;\n    _10047 = param_4.normal;\n    _10048 = param_4.metallic;\n    _10049 = param_4.roughness;\n    _10050 = param_4.occlusion;\n    _10051 = param_4.emission;\n    _10052 = param_4.clearcoat;\n    _10053 = param_4.clearcoat_roughness;\n    _10054 = param_4.sheen_color;\n    _10055 = param_4.sheen_roughness;\n    _10056 = param_4.anisotropy;\n    _10057 = param_4.anisotropy_rotation;\n    _10058 = param_4.specular;\n    _10059 = param_4.ior;\n    _10060 = param_4.specular_color;\n    _10061 = param_4.transmission;\n    _10062 = param_4.thickness;\n    _10063 = param_4.attenuation_color;\n    _10064 = param_4.attenuation_distance;\n    _10065 = param_4.hair;\n    _10066 = param_4.hair_shift;\n    _10067 = param_4.hair_secondary_shift;\n    _10068 = param_4.hair_secondary_color;\n    _10069 = param_4.hair_wrap;\n    _10070 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10014;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10045 = param_7;\n    _10047 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10045;\n    }\n    else\n    {\n        vec3 _9349 = normalize(_10047);\n        float _9356 = clamp(_10048, 0.0, 1.0);\n        float _9360 = clamp(_10049, 0.0500000007450580596923828125, 1.0);\n        float _9364 = _9360 * _9360;\n        float _9368 = _9364 * _9364;\n        float _9373 = max(dot(_9349, _9301), 9.9999997473787516355514526367188e-05);\n        float _9379 = 1.0 - _9356;\n        float _9380 = clamp(_10061, 0.0, 1.0) * _9379;\n        vec3 _9389 = (_10045 * _9379) * (1.0 - _9380);\n        vec3 _9396 = mix(vec3(0.039999999105930328369140625), _10045, vec3(_9356));\n        vec3 f0 = _9396;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n        Surface param_10 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n        vec3 param_11 = _9349;\n        vec3 param_12 = _9301;\n        float param_13 = _9356;\n        float param_14 = _9360;\n        vec3 param_15 = _9396;\n        FaLayers _9412 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9349;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9389) * _10050;\n        if (_9412.on)\n        {\n            lit *= _9412.base_scale;\n        }\n        int _9434 = fa_cl_ndir + fa_cl_local;\n        float _9499;\n        for (int ln = 0; ln < _9434; ln++)\n        {\n            int param_17 = ln;\n            int _9447 = fa_cl_light(param_17);\n            int param_18 = _9447;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9447;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10014;\n            LightSample _9463 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9471 = max(dot(_9349, _9463.direction), 0.0);\n            float _9477 = _9463.attenuation * _9463.shadow;\n            vec3 _9482 = normalize(_9463.direction + _9301);\n            float _9487 = max(dot(_9349, _9482), 0.0);\n            float _9492 = max(dot(_9301, _9482), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9412.on)\n                {\n                    _9499 = _9412.f90;\n                }\n                else\n                {\n                    _9499 = 1.0;\n                }\n                int param_22 = _9447;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9349;\n                vec3 param_25 = _9301;\n                vec3 param_26 = _9389;\n                vec3 param_27 = f0;\n                float param_28 = _9499;\n                float param_29 = _9360;\n                float param_30 = _9373;\n                float param_31 = _9477;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9412.on)\n                {\n                    FaLayers param_32 = _9412;\n                    vec3 param_33 = area;\n                    int param_34 = _9447;\n                    vec3 param_35 = _9349;\n                    vec3 param_36 = _9301;\n                    vec3 param_37 = _9463.direction;\n                    float param_38 = _9373;\n                    float param_39 = _9477;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9412.on)\n                {\n                    FaLayers param_40 = _9412;\n                    vec3 param_41 = _9389;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9349;\n                    vec3 param_44 = _9301;\n                    vec3 param_45 = _9463.direction;\n                    vec3 param_46 = _9482;\n                    float param_47 = _9471;\n                    float param_48 = _9373;\n                    float param_49 = _9487;\n                    float param_50 = _9492;\n                    float param_51 = _9364;\n                    float param_52 = _9368;\n                    int param_53 = _9447;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9477));\n                }\n                else\n                {\n                    float _9601 = ((_9487 * _9487) * (_9368 - 1.0)) + 1.0;\n                    int param_54 = _9447;\n                    lit += (((_9389 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9492, 5.0))) * (((_9368 / ((3.1415927410125732421875 * _9601) * _9601)) * (0.5 / max(mix((2.0 * _9471) * _9373, _9471 + _9373, _9364), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9471))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9471 * _9477));\n                }\n            }\n        }\n        FaLayers param_55 = _9412;\n        vec3 param_56 = _9349;\n        vec3 param_57 = _9301;\n        vec3 param_58 = f0;\n        float param_59 = _9360;\n        float param_60 = _10050;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9380 > 0.0)\n        {\n            float _9680;\n            if (_9412.on)\n            {\n                _9680 = _9412.f90;\n            }\n            else\n            {\n                _9680 = 1.0;\n            }\n            float _9688;\n            if (_9412.on)\n            {\n                _9688 = _9412.base_scale;\n            }\n            else\n            {\n                _9688 = 1.0;\n            }\n            Surface param_61 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n            vec3 param_62 = _9349;\n            vec3 param_63 = _9301;\n            float param_64 = _9360;\n            vec3 param_65 = f0;\n            float param_66 = _9680;\n            float param_67 = _9688;\n            float param_68 = _9380;\n            float param_69 = fa_tr_blend;\n            vec3 _9712 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9712;\n        }\n        result = lit;\n    }\n    vec3 _9719 = result;\n    vec3 _9720 = _9719 + _10051;\n    result = _9720;\n    vec3 param_70 = _9720;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9729 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9736;\n    if (!_9729)\n    {\n        _9736 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9736 = _9729;\n    }\n    if (_9736)\n    {\n        vec3 _9745 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9751 = dot(_9745, fa_mesh_fs_params[9].xyz);\n        bool _9755 = fa_mesh_fs_params[9].w > 0.5;\n        float _9756;\n        if (_9755)\n        {\n            _9756 = _9751;\n        }\n        else\n        {\n            _9756 = length(_9745);\n        }\n        float _9768 = _9756 - fa_mesh_fs_params[8].x;\n        if (_9768 > 0.0)\n        {\n            float _9777 = fa_mesh_fs_params[7].w * _9768;\n            float tau = _9777 * _9777;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9793;\n                if (_9755)\n                {\n                    _9793 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9751);\n                }\n                else\n                {\n                    _9793 = fa_mesh_fs_params[0].y;\n                }\n                float _9814 = mix(_9793, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9756, 0.0, 1.0));\n                float _9818 = fa_world_pos.y - _9814;\n                float _9823 = _9814 - fa_mesh_fs_params[8].z;\n                float _9828 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9831 = _9823 <= 0.0;\n                bool _9832 = !_9831;\n                bool _9838;\n                if (_9832)\n                {\n                    _9838 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9838 = _9831;\n                }\n                float _9839;\n                if (_9838)\n                {\n                    _9839 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9839 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0));\n                }\n                bool _9866;\n                if (_9832)\n                {\n                    _9866 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9866 = _9831;\n                }\n                float _9867;\n                if (_9866)\n                {\n                    _9867 = fa_mesh_fs_params[8].y * _9823;\n                }\n                else\n                {\n                    _9867 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9892 = _9828 <= 0.0;\n                bool _9899;\n                if (!_9892)\n                {\n                    _9899 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9899 = _9892;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = fa_mesh_fs_params[8].y * _9828;\n                }\n                else\n                {\n                    _9900 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9828, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9927;\n                if (abs(_9818) < 0.001000000047497451305389404296875)\n                {\n                    _9927 = _9839;\n                }\n                else\n                {\n                    _9927 = (_9900 - _9867) / _9818;\n                }\n                tau += (_9768 * max(_9927, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9756 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9980 = 1.0 - fa_tr_blend;\n        result /= vec3(_9980);\n        _10046 *= _9980;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9997 = fa_retro_depth(param_72);\n        result = _9997;\n    }\n    fa_frag_color = vec4(result, _10046);\n}\n\n",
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
            "inst_name": "_64",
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
            "inst_name": "_299",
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
            "inst_name": "_482",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2332",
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
      }
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _455 = int(fa_skin[0].y);\n    if (_455 < 0)\n    {\n        return;\n    }\n    int param = _455;\n    vec4 _464 = fa_pal_texel(param);\n    int _470 = min(int(_464.x), 64);\n    int _474 = int(_464.y);\n    int _479 = max(int(_464.z), 1);\n    int _483 = int(_464.w);\n    int _486 = _483 & 1;\n    int _487 = 1 + _486;\n    int _491 = _487 + ((_483 >> 1) & 1);\n    if (gl_VertexID >= _474)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _530;\n    for (int i = 0; i < _470; i++)\n    {\n        int param_1 = (_455 + 1) + (i >> 1);\n        vec4 _525 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _530 = _525.xy;\n        }\n        else\n        {\n            _530 = _525.zw;\n        }\n        int _548 = ((int(_530.x) * _474) + gl_VertexID) * _491;\n        int param_2 = _548;\n        int param_3 = _479;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _530.y);\n        if (shading)\n        {\n            if (_486 != 0)\n            {\n                int param_4 = _548 + 1;\n                int param_5 = _479;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _530.y);\n            }\n            if ((_483 & 2) != 0)\n            {\n                int param_6 = _548 + _487;\n                int param_7 = _479;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _530.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _607 = tangent;\n    vec3 _609 = _607.xyz + dt;\n    tangent.x = _609.x;\n    tangent.y = _609.y;\n    tangent.z = _609.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _321 = int(fa_skin[0].x);\n    if (_321 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _356 = _321 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _356;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _356 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _356 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _229 = cross(model[1].xyz, model[2].xyz);\n    float _232 = (dot(model[0].xyz, _229) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_229 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _232, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _232), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _168 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _182;\n    if (!_168)\n    {\n        _182 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _182 = _168;\n    }\n    if (_182)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _99;\n    if (_91)\n    {\n        _99 = p.w > 0.0;\n    }\n    else\n    {\n        _99 = _91;\n    }\n    if (_99)\n    {\n        vec2 _113 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _114 = p;\n        float _117 = p.w;\n        float _128 = p.w;\n        vec2 _129 = (floor(((_114.xy / vec2(_117)) * _113) + vec2(0.5)) / _113) * _128;\n        p.x = _129.x;\n        p.y = _129.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _141;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _141 = uv * p.w;\n    }\n    else\n    {\n        _141 = uv;\n    }\n    return _141;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _641 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _760 = _641.uv;\n    VertexData param_6 = _641;\n    vertex(param_6);\n    _760 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _674 = fa_retro_snap(param_7);\n    vec2 param_8 = _760;\n    vec4 param_9 = _674;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _674;\n}\n\nvoid main()\n{\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    fa_shade_vertex(param_5, param_6, param_7, param_8, param_9, param_10);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4930[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[58];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8078;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8078 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8078 = uv;\n    }\n    return _8078;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1608 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1615;\n    if (!_1608)\n    {\n        _1615 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1615 = _1608;\n    }\n    bool _1623;\n    if (!_1615)\n    {\n        _1623 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1623 = _1615;\n    }\n    bool _1630;\n    if (!_1623)\n    {\n        _1630 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1630 = _1623;\n    }\n    bool _1637;\n    if (!_1630)\n    {\n        _1637 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1637 = _1630;\n    }\n    if (_1637)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1647 = vec4(world_pos, 1.0);\n    float _1653 = dot(fa_mesh_fs_params[16], _1647);\n    if (!(_1653 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1675 = vec2(dot(fa_mesh_fs_params[14], _1647), dot(fa_mesh_fs_params[15], _1647)) / vec2(_1653);\n    int _1679 = int(fa_mesh_fs_params[18].x);\n    int _1683 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1683) + clamp(int(floor(((_1675.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1683 - 1)) * _1679)) + clamp(int(floor(((_1675.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1679 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1759 = fa_cluster_texel(param);\n    return ivec2(int(_1759.x), int(_1759.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6859 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6862 = fwidth(_6859);\n    bool _6865 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6872;\n    if (!_6865)\n    {\n        _6872 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6872 = _6865;\n    }\n    if (_6872)\n    {\n        fa_rt_slope = min(1.5 * _6862, 0.100000001490116119384765625 * _6859);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6888 = fa_cluster_lookup(param);\n    fa_cl_slot = _6888.x;\n    fa_cl_local = _6888.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8062 = fa_linear_to_srgb(param);\n        c = _8062;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8070 = fa_srgb_to_linear(param_1);\n            c = _8070;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _553;\n    if (i.front_facing)\n    {\n        _553 = i.world_normal;\n    }\n    else\n    {\n        _553 = -i.world_normal;\n    }\n    vec3 _577 = normalize(i.world_tangent.xyz - (_553 * dot(_553, i.world_tangent.xyz)));\n    vec3 _604 = normalize(((_577 * m.x) + ((cross(_553, _577) * i.world_tangent.w) * m.y)) + (_553 * m.z));\n    vec3 _607;\n    if (i.front_facing)\n    {\n        _607 = _604;\n    }\n    else\n    {\n        _607 = -_604;\n    }\n    return _607;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8210 = fa_tex_fix(param_2, param_3);\n    vec4 _10733 = base_t;\n    _10733.x = _8210.x;\n    _10733.y = _8210.y;\n    _10733.z = _8210.z;\n    base_t = _10733;\n    vec4 _8224 = (_10733 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10460 = i.world_normal;\n    vec2 _10483 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8259 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8259 * 2.0) - vec3(1.0);\n        bool _8266 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8273;\n        if (_8266)\n        {\n            _8273 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8273 = _8266;\n        }\n        if (_8273)\n        {\n            _10483 = m.xy;\n        }\n        else\n        {\n            vec3 _8282 = m;\n            vec2 _8284 = _8282.xy * fa_mesh_fs_params[6].x;\n            vec3 _10741 = _8282;\n            _10741.x = _8284.x;\n            _10741.y = _8284.y;\n            m = _10741;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10741;\n            _10460 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8314 = fa_tex_fix(param_12, param_13);\n    vec4 _10744 = mrt;\n    _10744.x = _8314.x;\n    _10744.y = _8314.y;\n    _10744.z = _8314.z;\n    mrt = _10744;\n    vec4 _8344 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8344.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8355 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8387 = fa_tex_fix(param_20, param_21);\n    float _10465 = fa_mesh_fs_params[20].x;\n    float _10466 = fa_mesh_fs_params[20].y;\n    float _10469 = fa_mesh_fs_params[20].z;\n    float _10468 = fa_mesh_fs_params[21].w;\n    float _10471 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10465 *= _8355.y;\n            _10466 *= _8355.z;\n            _10468 *= _8344.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10469 *= mrt.x;\n            _10471 *= mrt.w;\n        }\n    }\n    return Surface(_8224.xyz, _8224.w, _10460, clamp(fa_mesh_fs_params[5].x * _8314.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8314.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8355.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8387), _10465, _10466, fa_mesh_fs_params[21].xyz, _10468, _10469, fa_mesh_fs_params[20].w, _10471, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10483);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1839 = rect.zw - rect.xy;\n    vec2 _1843 = _1839 * atlas;\n    vec2 _1847 = ddx * _1843;\n    vec2 _1851 = ddy * _1843;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1839), clamp(0.5 * log2(max(max(dot(_1847, _1847), dot(_1851, _1851)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1884 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1891;\n    if (!_1884)\n    {\n        _1891 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1891 = _1884;\n    }\n    if (_1891)\n    {\n        return;\n    }\n    vec3 _1897 = dFdx(world_pos);\n    vec3 _1900 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1904 = fa_cluster_texel(param);\n    int _1908 = int(_1904.w);\n    if (_1908 < 1)\n    {\n        return;\n    }\n    int _1918 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1918;\n    vec4 _1922 = fa_light_texel(param_1);\n    vec2 _1925 = _1922.yz;\n    int _1929 = int(_1922.w);\n    int param_2 = _1918 + 1;\n    vec4 _1934 = fa_light_texel(param_2);\n    float _1935 = _1934.x;\n    int _1941 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1945 = int(_1904.z);\n    vec3 _2210;\n    for (int k = 0; k < _1908; k++)\n    {\n        int _1958 = _1945 + k;\n        int param_3 = _1929 + (_1958 >> 2);\n        int _1975 = (_1918 + 2) + (int(fa_light_texel(param_3)[_1958 & 3]) * 7);\n        int param_4 = _1975 + 6;\n        vec4 _1980 = fa_light_texel(param_4);\n        if (((int(_1980.w + 0.5) >> _1941) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1975;\n        vec4 _1995 = fa_light_texel(param_5);\n        int param_6 = _1975 + 1;\n        vec4 _2000 = fa_light_texel(param_6);\n        int param_7 = _1975 + 2;\n        vec4 _2005 = fa_light_texel(param_7);\n        vec3 _2008 = _1995.xyz;\n        float _2013 = dot(_2008, world_pos) + _1995.w;\n        vec3 _2015 = _2000.xyz;\n        float _2020 = dot(_2015, world_pos) + _2000.w;\n        vec3 _2022 = _2005.xyz;\n        float _2027 = dot(_2022, world_pos) + _2005.w;\n        bool _2032 = abs(_2013) > 0.5;\n        bool _2040;\n        if (!_2032)\n        {\n            _2040 = abs(_2020) > 0.5;\n        }\n        else\n        {\n            _2040 = _2032;\n        }\n        bool _2048;\n        if (!_2040)\n        {\n            _2048 = abs(_2027) > 0.5;\n        }\n        else\n        {\n            _2048 = _2040;\n        }\n        if (_2048)\n        {\n            continue;\n        }\n        float _2063 = clamp(dot(geo_normal, normalize(_2022)) * _1980.z, 0.0, 1.0);\n        if (_2063 <= 0.0)\n        {\n            continue;\n        }\n        float _2083 = (clamp((0.5 - abs(_2027)) * 10.0, 0.0, 1.0) * _2063) * _1980.x;\n        vec2 _2091 = vec2(_2013 + 0.5, 0.5 - _2020);\n        vec2 _2101 = vec2(dot(_2008, _1897), dot(_2015, _1897));\n        vec2 _2111 = vec2(dot(_2008, _1900), dot(_2015, _1900));\n        int param_8 = _1975 + 5;\n        vec4 _2116 = fa_light_texel(param_8);\n        int param_9 = _1975 + 3;\n        vec4 _2121 = fa_light_texel(param_9);\n        int param_10 = _1975 + 4;\n        vec4 _2126 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2116.xyz;\n        bool _2136 = _2121.z > _2121.x;\n        if (_2136)\n        {\n            vec4 param_11 = _2121;\n            vec2 param_12 = _2091;\n            vec2 param_13 = _1925;\n            vec2 param_14 = _2101;\n            vec2 param_15 = _2111;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1935 > 0.5) && (_1935 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2162 = fa_dc_to_linear(param_16);\n                vec4 _10560 = tx;\n                _10560.x = _2162.x;\n                _10560.y = _2162.y;\n                _10560.z = _2162.z;\n                tx = _10560;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2083 * tex_a) * _2116.w, 0.0, 1.0)));\n        if (_2126.z > _2126.x)\n        {\n            vec4 param_17 = _2126;\n            vec2 param_18 = _2091;\n            vec2 param_19 = _1925;\n            vec2 param_20 = _2101;\n            vec2 param_21 = _2111;\n            vec4 _2206 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1935 > 1.5)\n            {\n                vec3 param_22 = _2206.xyz;\n                vec3 _2216 = fa_dc_to_srgb(param_22);\n                _2210 = _2216;\n            }\n            else\n            {\n                _2210 = _2206.xyz;\n            }\n            vec3 _2225 = (_2210 * 2.0) - vec3(1.0);\n            vec2 _2230 = _2225.xy * _1980.y;\n            vec3 _2252 = (normalize(_2008) * _2230.x) + (normalize(_2015) * _2230.y);\n            vec3 _2255 = normalize(normal);\n            normal = normalize(mix(_2255, normalize((_2255 * max(_2225.z, 0.0500000007450580596923828125)) + (_2252 - (_2255 * dot(_2255, _2252)))), vec3(clamp(_2083 * (_2136 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4855 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4863 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4866 = int(_4855);\n    int _4869 = int(_4863);\n    float _4879 = _4863 - float(_4869);\n    int _4934 = (_4866 * 9) + _4869;\n    int _4954 = ((_4866 + 1) * 9) + _4869;\n    return mix(mix(_4930[_4934], _4930[_4934 + 1], _4879), mix(_4930[_4954], _4930[_4954 + 1], _4879), _4855 - float(_4866));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10369 = false;\n    float _10370 = 1.0;\n    float _10371 = 1.0;\n    float _10372 = 1.0;\n    float _10373 = 0.0;\n    float _10374 = 0.0;\n    float _10375 = 0.0;\n    float _10376 = 0.0;\n    float _10378 = 1.0;\n    bool _10379 = false;\n    vec3 _10380 = vec3(0.0);\n    float _10381 = 1.0;\n    float _10382 = 1.0;\n    float _10383 = 1.0;\n    float _10384 = 0.0;\n    float _10385 = 0.0;\n    vec3 _10386 = vec3(1.0, 0.0, 0.0);\n    vec3 _10387 = vec3(0.0, 0.0, 1.0);\n    float _10388 = 1.0;\n    float _10389 = 1.0;\n    bool _10390 = false;\n    float _10391 = 0.0;\n    vec3 _10392 = vec3(1.0, 0.0, 0.0);\n    float _10393 = 0.0;\n    float _10394 = 0.0;\n    vec3 _10395 = vec3(1.0);\n    float _10396 = 0.0;\n    float _5014 = clamp(s.specular, 0.0, 1.0);\n    float _5018 = clamp(s.ior, 1.0, 3.0);\n    bool _5023 = (_5014 != 1.0) || (_5018 != 1.5);\n    bool _5032;\n    if (!_5023)\n    {\n        _5032 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5032 = _5023;\n    }\n    if (_5032)\n    {\n        float _5040 = (_5018 - 1.0) / (_5018 + 1.0);\n        f0 = mix(min(vec3(_5040 * _5040) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5014, s.albedo, vec3(metallic));\n        _10370 = mix(_5014, 1.0, metallic);\n        _10369 = true;\n    }\n    float _5067 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5067 > 0.0)\n    {\n        float _5075 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10373 = _5067;\n        _10374 = _5075;\n        float _5082 = _5075 * _5075;\n        _10375 = _5082;\n        _10376 = _5082 * _5082;\n        float _5094 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10378 = _5094;\n        _10371 = 1.0 - (_5067 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5094, 0.0, 1.0), 5.0))));\n        _10369 = true;\n    }\n    vec3 _5113 = max(s.sheen_color, vec3(0.0));\n    float _5122 = max(_5113.x, max(_5113.y, _5113.z));\n    if (_5122 > 0.0)\n    {\n        float _5130 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10379 = true;\n        _10380 = _5113;\n        _10381 = _5130;\n        _10382 = _5130 * _5130;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5130;\n        float _5147 = fa_sheen_albedo(param, param_1);\n        _10384 = _5147;\n        _10383 = 1.0 - min(_5122 * _5147, 1.0);\n        _10369 = true;\n    }\n    _10372 = _10371 * _10383;\n    float _5166 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5166 != 0.0)\n    {\n        vec3 _5181 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5181;\n        if (dot(_5181, _5181) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5193 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5193.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5193.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5193.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5197 = t;\n        vec3 _5198 = normalize(_5197);\n        t = _5198;\n        vec3 _5223 = normalize((_5198 * cos(s.anisotropy_rotation)) + ((cross(n, _5198) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10386 = _5223;\n        _10387 = cross(n, _5223);\n        float _5233 = roughness * roughness;\n        float _5239 = mix(_5233, 1.0, _5166 * _5166);\n        bool _5241 = _5166 > 0.0;\n        _10388 = _5241 ? _5239 : _5233;\n        _10389 = _5241 ? _5233 : _5239;\n        _10385 = _5166;\n        _10369 = true;\n    }\n    float _5258 = clamp(s.hair, 0.0, 1.0);\n    if (_5258 > 0.0)\n    {\n        vec3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5288 = t_1;\n        vec3 _5289 = normalize(_5288);\n        t_1 = _5289;\n        vec3 _5298 = cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10392 = normalize((t_1 * s.hair_flow.x) + (_5298 * s.hair_flow.y));\n        }\n        else\n        {\n            _10392 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5298 * sin(s.anisotropy_rotation)));\n        }\n        _10390 = true;\n        _10391 = _5258;\n        _10393 = clamp(s.hair_shift, -1.0, 1.0);\n        _10394 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10395 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10396 = clamp(s.hair_wrap, 0.0, 1.0) * _5258;\n        _10369 = true;\n    }\n    return FaLayers(_10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, i.world_normal, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387, _10388, _10389, _10390, _10391, _10392, _10393, _10394, _10395, _10396);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4022 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4022;\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4668 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4673 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4668 > 0.0005000000237487256526947021484375)\n    {\n        if (_4673)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4668;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4668;\n        }\n    }\n    bool _4724 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4724)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4755 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4755)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4673 || _4724) || _4755)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb;\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4042 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4045 = _4042.x;\n    float _4047 = _4042.z;\n    vec2 e = vec2(_4045, _4047);\n    if (_4042.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4047)) * ((_4045 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4045)) * ((_4047 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8510 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8515 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8520 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8525 = fa_light_texel(param_3);\n    bool _8528 = _8525.z < 0.5;\n    bool _8536;\n    if (!_8528)\n    {\n        _8536 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8536 = _8528;\n    }\n    if (_8536)\n    {\n        return vec3(0.0);\n    }\n    float _8543 = max(_8510.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8546 = _8515.xyz;\n    vec3 _8550 = _8510.xyz;\n    vec3 _8554 = (fa_world_pos - _8550) / vec3(_8543);\n    vec3 _8563 = min(_8554 + vec3(0.5), (_8546 - vec3(0.5)) - _8554);\n    float _8572 = min(_8563.x, min(_8563.y, _8563.z));\n    if (!(_8572 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8587 = _8546 - vec3(1.0);\n    vec3 _8588 = clamp(_8554, vec3(0.0), _8587);\n    vec3 _8596 = min(floor(_8588), max(_8546 - vec3(2.0), vec3(0.0)));\n    vec3 _8600 = _8588 - _8596;\n    vec3 _8611 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8543));\n    int _8616 = int(_8520.y + 0.5);\n    float _8621 = 0.3257350027561187744140625 * n.y;\n    float _8625 = 0.3257350027561187744140625 * n.z;\n    float _8629 = 0.3257350027561187744140625 * n.x;\n    float _8636 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8643 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8652 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8659 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8672 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8679 = 8 + int(_8525.w);\n    float _8706;\n    float _8719;\n    float _8733;\n    for (int k = 0; k < _8679; k++)\n    {\n        float _8692 = float(k & 1);\n        float _8696 = float((k >> 1) & 1);\n        float _8700 = float((k >> 2) & 1);\n        if (_8692 > 0.5)\n        {\n            _8706 = _8600.x;\n        }\n        else\n        {\n            _8706 = 1.0 - _8600.x;\n        }\n        if (_8696 > 0.5)\n        {\n            _8719 = _8600.y;\n        }\n        else\n        {\n            _8719 = 1.0 - _8600.y;\n        }\n        if (_8700 > 0.5)\n        {\n            _8733 = _8600.z;\n        }\n        else\n        {\n            _8733 = 1.0 - _8600.z;\n        }\n        float _8743 = (_8706 * _8719) * _8733;\n        if (!(_8743 > 0.0))\n        {\n            continue;\n        }\n        vec3 _8756 = min(_8596 + vec3(_8692, _8696, _8700), _8587);\n        int _8776 = int(((_8520.x + _8756.x) + (_8515.x * (_8756.y + (_8515.y * _8756.z)))) + 0.5);\n        vec2 _8791 = vec2(float(_8776 % _8616) * 10.0, 1024.0 + (float(_8776 / _8616) * 11.0));\n        vec2 param_4 = _8791 + vec2(9.5, 10.5);\n        vec4 _8799 = fa_gi_fetch(param_4);\n        bool _8802 = _8799.y < 0.5;\n        bool _8811;\n        if (!_8802)\n        {\n            _8811 = _8799.x > _8525.y;\n        }\n        else\n        {\n            _8811 = _8802;\n        }\n        if (_8811)\n        {\n            continue;\n        }\n        vec3 _8823 = _8611 - (_8550 + (_8756 * _8543));\n        float _8826 = length(_8823);\n        vec3 _8832 = _8823 / vec3(max(_8826, 9.9999997473787516355514526367188e-05));\n        float _8842 = max(9.9999997473787516355514526367188e-05, (dot(-_8832, n) + 1.0) * 0.5);\n        float w = _8743 * (_8842 * _8842);\n        vec3 param_5 = _8832;\n        vec2 param_6 = (_8791 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _8861 = fa_gi_fetch(param_6);\n        float _8868 = _8826 / max(_8520.z, 9.9999997473787516355514526367188e-05);\n        float _8871 = _8861.x;\n        if (_8868 > _8871)\n        {\n            float _8884 = max(_8861.y - (_8871 * _8871), 0.0);\n            float _8889 = _8868 - _8871;\n            float _8898 = _8884 / max(_8884 + (_8889 * _8889), 9.9999999600419720025001879548654e-13);\n            w *= ((_8898 * _8898) * _8898);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _8791 + vec2(0.5, 10.5);\n        vec2 param_8 = _8791 + vec2(1.5, 10.5);\n        vec2 param_9 = _8791 + vec2(2.5, 10.5);\n        vec2 param_10 = _8791 + vec2(3.5, 10.5);\n        vec2 param_11 = _8791 + vec2(4.5, 10.5);\n        vec2 param_12 = _8791 + vec2(5.5, 10.5);\n        vec2 param_13 = _8791 + vec2(6.5, 10.5);\n        vec2 param_14 = _8791 + vec2(7.5, 10.5);\n        vec2 param_15 = _8791 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8621)) + (fa_gi_fetch(param_9).xyz * _8625)) + (fa_gi_fetch(param_10).xyz * _8629)) + (fa_gi_fetch(param_11).xyz * _8636)) + (fa_gi_fetch(param_12).xyz * _8643)) + (fa_gi_fetch(param_13).xyz * _8652)) + (fa_gi_fetch(param_14).xyz * _8659)) + (fa_gi_fetch(param_15).xyz * _8672)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8572 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9023;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9023 = _8525.x;\n    }\n    else\n    {\n        _9023 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8520.w * _9023);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9047 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9052 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9057 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9057) && (k < 8); k++)\n    {\n        int param = _9052 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9047;\n        vec3 _9082 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9087 = param_3 * left;\n        acc += (_9082 * _9087);\n        left -= _9087;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9116 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9116;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9158 = vec4(fa_world_pos, 1.0);\n        vec2 _9177 = vec2(dot(fa_mesh_fs_params[26], _9158), dot(fa_mesh_fs_params[27], _9158)) / vec2(max(dot(fa_mesh_fs_params[28], _9158), 9.9999997473787516355514526367188e-05));\n        float _9186;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9186 = (_9177.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9186 = 0.5 - (_9177.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9177.x * 0.5) + 0.5, _9186) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6829;\n    if (fa_lm.z > 0.5)\n    {\n        _6829 = 0.0;\n    }\n    else\n    {\n        _6829 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6840 = _6829 < 1.0;\n    bool _6846;\n    if (_6840)\n    {\n        int param = li;\n        _6846 = fa_light_baked(param);\n    }\n    else\n    {\n        _6846 = _6840;\n    }\n    return _6846 ? _6829 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _857 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _870 = (c - (ru * hx)) - p;\n        vec3 _876 = ru * (2.0 * hx);\n        float _882 = max(dot(_876, _876), 9.9999999392252902907785028219223e-09);\n        float _886 = dot(_870, _876);\n        float t = clamp((-_886) / _882, 0.0, 1.0);\n        if (_857)\n        {\n            float _901 = dot(r, _876);\n            float _907 = _882 - (_901 * _901);\n            if (abs(_907) > (9.9999997473787516355514526367188e-06 * _882))\n            {\n                t = clamp(((dot(r, _870) * _901) - _886) / _907, 0.0, 1.0);\n            }\n        }\n        return (p + _870) + (_876 * t);\n    }\n    vec3 q = p;\n    float _939 = dot(r, axis);\n    bool _947;\n    if (_857)\n    {\n        _947 = abs(_939) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _947 = _857;\n    }\n    if (_947)\n    {\n        float _957 = dot(c - p, axis) / _939;\n        if (_957 > 0.0)\n        {\n            q = p + (r * _957);\n        }\n    }\n    vec3 _970 = q - c;\n    vec2 xy = vec2(dot(_970, ru), dot(_970, uu));\n    if (shape > 0.5)\n    {\n        float _985 = length(xy);\n        if (_985 > hx)\n        {\n            xy *= (hx / _985);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _619 = abs(d);\n    float _621 = _619.x;\n    float _623 = _619.y;\n    bool _624 = _621 >= _623;\n    bool _632;\n    if (_624)\n    {\n        _632 = _621 >= _619.z;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    int _633;\n    if (_632)\n    {\n        _633 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _647;\n        if (_623 >= _619.z)\n        {\n            _647 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _647 = (d.z > 0.0) ? 4 : 5;\n        }\n        _633 = _647;\n    }\n    return _633;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _777 = dot(d, right);\n    float _781 = dot(d, up);\n    float _792;\n    if (((_777 * _777) + (_781 * _781)) > 1.0000000133514319600180897396058e-10)\n    {\n        _792 = atan(_781, _777) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _792 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_792 - floor(_792)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1023 = fa_light_base(param);\n    bool _1027 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1023;\n    vec4 _1031 = fa_light_texel(param_1);\n    int param_2 = _1023 + 1;\n    vec4 _1036 = fa_light_texel(param_2);\n    float _1039 = _1036.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1051 = _1027 && (_1039 > 2.5);\n    fa_light_is_area = _1051;\n    bool _1053 = _1039 < 0.5;\n    vec3 l;\n    if (_1053)\n    {\n        l = normalize(_1031.xyz);\n        if (_1027)\n        {\n            int param_3 = _1023 + 6;\n            vec4 _1067 = fa_light_texel(param_3);\n            if (_1067.z > 0.5)\n            {\n                int param_4 = _1023 + 4;\n                vec4 _1077 = fa_light_texel(param_4);\n                int param_5 = _1023 + 5;\n                vec4 _1082 = fa_light_texel(param_5);\n                vec2 param_6 = _1067.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1077.xyz) * _1077.w, (-dot(world_pos, _1082.xyz)) * _1082.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1112 = _1031.xyz;\n        vec3 _1114 = _1112 - world_pos;\n        vec3 to_light = _1114;\n        float _1117 = length(_1114);\n        float reach = _1117;\n        bool front = true;\n        if (_1051)\n        {\n            int param_8 = _1023 + 7;\n            reach = max(_1117 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1023 + 4;\n            vec4 _1141 = fa_light_texel(param_9);\n            int param_10 = _1023 + 5;\n            vec4 _1146 = fa_light_texel(param_10);\n            int param_11 = _1023 + 6;\n            vec4 _1151 = fa_light_texel(param_11);\n            float _1152 = _1151.w;\n            int param_12 = _1023 + 2;\n            vec3 _1159 = normalize(fa_light_texel(param_12).xyz);\n            bool _1161 = _1152 > 1.5;\n            bool _1169;\n            if (!_1161)\n            {\n                _1169 = dot(_1159, to_light) < 0.0;\n            }\n            else\n            {\n                _1169 = _1161;\n            }\n            front = _1169;\n            vec3 r = vec3(0.0);\n            vec3 _1178 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1182 = dot(n, n) > 0.5;\n            bool _1190;\n            if (_1182)\n            {\n                _1190 = dot(_1178, _1178) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1190 = _1182;\n            }\n            if (_1190)\n            {\n                r = reflect(-normalize(_1178), normalize(n));\n            }\n            vec3 param_13 = _1112;\n            vec3 param_14 = _1159;\n            vec3 param_15 = _1141.xyz;\n            vec3 param_16 = _1146.xyz;\n            float param_17 = _1141.w;\n            float param_18 = _1146.w;\n            float param_19 = _1152;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1226 = length(to_light);\n        dist = _1226;\n        l = to_light / vec3(max(_1226, 9.9999997473787516355514526367188e-05));\n        float _1240 = reach / max(_1031.w, 0.001000000047497451305389404296875);\n        float _1246 = clamp(1.0 - (_1240 * _1240), 0.0, 1.0);\n        float _1248;\n        if (front)\n        {\n            _1248 = _1246 * _1246;\n        }\n        else\n        {\n            _1248 = 0.0;\n        }\n        atten = _1248;\n        bool _1259 = _1039 < 2.5;\n        if ((_1039 > 1.5) && _1259)\n        {\n            int param_22 = _1023 + 2;\n            vec4 _1267 = fa_light_texel(param_22);\n            float _1277 = _1267.w;\n            int param_23 = _1023 + 3;\n            vec4 _1282 = fa_light_texel(param_23);\n            float _1283 = _1282.x;\n            float cos_inner = _1283;\n            if (_1283 > 1.5)\n            {\n                cos_inner = mix(_1277, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1277, cos_inner, dot(-l, normalize(_1267.xyz)));\n        }\n        if (_1027 && (_1039 < 1.5))\n        {\n            int param_24 = _1023 + 6;\n            vec4 _1307 = fa_light_texel(param_24);\n            if (_1307.z > 0.5)\n            {\n                vec3 _1315 = -to_light;\n                int param_25 = _1023 + 4;\n                int param_26 = _1023 + 5;\n                vec3 _1329 = fa_light_texel(param_25).xyz;\n                vec3 _1333 = fa_light_texel(param_26).xyz;\n                vec3 _1342 = vec3(dot(_1315, _1329), dot(_1315, _1333), dot(_1315, cross(_1329, _1333)));\n                vec3 param_27 = _1342;\n                int _1346 = fa_cube_face(param_27);\n                int param_28 = _1346;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1373 = vec2(dot(_1342, cross(param_29, param_30)), dot(_1342, param_30)) / vec2(max(dot(_1342, param_29), 9.9999997473787516355514526367188e-05));\n                int _1377 = _1346 / 3;\n                vec2 param_31 = _1307.xy + (vec2(float(_1346 - (_1377 * 3)), float(_1377)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1373.x), 0.5 - (0.5 * _1373.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1023 + 7;\n            vec4 _1407 = fa_light_texel(param_33);\n            if (_1407.z > 0.5)\n            {\n                int param_34 = _1023 + 2;\n                int param_35 = _1023 + 4;\n                int param_36 = _1023 + 5;\n                vec2 param_37 = _1407.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1027 && _1259)\n            {\n                int param_42 = _1023 + 6;\n                vec4 _1454 = fa_light_texel(param_42);\n                int param_43 = _1023 + 7;\n                vec4 _1459 = fa_light_texel(param_43);\n                bool _1462 = _1454.z > 0.5;\n                bool _1469;\n                if (!_1462)\n                {\n                    _1469 = _1459.z > 0.5;\n                }\n                else\n                {\n                    _1469 = _1462;\n                }\n                if (_1469)\n                {\n                    int param_44 = _1023 + 2;\n                    vec4 _1476 = fa_light_texel(param_44);\n                    vec3 _1480 = normalize(_1476.xyz);\n                    int param_45 = _1023 + 4;\n                    vec4 _1485 = fa_light_texel(param_45);\n                    int param_46 = _1023 + 5;\n                    vec4 _1490 = fa_light_texel(param_46);\n                    if (_1462)\n                    {\n                        vec3 _1498 = -to_light;\n                        float _1505 = _1476.w;\n                        float _1521 = 0.5 / max(dot(_1498, _1480) * (sqrt(max(1.0 - (_1505 * _1505), 0.0)) / max(_1505, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1454.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1498, _1485.xyz) * _1521), 0.5 - (dot(_1498, _1490.xyz) * _1521));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1459.z > 0.5)\n                    {\n                        vec2 param_49 = _1459.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1480;\n                        vec3 param_52 = _1485.xyz;\n                        vec3 param_53 = _1490.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10357 = _1036.xyz * atten;\n    if (_1027)\n    {\n        _10357 *= fa_light_tint;\n    }\n    int _1590;\n    if (_1053)\n    {\n        _1590 = 0;\n    }\n    else\n    {\n        _1590 = ((_1039 > 1.5) && (_1039 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10357, atten, 1.0, dist, _1590);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2322;\n    if (i == 0)\n    {\n        _2322 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2338;\n        if (i == 1)\n        {\n            _2338 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2346;\n            if (i == 2)\n            {\n                _2346 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2346 = fa_shadows[24].w;\n            }\n            _2338 = _2346;\n        }\n        _2322 = _2338;\n    }\n    return _2322;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2379 = fa_shadow_depth(param, param_1);\n    float _2383;\n    if (conv.x < 0.5)\n    {\n        _2383 = _2379;\n    }\n    else\n    {\n        _2383 = (conv.y * conv.z) / (conv.z - (_2379 * (conv.z - conv.y)));\n    }\n    return _2383;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2429 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2435 = vec2(cos(_2429), sin(_2429));\n    vec2 dir = _2435;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2444;\n        if (k < 0.0)\n        {\n            _2444 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2444 = k;\n        }\n        float _2463 = clamp((_2444 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2482 = sqrt((float(i) + 0.5) * 0.0625) * _2463;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2482));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2496 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2496 < (zr - (_2482 * plane)))\n            {\n                sum += _2496;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2524 = sum / cnt;\n        float _2534;\n        if (k < 0.0)\n        {\n            _2534 = (-k) / max(_2524, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2534 = k;\n        }\n        radius = clamp(((max(zr - _2524, 0.0) * unit) * _2534) / texel_m, 1.5, 16.0);\n        dir = _2435;\n    }\n    float lit = 0.0;\n    int _2560 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2560; i_1++)\n    {\n        float _2579 = sqrt((float(i_1) + 0.5) / float(_2560)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2579));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2579 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2560);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2625 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2630 = clamp(dot(n, l), 0.0, 1.0);\n    float _2636 = sqrt(1.0 - (_2630 * _2630));\n    float _2644 = min(_2636 / max(_2630, 0.20000000298023223876953125), 4.0);\n    float _2649;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2649 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2649 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2674 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2649 * _2636)), 1.0);\n    float _2681 = _2674.x;\n    bool _2684 = _2681 < fa_shadows[ci * 1 + 16].x;\n    bool _2693;\n    if (!_2684)\n    {\n        _2693 = _2681 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2693 = _2684;\n    }\n    bool _2702;\n    if (!_2693)\n    {\n        _2702 = _2674.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2702 = _2693;\n    }\n    bool _2711;\n    if (!_2702)\n    {\n        _2711 = _2674.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2711 = _2702;\n    }\n    bool _2718;\n    if (!_2711)\n    {\n        _2718 = _2674.z > 1.0;\n    }\n    else\n    {\n        _2718 = _2711;\n    }\n    if (_2718)\n    {\n        return -1.0;\n    }\n    float _2726;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2726 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2726 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2674.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2674.z - ((_2726 * (1.0 + (0.5 * _2644))) / _2625);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2625;\n    float param_5 = _2625 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2644, 3.0)) * 0.5) / _2625;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3104 = int(fa_shadows[25].x + 0.5);\n    if (_3104 < 1)\n    {\n        return 1.0;\n    }\n    float _3119 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3104 - 1;\n    if (_3119 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3131 = _3104 > 1;\n    bool _3138;\n    if (_3131)\n    {\n        _3138 = _3119 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3138 = _3131;\n    }\n    if (_3138)\n    {\n        ci = 1;\n    }\n    bool _3142 = _3104 > 2;\n    bool _3149;\n    if (_3142)\n    {\n        _3149 = _3119 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3149 = _3142;\n    }\n    if (_3149)\n    {\n        ci = 2;\n    }\n    bool _3153 = _3104 > 3;\n    bool _3160;\n    if (_3153)\n    {\n        _3160 = _3119 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    if (_3160)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3171 = min(_3104, 4);\n    float _3212;\n    for (int c = ci; c < _3171; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3191 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3191;\n            break;\n        }\n        if (_3191 < 0.0)\n        {\n            continue;\n        }\n        s = _3191;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3212 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3212 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3231 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3212, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3119 - (fa_shadow_split_at(param_7) - _3231)) / _3231, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3263;\n        if ((ci + 1) < _3104)\n        {\n            _3263 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3263 = 1.0;\n        }\n        s = mix(s, _3263, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3371 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3377;\n    if (_3371)\n    {\n        _3377 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3377 = _3371;\n    }\n    if (_3377)\n    {\n        float _3391 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3399 = vec4(fa_world_pos, 1.0);\n        float _3405 = dot(fa_mesh_fs_params[28], _3399);\n        if (_3405 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3424 = vec2(dot(fa_mesh_fs_params[26], _3399), dot(fa_mesh_fs_params[27], _3399)) / vec2(_3405);\n            float _3429 = (_3424.x * 0.5) + 0.5;\n            float _3433;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3433 = (_3424.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3433 = 0.5 - (_3424.y * 0.5);\n            }\n            bool _3449 = _3429 >= 0.0;\n            bool _3455;\n            if (_3449)\n            {\n                _3455 = _3429 < 1.0;\n            }\n            else\n            {\n                _3455 = _3449;\n            }\n            bool _3461;\n            if (_3455)\n            {\n                _3461 = _3433 >= 0.0;\n            }\n            else\n            {\n                _3461 = _3455;\n            }\n            bool _3467;\n            if (_3461)\n            {\n                _3467 = _3433 < 1.0;\n            }\n            else\n            {\n                _3467 = _3461;\n            }\n            if (_3467)\n            {\n                vec4 _3492 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3429, _3433) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3495 = _3492.w > 0.5;\n                bool _3511;\n                if (_3495)\n                {\n                    _3511 = abs(_3391 - _3492.x) <= (((0.00200000009499490261077880859375 * _3391) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3511 = _3495;\n                }\n                if (_3511)\n                {\n                    rt_hit = true;\n                    rt_vis = _3492.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3518 = !rt_hit;\n    bool _3525;\n    if (!_3518)\n    {\n        _3525 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3525 = _3518;\n    }\n    if (_3525)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3541;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3541 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3541 = rt_vis;\n        }\n        return _3541;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3564 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3567 = _3564.w > 0.5;\n    bool _3577;\n    if (_3567)\n    {\n        _3577 = abs(d - _3564.x) <= tol;\n    }\n    else\n    {\n        _3577 = _3567;\n    }\n    if (_3577)\n    {\n        best = min(best, mod(floor(_3564.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2784 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2791;\n    if (!_2784)\n    {\n        _2791 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2791 = _2784;\n    }\n    if (_2791)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2804 = fa_light_texel(param);\n    float _2805 = _2804.x;\n    if (_2805 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2814 = int(_2805 + 0.5);\n    int param_1 = _2814;\n    vec4 _2818 = fa_light_texel(param_1);\n    int param_2 = _2814 + 1;\n    vec4 _2823 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2826 = _2818.y;\n    if (_2826 > 0.0)\n    {\n        float _2843 = 1.0 - smoothstep(0.75 * _2826, _2826, length(world - fa_shadows[27].xyz));\n        fade = _2843;\n        if (_2843 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2818.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2867 = (_2814 + 2) + (face * 6);\n    int param_4 = _2867;\n    int param_5 = _2867 + 1;\n    int param_6 = _2867 + 3;\n    vec4 _2881 = fa_light_texel(param_6);\n    int param_7 = _2867 + 4;\n    vec4 _2886 = fa_light_texel(param_7);\n    int param_8 = _2867 + 5;\n    vec4 _2891 = fa_light_texel(param_8);\n    float _2903 = _2891.x * max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2908 = clamp(dot(n, l), 0.0, 1.0);\n    float _2931 = clamp(dot(n, _2881.xyz), -1.0, 1.0);\n    float _2950 = min(sqrt(1.0 - (_2931 * _2931)) / max(abs(dot(n, world - lpos)) / max(dot(_2881, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2953 = _2823.y;\n    float _2955;\n    if (_2953 > 0.0)\n    {\n        _2955 = _2953;\n    }\n    else\n    {\n        _2955 = 1.5 * _2903;\n    }\n    vec4 _2975 = vec4(world + (n * (_2955 * sqrt(1.0 - (_2908 * _2908)))), 1.0);\n    float _2979 = dot(_2881, _2975);\n    float _2982 = _2891.y;\n    if (_2979 < _2982)\n    {\n        return 1.0;\n    }\n    vec2 _2997 = vec2(dot(fa_light_texel(param_4), _2975), dot(fa_light_texel(param_5), _2975)) / vec2(_2979);\n    float _2999 = _2997.x;\n    bool _3002 = _2999 < _2886.x;\n    bool _3011;\n    if (!_3002)\n    {\n        _3011 = _2999 > _2886.z;\n    }\n    else\n    {\n        _3011 = _3002;\n    }\n    bool _3020;\n    if (!_3011)\n    {\n        _3020 = _2997.y < _2886.y;\n    }\n    else\n    {\n        _3020 = _3011;\n    }\n    bool _3029;\n    if (!_3020)\n    {\n        _3029 = _2997.y > _2886.w;\n    }\n    else\n    {\n        _3029 = _3020;\n    }\n    if (_3029)\n    {\n        return 1.0;\n    }\n    float _3035 = _2823.x;\n    float _3037;\n    if (_3035 > 0.0)\n    {\n        _3037 = _3035;\n    }\n    else\n    {\n        _3037 = 1.5 * _2903;\n    }\n    vec2 param_9 = _2997;\n    vec4 param_10 = _2886;\n    float param_11 = _2979 - (_3037 * (1.0 + (0.5 * _2950)));\n    float param_12 = _2903;\n    float param_13 = 1.0;\n    float param_14 = _2891.z * 0.25;\n    float param_15 = (_2903 * min(_2950, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _2982, _2891.z);\n    int param_17 = int(_2818.z + 0.5);\n    float param_18 = _2818.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3597 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3603;\n    if (_3597)\n    {\n        _3603 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3603 = _3597;\n    }\n    bool _3609;\n    if (_3603)\n    {\n        _3609 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3609 = _3603;\n    }\n    if (_3609)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3621 = fa_light_texel(param);\n        float _3622 = _3621.z;\n        if (_3622 > 0.5)\n        {\n            traced = true;\n            float _3635 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3641 = ((0.00200000009499490261077880859375 * _3635) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3647 = vec4(world, 1.0);\n            float _3652 = dot(fa_mesh_fs_params[28], _3647);\n            if (_3652 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3669 = vec2(dot(fa_mesh_fs_params[26], _3647), dot(fa_mesh_fs_params[27], _3647)) / vec2(_3652);\n                float _3674 = (_3669.x * 0.5) + 0.5;\n                float _3678;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3678 = (_3669.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3678 = 0.5 - (_3669.y * 0.5);\n                }\n                bool _3694 = _3674 >= 0.0;\n                bool _3700;\n                if (_3694)\n                {\n                    _3700 = _3674 < 1.0;\n                }\n                else\n                {\n                    _3700 = _3694;\n                }\n                bool _3706;\n                if (_3700)\n                {\n                    _3706 = _3678 >= 0.0;\n                }\n                else\n                {\n                    _3706 = _3700;\n                }\n                bool _3712;\n                if (_3706)\n                {\n                    _3712 = _3678 < 1.0;\n                }\n                else\n                {\n                    _3712 = _3706;\n                }\n                if (_3712)\n                {\n                    ivec2 _3719 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3730 = clamp(ivec2(vec2(_3674, _3678) * fa_mesh_fs_params[24].zw), ivec2(0), _3719 - ivec2(1));\n                    float _3734;\n                    if (_3622 < 1.5)\n                    {\n                        _3734 = 1.0;\n                    }\n                    else\n                    {\n                        _3734 = (_3622 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3749 = texelFetch(fa_screen_tex_fa_shadow_smp, _3730, 0);\n                    bool _3752 = _3749.w > 0.5;\n                    bool _3762;\n                    if (_3752)\n                    {\n                        _3762 = abs(_3635 - _3749.x) <= _3641;\n                    }\n                    else\n                    {\n                        _3762 = _3752;\n                    }\n                    if (_3762)\n                    {\n                        best = mod(floor(_3749.z / _3734), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3730 + ivec2(-1);\n                        ivec2 param_2 = _3719;\n                        float param_3 = _3635;\n                        float param_4 = _3641;\n                        float param_5 = _3734;\n                        float param_6 = best;\n                        float _3788 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3788;\n                        ivec2 param_7 = _3730 + ivec2(0, -1);\n                        ivec2 param_8 = _3719;\n                        float param_9 = _3635;\n                        float param_10 = _3641;\n                        float param_11 = _3734;\n                        float param_12 = _3788;\n                        float _3803 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3803;\n                        ivec2 param_13 = _3730 + ivec2(1, -1);\n                        ivec2 param_14 = _3719;\n                        float param_15 = _3635;\n                        float param_16 = _3641;\n                        float param_17 = _3734;\n                        float param_18 = _3803;\n                        float _3818 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3818;\n                        ivec2 param_19 = _3730 + ivec2(-1, 0);\n                        ivec2 param_20 = _3719;\n                        float param_21 = _3635;\n                        float param_22 = _3641;\n                        float param_23 = _3734;\n                        float param_24 = _3818;\n                        float _3833 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3833;\n                        ivec2 param_25 = _3730 + ivec2(1, 0);\n                        ivec2 param_26 = _3719;\n                        float param_27 = _3635;\n                        float param_28 = _3641;\n                        float param_29 = _3734;\n                        float param_30 = _3833;\n                        float _3848 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3848;\n                        ivec2 param_31 = _3730 + ivec2(-1, 1);\n                        ivec2 param_32 = _3719;\n                        float param_33 = _3635;\n                        float param_34 = _3641;\n                        float param_35 = _3734;\n                        float param_36 = _3848;\n                        float _3863 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3863;\n                        ivec2 param_37 = _3730 + ivec2(0, 1);\n                        ivec2 param_38 = _3719;\n                        float param_39 = _3635;\n                        float param_40 = _3641;\n                        float param_41 = _3734;\n                        float param_42 = _3863;\n                        float _3878 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3878;\n                        ivec2 param_43 = _3730 + ivec2(1);\n                        ivec2 param_44 = _3719;\n                        float param_45 = _3635;\n                        float param_46 = _3641;\n                        float param_47 = _3734;\n                        float param_48 = _3878;\n                        float _3893 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3893;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3896 = !traced;\n    bool _3903;\n    if (!_3896)\n    {\n        _3903 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3903 = _3896;\n    }\n    if (_3903)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6043 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6050;\n    if (!_6043)\n    {\n        _6050 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6050 = _6043;\n    }\n    if (_6050)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6063 = fa_light_texel(param);\n    float _6064 = _6063.y;\n    float len = _6064;\n    if (_6064 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6076 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6085 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6076);\n    if (_6085 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6091 = len;\n    float _6094 = min(_6091, 0.89999997615814208984375 * dist);\n    len = _6094;\n    float _6099 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6076);\n    float _6104 = _6099 + (0.5 * _6094);\n    vec3 _6110 = world + (gn * _6099);\n    float _6112 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6173;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6127 = (float(k) + _6112) * 0.083333335816860198974609375;\n        vec3 _6135 = _6110 + (l * (_6127 * len));\n        vec4 _6141 = vec4(_6135, 1.0);\n        float _6146 = dot(fa_mesh_fs_params[28], _6141);\n        if (_6146 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6164 = vec2(dot(fa_mesh_fs_params[26], _6141), dot(fa_mesh_fs_params[27], _6141)) / vec2(_6146);\n        float _6168 = _6164.x * 0.5;\n        float _6169 = _6168 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6173 = (_6164.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6173 = 0.5 - (_6164.y * 0.5);\n        }\n        bool _6189 = _6169 < 0.0;\n        bool _6196;\n        if (!_6189)\n        {\n            _6196 = _6169 >= 1.0;\n        }\n        else\n        {\n            _6196 = _6189;\n        }\n        bool _6203;\n        if (!_6196)\n        {\n            _6203 = _6173 < 0.0;\n        }\n        else\n        {\n            _6203 = _6196;\n        }\n        bool _6210;\n        if (!_6203)\n        {\n            _6210 = _6173 >= 1.0;\n        }\n        else\n        {\n            _6210 = _6203;\n        }\n        if (_6210)\n        {\n            break;\n        }\n        vec4 _6234 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6169, _6173) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6234.w < 0.5)\n        {\n            continue;\n        }\n        float _6252 = (dot(fa_mesh_fs_params[29].xyz, _6135) + fa_mesh_fs_params[29].w) - _6234.x;\n        if ((_6252 > _6099) && (_6252 < _6104))\n        {\n            occ = max(occ, (1.0 - (_6127 * _6127)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6169, 0.5 - _6168), min(_6173, 1.0 - _6173))));\n        }\n    }\n    return 1.0 - (occ * _6085);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6914 = fa_baked_keep(param);\n    if (_6914 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6940 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10440 = _6940.color;\n    float _10441 = _6940.attenuation;\n    float _10442 = _6940.shadow;\n    bool _6943 = _6940.type == 0;\n    if (_6943 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6940.direction;\n        float _6954 = fa_shadow_factor(param_5, param_6);\n        _10442 = _6954;\n        _10440 *= _6954;\n    }\n    else\n    {\n        bool _6965 = _6940.type != 0;\n        bool _6971;\n        if (_6965)\n        {\n            _6971 = _10441 > 0.0;\n        }\n        else\n        {\n            _6971 = _6965;\n        }\n        if (_6971)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6940.direction;\n            float _6990 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10442 = _6990;\n            _10440 *= _6990;\n        }\n    }\n    bool _7000 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7006;\n    if (_7000)\n    {\n        _7006 = _10441 > 0.0;\n    }\n    else\n    {\n        _7006 = _7000;\n    }\n    if (_7006)\n    {\n        float _7013;\n        if (_6943)\n        {\n            _7013 = 1000000000.0;\n        }\n        else\n        {\n            _7013 = _6940._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6940.direction;\n        float param_18 = _7013;\n        float _7031 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10442 *= _7031;\n        _10440 *= _7031;\n    }\n    float _7044 = _10441;\n    float _7045 = _7044 * _6914;\n    _10441 = _7045;\n    vec3 _7049 = _10440;\n    vec3 _7050 = _7049 * _6914;\n    _10440 = _7050;\n    return LightSample(_6940.direction, _7050, _7045, _10442, _6940._distance, _6940.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7084 = v - (n * dot(v, n));\n    vec3 t = _7084;\n    float _7088 = dot(_7084, _7084);\n    float l2 = _7088;\n    if (_7088 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7098;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7098 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7098 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7098;\n        l2 = dot(_7098, _7098);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7485;\n    if ((j == 0) || (j == 7))\n    {\n        _7485 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7495;\n        if ((j == 3) || (j == 4))\n        {\n            _7495 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7495 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7485 = _7495;\n    }\n    float _7516;\n    if ((j == 1) || (j == 2))\n    {\n        _7516 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7525;\n        if ((j == 5) || (j == 6))\n        {\n            _7525 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7525 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7516 = _7525;\n    }\n    return (pc + (ex * _7485)) + (ey * _7516);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7133 = dot(a, a);\n    float _7137 = dot(b, b);\n    if ((_7133 < 1.0000000195414813782625560981111e-24) || (_7137 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7151 = a * inversesqrt(_7133);\n    vec3 _7156 = b * inversesqrt(_7137);\n    float _7160 = dot(_7151, _7156);\n    float _7163 = abs(_7160);\n    float g = (((((((((((0.0416471660137176513671875 * _7163) - 0.1924748718738555908203125) * _7163) + 0.4179156124591827392578125) * _7163) - 0.616057217121124267578125) * _7163) + 0.777722418308258056640625) * _7163) - 0.999542415142059326171875) * _7163) + 1.570791721343994140625;\n    if (_7160 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7160 * _7160), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7151, _7156) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7220 = a.z > 0.0;\n    bool _7224 = b.z > 0.0;\n    if (_7220 && _7224)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7220 != _7224)\n        {\n            vec3 _7259 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7259.z = 0.0;\n            if (_7220)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7259;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7259;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7259;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7259;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7308 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7334 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7360 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7386 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7308;\n    vec3 param_1 = _7334;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7334;\n    vec3 param_7 = _7360;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7360;\n    vec3 param_13 = _7386;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7386;\n    vec3 param_19 = _7308;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7554 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7572;\n    for (int k = 0; k < (2 * _7554); k++)\n    {\n        bool _7569 = k >= _7554;\n        if (_7569)\n        {\n            _7572 = k - _7554;\n        }\n        else\n        {\n            _7572 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7554 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7618 = 2 * _7572;\n            int param_4 = _7618 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7618 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7618 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7655 = bvec4(_7569);\n        vec4 param_16 = vec4(_7655.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7655.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7655.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7655.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7666 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7569)\n        {\n            vec2 _10710 = sum;\n            _10710.y = _10710.y + _7666;\n            sum = _10710;\n        }\n        else\n        {\n            vec2 _10713 = sum;\n            _10713.x = _10713.x + _7666;\n            sum = _10713;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7690 = fa_light_base(param);\n    int param_1 = _7690;\n    int param_2 = _7690 + 1;\n    int param_3 = _7690 + 2;\n    int param_4 = _7690 + 4;\n    vec4 _7712 = fa_light_texel(param_4);\n    int param_5 = _7690 + 5;\n    vec4 _7717 = fa_light_texel(param_5);\n    int param_6 = _7690 + 6;\n    vec4 _7722 = fa_light_texel(param_6);\n    float _7723 = _7722.w;\n    vec3 _7728 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7730 = _7723 < 1.5;\n    bool _7737;\n    if (_7730)\n    {\n        _7737 = dot(normalize(fa_light_texel(param_3).xyz), _7728) >= 0.0;\n    }\n    else\n    {\n        _7737 = _7730;\n    }\n    if (_7737)\n    {\n        return vec3(0.0);\n    }\n    bool _7746 = (_7723 > 0.5) && _7730;\n    float _7750 = _7746 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7753 = _7712.xyz;\n    float _7755 = _7712.w;\n    vec3 _7761 = _7717.xyz;\n    float _7763 = _7717.w;\n    vec3 up = _7761 * (_7763 * _7750);\n    float _7769;\n    if (_7746)\n    {\n        _7769 = (3.1415927410125732421875 * _7755) * _7755;\n    }\n    else\n    {\n        _7769 = (4.0 * _7755) * _7763;\n    }\n    if (_7723 > 1.5)\n    {\n        vec3 _7795 = cross(_7753, -_7728);\n        vec3 perp = _7795;\n        float _7799 = dot(_7795, _7795);\n        vec3 _7802;\n        if (_7799 > 1.0000000133514319600180897396058e-10)\n        {\n            _7802 = perp * inversesqrt(_7799);\n        }\n        else\n        {\n            _7802 = _7761;\n        }\n        perp = _7802;\n        up = _7802 * _7763;\n    }\n    float _7823 = max(_7769, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7833 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7833;\n    vec3 param_10 = n;\n    vec3 param_11 = _7728;\n    vec3 param_12 = _7833;\n    vec3 param_13 = n;\n    vec3 param_14 = _7753 * (_7755 * _7750);\n    vec3 param_15 = _7833;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7864 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7864;\n    vec2 param_21 = _7864 + vec2(64.0, 0.0);\n    vec4 _7874 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7723;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7886 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7886.x) + (((f0 * _7874.x) + ((vec3(f90) - f0) * _7874.y)) * _7886.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7728, _7728)) + _7823) / _7823) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5654 = 1.0 / alpha;\n    return ((2.0 + _5654) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5654)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5689 = max(dot(L.nc, l), 0.0);\n    float _5695 = max(dot(L.nc, h), 0.0);\n    float _5704 = ((_5695 * _5695) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5704) * _5704)) * (0.5 / max(mix((2.0 * _5689) * L.coat_ndv, _5689 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5689)) * _5689;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7923;\n    if (L.sheen_on)\n    {\n        _7923 = L.sheen_scale;\n    }\n    else\n    {\n        _7923 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7923);\n    vec3 _7936 = normalize(l + v);\n    int param = li;\n    vec3 _7947 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7956 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7936), 0.0);\n        float param_3 = _7956;\n        float param_4 = ndv;\n        result += ((L.sheen * _7947) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7956)) * _7956) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7936;\n        float param_8 = max(dot(v, _7936), 0.0);\n        result += (_7947 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5557 = tdh / at;\n    float _5561 = bdh / ab;\n    float _5573 = ((_5557 * _5557) + (_5561 * _5561)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5573) * _5573);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5757 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5761 = max(_5757 * 0.25, 1.0);\n    float _5783 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5787 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5783) * pow(sqrt(max(1.0 - (_5783 * _5783), 0.0)), _5757)) * (_5757 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5787) * pow(sqrt(max(1.0 - (_5787 * _5787), 0.0)), _5761)) * (_5761 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5834 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5847 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5913 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5913) * _5913);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5847;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5847 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5834, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5834));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4819 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4822 = _4819.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4822 * _4822, exp2((-9.27999973297119140625) * ndv)) * _4822) + _4819.y)) + _4819.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4262 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4269 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4276 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4282 = dot(bx.xyz, d);\n    float _4286 = dot(by.xyz, d);\n    float _4290 = dot(bz.xyz, d);\n    float _4296;\n    if (_4282 > 9.9999999747524270787835121154785e-07)\n    {\n        _4296 = (1.0 - _4262) / _4282;\n    }\n    else\n    {\n        float _4310;\n        if (_4282 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4310 = ((-1.0) - _4262) / _4282;\n        }\n        else\n        {\n            _4310 = 1000000015047466219876688855040.0;\n        }\n        _4296 = _4310;\n    }\n    float tx = _4296;\n    float _4327;\n    if (_4286 > 9.9999999747524270787835121154785e-07)\n    {\n        _4327 = (1.0 - _4269) / _4286;\n    }\n    else\n    {\n        float _4340;\n        if (_4286 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4340 = ((-1.0) - _4269) / _4286;\n        }\n        else\n        {\n            _4340 = 1000000015047466219876688855040.0;\n        }\n        _4327 = _4340;\n    }\n    float ty = _4327;\n    float _4356;\n    if (_4290 > 9.9999999747524270787835121154785e-07)\n    {\n        _4356 = (1.0 - _4276) / _4290;\n    }\n    else\n    {\n        float _4369;\n        if (_4290 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4369 = ((-1.0) - _4276) / _4290;\n        }\n        else\n        {\n            _4369 = 1000000015047466219876688855040.0;\n        }\n        _4356 = _4369;\n    }\n    float _4381 = tx;\n    float _4384 = (_4381 > 0.0) ? _4381 : 1000000015047466219876688855040.0;\n    tx = _4384;\n    float _4385 = ty;\n    float _4388 = (_4385 > 0.0) ? _4385 : 1000000015047466219876688855040.0;\n    ty = _4388;\n    float _4398 = min(_4384, min(_4388, (_4356 > 0.0) ? _4356 : 1000000015047466219876688855040.0));\n    if (_4398 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4414 = (fa_world_pos + (d * _4398)) - posw.xyz;\n    vec3 _4419;\n    if (dot(_4414, _4414) > 1.0000000133514319600180897396058e-10)\n    {\n        _4419 = normalize(_4414);\n    }\n    else\n    {\n        _4419 = d;\n    }\n    return _4419;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4094;\n    if (lv == 0)\n    {\n        _4094 = 0.0;\n    }\n    else\n    {\n        _4094 = res + 2.0;\n    }\n    float _4104;\n    if (lv == 0)\n    {\n        _4104 = 0.0;\n    }\n    else\n    {\n        _4104 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4094, _4104)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4150;\n    if (res > 64.5)\n    {\n        _4150 = 5.0;\n    }\n    else\n    {\n        _4150 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4165 = clamp(rough, 0.0, 1.0) * (_4150 - 1.0);\n    int _4172 = int(min(floor(_4165), _4150 - 2.0));\n    float _4177 = _4165 - float(_4172);\n    vec3 param = d;\n    vec2 _4181 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4172;\n    vec2 param_4 = _4181;\n    vec3 _4191 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4177 < 0.00200000009499490261077880859375)\n    {\n        return _4191;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4172 + 1;\n    vec2 param_8 = _4181;\n    return mix(_4191, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4177));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4437 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4441 = _4437 > 0.0005000000237487256526947021484375;\n    bool _4448;\n    if (_4441)\n    {\n        _4448 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4448 = _4441;\n    }\n    if (_4448)\n    {\n        float _4454 = rough * rough;\n        float _4485 = 0.60000002384185791015625 * _4454;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4454)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4485, 0.0500000007450580596923828125 + _4485, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4454 * 0.60000002384185791015625)) * _4437;\n    }\n    vec4 _4549;\n    vec4 _4570;\n    vec4 _4584;\n    vec4 _4598;\n    vec4 _4612;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4437;\n        bool _4539;\n        if (_4441)\n        {\n            _4539 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4539 = _4441;\n        }\n        bool run = _4539;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4549 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4549 = fa_mesh_fs_params[47];\n            }\n            origin = _4549.xy;\n            res = _4549.z;\n            wgt = _4549.w;\n            run = _4549.w > 0.0;\n            if (t == 1)\n            {\n                _4570 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4570 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4584 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4584 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4598 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4598 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4612 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4612 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4570;\n                vec4 param_2 = _4584;\n                vec4 param_3 = _4598;\n                vec4 param_4 = _4612;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc;\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5377 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5377, _5377) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5377), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5405;\n            if (L.aniso >= 0.0)\n            {\n                _5405 = L.b;\n            }\n            else\n            {\n                _5405 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5405, v), _5405), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5436 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5436.x) + (vec3(L.f90) * _5436.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5506 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5506.x) + _5506.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6356 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6360 = fa_xm_origin(param_1);\n    vec2 _6366 = (uv * _6356) - vec2(0.5);\n    vec2 _6369 = fract(_6366);\n    vec2 _6372 = floor(_6366);\n    vec2 param_2 = _6356;\n    vec2 param_3 = _6360;\n    vec2 param_4 = _6372;\n    vec2 param_5 = _6356;\n    vec2 param_6 = _6360;\n    vec2 param_7 = _6372 + vec2(1.0, 0.0);\n    vec2 param_8 = _6356;\n    vec2 param_9 = _6360;\n    vec2 param_10 = _6372 + vec2(0.0, 1.0);\n    vec2 param_11 = _6356;\n    vec2 param_12 = _6360;\n    vec2 param_13 = _6372 + vec2(1.0);\n    vec3 _6414 = vec3(_6369.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6414), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6414), vec3(_6369.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6433 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6437 = clamp(lod, 0.0, _6433);\n    int _6441 = int(floor(_6437));\n    int param = _6441;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6451 = float(_6441);\n    float _6452 = _6437 - _6451;\n    bool _6454 = _6452 > 0.001000000047497451305389404296875;\n    bool _6461;\n    if (_6454)\n    {\n        _6461 = _6451 < _6433;\n    }\n    else\n    {\n        _6461 = _6454;\n    }\n    if (_6461)\n    {\n        int param_2 = _6441 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6452));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6487 = fa_env_brdf(param, param_1);\n    vec3 _6511 = ((vec3(1.0) - clamp((f0 * _6487.x) + (vec3(f90) * _6487.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6511;\n    float _6517 = max(s.thickness, 0.0);\n    bool _6522 = _6517 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6522)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6517);\n    }\n    bool _6547 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6553;\n    if (_6547)\n    {\n        _6553 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6553 = _6547;\n    }\n    bool _6560;\n    if (!_6553)\n    {\n        _6560 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6560 = _6553;\n    }\n    if (_6560)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6575 = vec4(fa_world_pos, 1.0);\n    float _6580 = dot(fa_mesh_fs_params[28], _6575);\n    vec2 uv0 = vec2(0.5);\n    if (_6580 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6598 = vec2(dot(fa_mesh_fs_params[26], _6575), dot(fa_mesh_fs_params[27], _6575)) / vec2(_6580);\n        float _6606;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6606 = (_6598.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6606 = 0.5 - (_6598.y * 0.5);\n        }\n        uv0 = vec2((_6598.x * 0.5) + 0.5, _6606);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6627 = fa_xm_size(param_2);\n        vec2 _6635 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6627);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6635), 0).w > 0.5)\n        {\n            int _6655 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6678 = abs(dx) > _6655;\n                    bool _6686;\n                    if (!_6678)\n                    {\n                        _6686 = abs(dy) > _6655;\n                    }\n                    else\n                    {\n                        _6686 = _6678;\n                    }\n                    if (_6686)\n                    {\n                        continue;\n                    }\n                    vec4 _6707 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6635 + vec2(float(dx), float(dy)), vec2(0.0), _6627 - vec2(1.0))), 0);\n                    if (_6707.w > 0.5)\n                    {\n                        acc += _6707.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6511 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6522)\n    {\n        vec4 _6755 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6517), 1.0);\n        float _6760 = dot(fa_mesh_fs_params[28], _6755);\n        uv = vec2(0.5);\n        if (_6760 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6777 = vec2(dot(fa_mesh_fs_params[26], _6755), dot(fa_mesh_fs_params[27], _6755)) / vec2(_6760);\n            float _6785;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6785 = (_6777.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6785 = 0.5 - (_6777.y * 0.5);\n            }\n            uv = vec2((_6777.x * 0.5) + 0.5, _6785);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3291 = int(fa_shadows[25].x + 0.5);\n    float _3301 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3306 = _3291 > 0;\n    bool _3315;\n    if (_3306)\n    {\n        int param = _3291 - 1;\n        _3315 = _3301 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3315 = _3306;\n    }\n    if (_3315)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3321 = _3291 > 1;\n        bool _3328;\n        if (_3321)\n        {\n            _3328 = _3301 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3328 = _3321;\n        }\n        if (_3328)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3334 = _3291 > 2;\n        bool _3341;\n        if (_3334)\n        {\n            _3341 = _3301 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3341 = _3334;\n        }\n        if (_3341)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3347 = _3291 > 3;\n        bool _3354;\n        if (_3347)\n        {\n            _3354 = _3301 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3354 = _3347;\n        }\n        if (_3354)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8094 = ivec2(frag) & ivec2(3);\n    int _8097 = _8094.x;\n    int _8100 = _8094.y;\n    int _8101 = _8100 & 1;\n    int _8114 = _8100 >> 1;\n    return (float((4 * ((2 * ((_8097 & 1) ^ _8101)) + _8101)) + ((2 * ((_8097 >> 1) ^ _8114)) + _8114)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8137 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8137)\n    {\n        vec3 param = c;\n        vec3 _8142 = fa_linear_to_srgb(param);\n        c = _8142;\n    }\n    float _8147 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8152;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8152 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8152 = 0.5;\n    }\n    c = floor((c * _8147) + vec3(_8152)) / vec3(_8147);\n    if (_8137)\n    {\n        vec3 param_2 = c;\n        vec3 _8178 = fa_srgb_to_linear(param_2);\n        c = _8178;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10014 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10014 = -_10014;\n    }\n    vec2 param = fa_uv;\n    vec2 _9291 = fa_retro_uv(param);\n    vec3 _9301 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface _9309 = fa_standard_surface(param_2);\n    vec3 _10045 = _9309.albedo;\n    float _10046 = _9309.alpha;\n    vec3 _10047 = _9309.normal;\n    float _10048 = _9309.metallic;\n    float _10049 = _9309.roughness;\n    float _10050 = _9309.occlusion;\n    vec3 _10051 = _9309.emission;\n    float _10052 = _9309.clearcoat;\n    float _10053 = _9309.clearcoat_roughness;\n    vec3 _10054 = _9309.sheen_color;\n    float _10055 = _9309.sheen_roughness;\n    float _10056 = _9309.anisotropy;\n    float _10057 = _9309.anisotropy_rotation;\n    float _10058 = _9309.specular;\n    float _10059 = _9309.ior;\n    vec3 _10060 = _9309.specular_color;\n    float _10061 = _9309.transmission;\n    float _10062 = _9309.thickness;\n    vec3 _10063 = _9309.attenuation_color;\n    float _10064 = _9309.attenuation_distance;\n    float _10065 = _9309.hair;\n    float _10066 = _9309.hair_shift;\n    float _10067 = _9309.hair_secondary_shift;\n    vec3 _10068 = _9309.hair_secondary_color;\n    float _10069 = _9309.hair_wrap;\n    vec2 _10070 = _9309.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n    Surface param_4 = _9309;\n    surface(param_3, param_4);\n    _10045 = param_4.albedo;\n    _10046 = param_4.alpha;\n    _10047 = param_4.normal;\n    _10048 = param_4.metallic;\n    _10049 = param_4.roughness;\n    _10050 = param_4.occlusion;\n    _10051 = param_4.emission;\n    _10052 = param_4.clearcoat;\n    _10053 = param_4.clearcoat_roughness;\n    _10054 = param_4.sheen_color;\n    _10055 = param_4.sheen_roughness;\n    _10056 = param_4.anisotropy;\n    _10057 = param_4.anisotropy_rotation;\n    _10058 = param_4.specular;\n    _10059 = param_4.ior;\n    _10060 = param_4.specular_color;\n    _10061 = param_4.transmission;\n    _10062 = param_4.thickness;\n    _10063 = param_4.attenuation_color;\n    _10064 = param_4.attenuation_distance;\n    _10065 = param_4.hair;\n    _10066 = param_4.hair_shift;\n    _10067 = param_4.hair_secondary_shift;\n    _10068 = param_4.hair_secondary_color;\n    _10069 = param_4.hair_wrap;\n    _10070 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10014;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10045 = param_7;\n    _10047 = param_8;\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10045;\n    }\n    else\n    {\n        vec3 _9349 = normalize(_10047);\n        float _9356 = clamp(_10048, 0.0, 1.0);\n        float _9360 = clamp(_10049, 0.0500000007450580596923828125, 1.0);\n        float _9364 = _9360 * _9360;\n        float _9368 = _9364 * _9364;\n        float _9373 = max(dot(_9349, _9301), 9.9999997473787516355514526367188e-05);\n        float _9379 = 1.0 - _9356;\n        float _9380 = clamp(_10061, 0.0, 1.0) * _9379;\n        vec3 _9389 = (_10045 * _9379) * (1.0 - _9380);\n        vec3 _9396 = mix(vec3(0.039999999105930328369140625), _10045, vec3(_9356));\n        vec3 f0 = _9396;\n        SurfaceInput param_9 = SurfaceInput(fa_world_pos, _10014, fa_world_tangent, _9291, fa_vertex_color, _9301, gl_FrontFacing);\n        Surface param_10 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n        vec3 param_11 = _9349;\n        vec3 param_12 = _9301;\n        float param_13 = _9356;\n        float param_14 = _9360;\n        vec3 param_15 = _9396;\n        FaLayers _9412 = fa_layers_setup(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n        f0 = param_15;\n        vec3 param_16 = _9349;\n        vec3 lit = (fa_indirect_diffuse(param_16) * _9389) * _10050;\n        if (_9412.on)\n        {\n            lit *= _9412.base_scale;\n        }\n        int _9434 = fa_cl_ndir + fa_cl_local;\n        float _9499;\n        for (int ln = 0; ln < _9434; ln++)\n        {\n            int param_17 = ln;\n            int _9447 = fa_cl_light(param_17);\n            int param_18 = _9447;\n            if (fa_baked_keep(param_18) <= 0.0)\n            {\n                continue;\n            }\n            int param_19 = _9447;\n            vec3 param_20 = fa_world_pos;\n            vec3 param_21 = _10014;\n            LightSample _9463 = fa_light_shadowed(param_19, param_20, param_21);\n            float _9471 = max(dot(_9349, _9463.direction), 0.0);\n            float _9477 = _9463.attenuation * _9463.shadow;\n            vec3 _9482 = normalize(_9463.direction + _9301);\n            float _9487 = max(dot(_9349, _9482), 0.0);\n            float _9492 = max(dot(_9301, _9482), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9412.on)\n                {\n                    _9499 = _9412.f90;\n                }\n                else\n                {\n                    _9499 = 1.0;\n                }\n                int param_22 = _9447;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _9349;\n                vec3 param_25 = _9301;\n                vec3 param_26 = _9389;\n                vec3 param_27 = f0;\n                float param_28 = _9499;\n                float param_29 = _9360;\n                float param_30 = _9373;\n                float param_31 = _9477;\n                vec3 area = fa_area_shade(param_22, param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31);\n                if (_9412.on)\n                {\n                    FaLayers param_32 = _9412;\n                    vec3 param_33 = area;\n                    int param_34 = _9447;\n                    vec3 param_35 = _9349;\n                    vec3 param_36 = _9301;\n                    vec3 param_37 = _9463.direction;\n                    float param_38 = _9373;\n                    float param_39 = _9477;\n                    area = fa_area_layers(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9412.on)\n                {\n                    FaLayers param_40 = _9412;\n                    vec3 param_41 = _9389;\n                    vec3 param_42 = f0;\n                    vec3 param_43 = _9349;\n                    vec3 param_44 = _9301;\n                    vec3 param_45 = _9463.direction;\n                    vec3 param_46 = _9482;\n                    float param_47 = _9471;\n                    float param_48 = _9373;\n                    float param_49 = _9487;\n                    float param_50 = _9492;\n                    float param_51 = _9364;\n                    float param_52 = _9368;\n                    int param_53 = _9447;\n                    lit += (fa_layers_light(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52) * ((fa_light_rgb(param_53) * fa_light_tint) * _9477));\n                }\n                else\n                {\n                    float _9601 = ((_9487 * _9487) * (_9368 - 1.0)) + 1.0;\n                    int param_54 = _9447;\n                    lit += (((_9389 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9492, 5.0))) * (((_9368 / ((3.1415927410125732421875 * _9601) * _9601)) * (0.5 / max(mix((2.0 * _9471) * _9373, _9471 + _9373, _9364), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9471))) * (fa_light_rgb(param_54) * fa_light_tint)) * (_9471 * _9477));\n                }\n            }\n        }\n        FaLayers param_55 = _9412;\n        vec3 param_56 = _9349;\n        vec3 param_57 = _9301;\n        vec3 param_58 = f0;\n        float param_59 = _9360;\n        float param_60 = _10050;\n        lit += fa_layers_ibl(param_55, param_56, param_57, param_58, param_59, param_60);\n        if (_9380 > 0.0)\n        {\n            float _9680;\n            if (_9412.on)\n            {\n                _9680 = _9412.f90;\n            }\n            else\n            {\n                _9680 = 1.0;\n            }\n            float _9688;\n            if (_9412.on)\n            {\n                _9688 = _9412.base_scale;\n            }\n            else\n            {\n                _9688 = 1.0;\n            }\n            Surface param_61 = Surface(_10045, _10046, _10047, _10048, _10049, _10050, _10051, _10052, _10053, _10054, _10055, _10056, _10057, _10058, _10059, _10060, _10061, _10062, _10063, _10064, _10065, _10066, _10067, _10068, _10069, _10070);\n            vec3 param_62 = _9349;\n            vec3 param_63 = _9301;\n            float param_64 = _9360;\n            vec3 param_65 = f0;\n            float param_66 = _9680;\n            float param_67 = _9688;\n            float param_68 = _9380;\n            float param_69 = fa_tr_blend;\n            vec3 _9712 = fa_transmitted(param_61, param_62, param_63, param_64, param_65, param_66, param_67, param_68, param_69);\n            fa_tr_blend = param_69;\n            lit += _9712;\n        }\n        result = lit;\n    }\n    vec3 _9719 = result;\n    vec3 _9720 = _9719 + _10051;\n    result = _9720;\n    vec3 param_70 = _9720;\n    vec3 param_71 = fa_world_pos;\n    result = fa_shadow_debug(param_70, param_71);\n    bool _9729 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9736;\n    if (!_9729)\n    {\n        _9736 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9736 = _9729;\n    }\n    if (_9736)\n    {\n        vec3 _9745 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _9751 = dot(_9745, fa_mesh_fs_params[9].xyz);\n        bool _9755 = fa_mesh_fs_params[9].w > 0.5;\n        float _9756;\n        if (_9755)\n        {\n            _9756 = _9751;\n        }\n        else\n        {\n            _9756 = length(_9745);\n        }\n        float _9768 = _9756 - fa_mesh_fs_params[8].x;\n        if (_9768 > 0.0)\n        {\n            float _9777 = fa_mesh_fs_params[7].w * _9768;\n            float tau = _9777 * _9777;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9793;\n                if (_9755)\n                {\n                    _9793 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9751);\n                }\n                else\n                {\n                    _9793 = fa_mesh_fs_params[0].y;\n                }\n                float _9814 = mix(_9793, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9756, 0.0, 1.0));\n                float _9818 = fa_world_pos.y - _9814;\n                float _9823 = _9814 - fa_mesh_fs_params[8].z;\n                float _9828 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9831 = _9823 <= 0.0;\n                bool _9832 = !_9831;\n                bool _9838;\n                if (_9832)\n                {\n                    _9838 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9838 = _9831;\n                }\n                float _9839;\n                if (_9838)\n                {\n                    _9839 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9839 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0));\n                }\n                bool _9866;\n                if (_9832)\n                {\n                    _9866 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9866 = _9831;\n                }\n                float _9867;\n                if (_9866)\n                {\n                    _9867 = fa_mesh_fs_params[8].y * _9823;\n                }\n                else\n                {\n                    _9867 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9823, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9892 = _9828 <= 0.0;\n                bool _9899;\n                if (!_9892)\n                {\n                    _9899 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9899 = _9892;\n                }\n                float _9900;\n                if (_9899)\n                {\n                    _9900 = fa_mesh_fs_params[8].y * _9828;\n                }\n                else\n                {\n                    _9900 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9828, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9927;\n                if (abs(_9818) < 0.001000000047497451305389404296875)\n                {\n                    _9927 = _9839;\n                }\n                else\n                {\n                    _9927 = (_9900 - _9867) / _9818;\n                }\n                tau += (_9768 * max(_9927, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9756 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _9980 = 1.0 - fa_tr_blend;\n        result /= vec3(_9980);\n        _10046 *= _9980;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_72 = result;\n        vec3 _9997 = fa_retro_depth(param_72);\n        result = _9997;\n    }\n    fa_frag_color = vec4(result, _10046);\n}\n\n",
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
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_318",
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
            "inst_name": "_713",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_670",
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
            "inst_name": "_2332",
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
      }
    },
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _216 = cross(model[1].xyz, model[2].xyz);\n    float _219 = (dot(model[0].xyz, _216) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_216 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _219, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _219), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _155 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _169;\n    if (!_155)\n    {\n        _169 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _169 = _155;\n    }\n    if (_169)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _73 = fa_mesh_vs_params[11].x > 0.0;\n    bool _81;\n    if (_73)\n    {\n        _81 = p.w > 0.0;\n    }\n    else\n    {\n        _81 = _73;\n    }\n    if (_81)\n    {\n        vec2 _95 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _96 = p;\n        float _99 = p.w;\n        float _110 = p.w;\n        vec2 _111 = (floor(((_96.xy / vec2(_99)) * _95) + vec2(0.5)) / _95) * _110;\n        p.x = _111.x;\n        p.y = _111.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _123;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _123 = uv * p.w;\n    }\n    else\n    {\n        _123 = uv;\n    }\n    return _123;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _289;\n    if (has_prev)\n    {\n        _289 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _289 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _304 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _503 = _304.uv;\n    VertexData param_6 = _304;\n    vertex(param_6);\n    _503 = param_6.uv;\n    mat4 _312 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _319 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _319;\n    vec4 _340 = fa_retro_snap(param_7);\n    vec2 param_8 = _503;\n    vec4 param_9 = _340;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_312 * _319).z;\n    fa_pre_r0 = vec3(_312[0].x, _312[1].x, _312[2].x);\n    fa_pre_r1 = vec3(_312[0].y, _312[1].y, _312[2].y);\n    fa_pre_r2 = vec3(_312[0].z, _312[1].z, _312[2].z);\n    gl_Position = _340;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_289)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _319).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    vec4 _285 = (_955 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _898 = i.world_normal;\n    vec2 _921 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _323 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_323 * 2.0) - vec3(1.0);\n        bool _331 = fa_mesh_fs_params[57].w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            vec3 _347 = m;\n            vec2 _349 = _347.xy * fa_mesh_fs_params[6].x;\n            vec3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _380 = fa_tex_fix(param_12, param_13);\n    vec4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    vec4 _412 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = fa_mesh_fs_params[20].x;\n    float _904 = fa_mesh_fs_params[20].y;\n    float _907 = fa_mesh_fs_params[20].z;\n    float _906 = fa_mesh_fs_params[21].w;\n    float _909 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _898, clamp(fa_mesh_fs_params[5].x * _380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_424.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _456), _903, _904, fa_mesh_fs_params[21].xyz, _906, _907, fa_mesh_fs_params[20].w, _909, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _921);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    vec3 _626 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _641 = normalize(param_3.normal);\n    vec3 _656 = normalize(vec3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    vec2 e = _656.xy / vec2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _345 = int(fa_skin[0].y);\n    if (_345 < 0)\n    {\n        return;\n    }\n    int param = _345;\n    vec4 _354 = fa_pal_texel(param);\n    int _360 = min(int(_354.x), 64);\n    int _364 = int(_354.y);\n    int _369 = max(int(_354.z), 1);\n    int _373 = int(_354.w);\n    int _376 = _373 & 1;\n    int _377 = 1 + _376;\n    int _381 = _377 + ((_373 >> 1) & 1);\n    if (gl_VertexID >= _364)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _420;\n    for (int i = 0; i < _360; i++)\n    {\n        int param_1 = (_345 + 1) + (i >> 1);\n        vec4 _415 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _420 = _415.xy;\n        }\n        else\n        {\n            _420 = _415.zw;\n        }\n        int _438 = ((int(_420.x) * _364) + gl_VertexID) * _381;\n        int param_2 = _438;\n        int param_3 = _369;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _420.y);\n        if (shading)\n        {\n            if (_376 != 0)\n            {\n                int param_4 = _438 + 1;\n                int param_5 = _369;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _420.y);\n            }\n            if ((_373 & 2) != 0)\n            {\n                int param_6 = _438 + _377;\n                int param_7 = _369;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _420.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _497 = tangent;\n    vec3 _499 = _497.xyz + dt;\n    tangent.x = _499.x;\n    tangent.y = _499.y;\n    tangent.z = _499.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _178 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _192;\n    if (!_178)\n    {\n        _192 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _192 = _178;\n    }\n    if (_192)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _96 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_96)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _96;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _528;\n    if (has_prev)\n    {\n        _528 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _528 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _543 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _757 = _543.uv;\n    VertexData param_6 = _543;\n    vertex(param_6);\n    _757 = param_6.uv;\n    mat4 _551 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _558 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _558;\n    vec4 _579 = fa_retro_snap(param_7);\n    vec2 param_8 = _757;\n    vec4 param_9 = _579;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_551 * _558).z;\n    fa_pre_r0 = vec3(_551[0].x, _551[1].x, _551[2].x);\n    fa_pre_r1 = vec3(_551[0].y, _551[1].y, _551[2].y);\n    fa_pre_r2 = vec3(_551[0].z, _551[1].z, _551[2].z);\n    gl_Position = _579;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_528)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _558).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    vec4 _285 = (_955 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _898 = i.world_normal;\n    vec2 _921 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _323 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_323 * 2.0) - vec3(1.0);\n        bool _331 = fa_mesh_fs_params[57].w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            vec3 _347 = m;\n            vec2 _349 = _347.xy * fa_mesh_fs_params[6].x;\n            vec3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _380 = fa_tex_fix(param_12, param_13);\n    vec4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    vec4 _412 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = fa_mesh_fs_params[20].x;\n    float _904 = fa_mesh_fs_params[20].y;\n    float _907 = fa_mesh_fs_params[20].z;\n    float _906 = fa_mesh_fs_params[21].w;\n    float _909 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _898, clamp(fa_mesh_fs_params[5].x * _380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_424.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _456), _903, _904, fa_mesh_fs_params[21].xyz, _906, _907, fa_mesh_fs_params[20].w, _909, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _921);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    vec3 _626 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _641 = normalize(param_3.normal);\n    vec3 _656 = normalize(vec3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    vec2 e = _656.xy / vec2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_89",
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
            "inst_name": "_342",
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
            "inst_name": "_524",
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
            "inst_name": "_717",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      }
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _317 = int(fa_skin[0].x);\n    if (_317 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _351 = _317 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _351;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _351 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _351 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _165 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _179;\n    if (!_165)\n    {\n        _179 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _179 = _165;\n    }\n    if (_179)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _91;\n    if (_83)\n    {\n        _91 = p.w > 0.0;\n    }\n    else\n    {\n        _91 = _83;\n    }\n    if (_91)\n    {\n        vec2 _105 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _106 = p;\n        float _109 = p.w;\n        float _120 = p.w;\n        vec2 _121 = (floor(((_106.xy / vec2(_109)) * _105) + vec2(0.5)) / _105) * _120;\n        p.x = _121.x;\n        p.y = _121.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _133;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _133 = uv * p.w;\n    }\n    else\n    {\n        _133 = uv;\n    }\n    return _133;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _442;\n    if (has_prev)\n    {\n        _442 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _442 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _457 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _660 = _457.uv;\n    VertexData param_6 = _457;\n    vertex(param_6);\n    _660 = param_6.uv;\n    mat4 _465 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _472 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _472;\n    vec4 _493 = fa_retro_snap(param_7);\n    vec2 param_8 = _660;\n    vec4 param_9 = _493;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_465 * _472).z;\n    fa_pre_r0 = vec3(_465[0].x, _465[1].x, _465[2].x);\n    fa_pre_r1 = vec3(_465[0].y, _465[1].y, _465[2].y);\n    fa_pre_r2 = vec3(_465[0].z, _465[1].z, _465[2].z);\n    gl_Position = _493;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_442)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _472).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    bool param_8 = false;\n    fa_prepass_vertex(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    vec4 _285 = (_955 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _898 = i.world_normal;\n    vec2 _921 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _323 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_323 * 2.0) - vec3(1.0);\n        bool _331 = fa_mesh_fs_params[57].w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            vec3 _347 = m;\n            vec2 _349 = _347.xy * fa_mesh_fs_params[6].x;\n            vec3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _380 = fa_tex_fix(param_12, param_13);\n    vec4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    vec4 _412 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = fa_mesh_fs_params[20].x;\n    float _904 = fa_mesh_fs_params[20].y;\n    float _907 = fa_mesh_fs_params[20].z;\n    float _906 = fa_mesh_fs_params[21].w;\n    float _909 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _898, clamp(fa_mesh_fs_params[5].x * _380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_424.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _456), _903, _904, fa_mesh_fs_params[21].xyz, _906, _907, fa_mesh_fs_params[20].w, _909, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _921);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    vec3 _626 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _641 = normalize(param_3.normal);\n    vec3 _656 = normalize(vec3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    vec2 e = _656.xy / vec2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_76",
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
            "inst_name": "_314",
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
            "inst_name": "_438",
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
            "inst_name": "_606",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
      }
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[12];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _468 = int(fa_skin[0].y);\n    if (_468 < 0)\n    {\n        return;\n    }\n    int param = _468;\n    vec4 _477 = fa_pal_texel(param);\n    int _483 = min(int(_477.x), 64);\n    int _487 = int(_477.y);\n    int _492 = max(int(_477.z), 1);\n    int _496 = int(_477.w);\n    int _499 = _496 & 1;\n    int _500 = 1 + _499;\n    int _504 = _500 + ((_496 >> 1) & 1);\n    if (gl_VertexID >= _487)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _543;\n    for (int i = 0; i < _483; i++)\n    {\n        int param_1 = (_468 + 1) + (i >> 1);\n        vec4 _538 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _543 = _538.xy;\n        }\n        else\n        {\n            _543 = _538.zw;\n        }\n        int _561 = ((int(_543.x) * _487) + gl_VertexID) * _504;\n        int param_2 = _561;\n        int param_3 = _492;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _543.y);\n        if (shading)\n        {\n            if (_499 != 0)\n            {\n                int param_4 = _561 + 1;\n                int param_5 = _492;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _543.y);\n            }\n            if ((_496 & 2) != 0)\n            {\n                int param_6 = _561 + _500;\n                int param_7 = _492;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _543.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _620 = tangent;\n    vec3 _622 = _620.xyz + dt;\n    tangent.x = _622.x;\n    tangent.y = _622.y;\n    tangent.z = _622.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _335 = int(fa_skin[0].x);\n    if (_335 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _369 = _335 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _369;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _369 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _369 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _244 = cross(model[1].xyz, model[2].xyz);\n    float _247 = (dot(model[0].xyz, _244) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_244 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _247, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _247), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _183 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _197;\n    if (!_183)\n    {\n        _197 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _197 = _183;\n    }\n    if (_197)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_101)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _101;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _651;\n    if (has_prev)\n    {\n        _651 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _651 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _666 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _884 = _666.uv;\n    VertexData param_6 = _666;\n    vertex(param_6);\n    _884 = param_6.uv;\n    mat4 _674 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _681 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _681;\n    vec4 _702 = fa_retro_snap(param_7);\n    vec2 param_8 = _884;\n    vec4 param_9 = _702;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_674 * _681).z;\n    fa_pre_r0 = vec3(_674[0].x, _674[1].x, _674[2].x);\n    fa_pre_r1 = vec3(_674[0].y, _674[1].y, _674[2].y);\n    fa_pre_r2 = vec3(_674[0].z, _674[1].z, _674[2].z);\n    gl_Position = _702;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_651)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _681).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    mat4 param_5 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param_3, param_4);\n    vec3 param_6 = p;\n    vec3 param_7 = n;\n    vec4 param_8 = t;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    bool param_11 = false;\n    fa_prepass_vertex(param_5, param_6, param_7, param_8, param_9, param_10, param_11);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[58];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\n\nvoid fa_inst_load()\n{\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _217;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _217 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _217 = uv;\n    }\n    return _217;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _195 = fa_linear_to_srgb(param);\n        c = _195;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _204 = fa_srgb_to_linear(param_1);\n            c = _204;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _61;\n    if (i.front_facing)\n    {\n        _61 = i.world_normal;\n    }\n    else\n    {\n        _61 = -i.world_normal;\n    }\n    vec3 _86 = normalize(i.world_tangent.xyz - (_61 * dot(_61, i.world_tangent.xyz)));\n    vec3 _114 = normalize(((_86 * m.x) + ((cross(_61, _86) * i.world_tangent.w) * m.y)) + (_61 * m.z));\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = _114;\n    }\n    else\n    {\n        _117 = -_114;\n    }\n    return _117;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _270 = fa_tex_fix(param_2, param_3);\n    vec4 _955 = base_t;\n    _955.x = _270.x;\n    _955.y = _270.y;\n    _955.z = _270.z;\n    base_t = _955;\n    vec4 _285 = (_955 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _898 = i.world_normal;\n    vec2 _921 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _323 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_323 * 2.0) - vec3(1.0);\n        bool _331 = fa_mesh_fs_params[57].w > 0.5;\n        bool _338;\n        if (_331)\n        {\n            _338 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _338 = _331;\n        }\n        if (_338)\n        {\n            _921 = m.xy;\n        }\n        else\n        {\n            vec3 _347 = m;\n            vec2 _349 = _347.xy * fa_mesh_fs_params[6].x;\n            vec3 _963 = _347;\n            _963.x = _349.x;\n            _963.y = _349.y;\n            m = _963;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _963;\n            _898 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _380 = fa_tex_fix(param_12, param_13);\n    vec4 _966 = mrt;\n    _966.x = _380.x;\n    _966.y = _380.y;\n    _966.z = _380.z;\n    mrt = _966;\n    vec4 _412 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _412.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _424 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _456 = fa_tex_fix(param_20, param_21);\n    float _903 = fa_mesh_fs_params[20].x;\n    float _904 = fa_mesh_fs_params[20].y;\n    float _907 = fa_mesh_fs_params[20].z;\n    float _906 = fa_mesh_fs_params[21].w;\n    float _909 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _903 *= _424.y;\n            _904 *= _424.z;\n            _906 *= _412.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _907 *= mrt.x;\n            _909 *= mrt.w;\n        }\n    }\n    return Surface(_285.xyz, _285.w, _898, clamp(fa_mesh_fs_params[5].x * _380.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _380.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_424.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _456), _903, _904, fa_mesh_fs_params[21].xyz, _906, _907, fa_mesh_fs_params[20].w, _909, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _921);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _769 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _769 = -_769;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    vec3 _626 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _769, fa_world_tangent, _616, fa_vertex_color, _626, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _641 = normalize(param_3.normal);\n    vec3 _656 = normalize(vec3(dot(fa_pre_r0, _641), dot(fa_pre_r1, _641), dot(fa_pre_r2, _641)));\n    float _668 = _656.z;\n    vec2 e = _656.xy / vec2((abs(_656.x) + abs(_656.y)) + abs(_668));\n    if (_668 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _711 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _718;\n    if (_711)\n    {\n        _718 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _718 = _711;\n    }\n    if (_718)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_94",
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
            "inst_name": "_332",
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
            "inst_name": "_647",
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
            "inst_name": "_835",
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
            "size": 928,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_212",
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
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _254 = int(fa_skin[0].y);\n    if (_254 < 0)\n    {\n        return;\n    }\n    int param = _254;\n    vec4 _263 = fa_pal_texel(param);\n    int _269 = min(int(_263.x), 64);\n    int _273 = int(_263.y);\n    int _278 = max(int(_263.z), 1);\n    int _282 = int(_263.w);\n    int _285 = _282 & 1;\n    int _286 = 1 + _285;\n    int _290 = _286 + ((_282 >> 1) & 1);\n    if (gl_VertexID >= _273)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _329;\n    for (int i = 0; i < _269; i++)\n    {\n        int param_1 = (_254 + 1) + (i >> 1);\n        vec4 _324 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _329 = _324.xy;\n        }\n        else\n        {\n            _329 = _324.zw;\n        }\n        int _347 = ((int(_329.x) * _273) + gl_VertexID) * _290;\n        int param_2 = _347;\n        int param_3 = _278;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _329.y);\n        if (shading)\n        {\n            if (_285 != 0)\n            {\n                int param_4 = _347 + 1;\n                int param_5 = _278;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _329.y);\n            }\n            if ((_282 & 2) != 0)\n            {\n                int param_6 = _347 + _286;\n                int param_7 = _278;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _329.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _406 = tangent;\n    vec3 _408 = _406.xyz + dt;\n    tangent.x = _408.x;\n    tangent.y = _408.y;\n    tangent.z = _408.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _139 = cross(model[1].xyz, model[2].xyz);\n    float _143 = (dot(model[0].xyz, _139) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_139 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _143, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _143), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _77 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _92;\n    if (!_77)\n    {\n        _92 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _92 = _77;\n    }\n    if (_92)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_197",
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
            "inst_name": "_251",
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
            "inst_name": "_430",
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
      }
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _225 = int(fa_skin[0].x);\n    if (_225 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _260 = _225 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _260;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _260 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _260 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _125 = cross(model[1].xyz, model[2].xyz);\n    float _129 = (dot(model[0].xyz, _125) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_125 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _129, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _129), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _63 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _78;\n    if (!_63)\n    {\n        _78 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _78 = _63;\n    }\n    if (_78)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    fa_inst_begin();\n    mat4 param_2 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_3 = fa_position;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    vec2 param_6 = fa_texcoord0;\n    vec4 param_7 = fa_color;\n    VertexData param_8 = fa_vertex_data(param_2, param_3, param_4, param_5, param_6, param_7);\n    vertex(param_8);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_8.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_183",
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
            "inst_name": "_222",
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
            "inst_name": "_344",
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
      }
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_mesh_vs_params[12];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights)\n{\n    int _244 = int(fa_skin[0].x);\n    if (_244 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _279 = _244 + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _279;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _279 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _279 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _378 = int(fa_skin[0].y);\n    if (_378 < 0)\n    {\n        return;\n    }\n    int param = _378;\n    vec4 _387 = fa_pal_texel(param);\n    int _393 = min(int(_387.x), 64);\n    int _397 = int(_387.y);\n    int _402 = max(int(_387.z), 1);\n    int _406 = int(_387.w);\n    int _409 = _406 & 1;\n    int _410 = 1 + _409;\n    int _414 = _410 + ((_406 >> 1) & 1);\n    if (gl_VertexID >= _397)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _453;\n    for (int i = 0; i < _393; i++)\n    {\n        int param_1 = (_378 + 1) + (i >> 1);\n        vec4 _448 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _453 = _448.xy;\n        }\n        else\n        {\n            _453 = _448.zw;\n        }\n        int _471 = ((int(_453.x) * _397) + gl_VertexID) * _414;\n        int param_2 = _471;\n        int param_3 = _402;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _453.y);\n        if (shading)\n        {\n            if (_409 != 0)\n            {\n                int param_4 = _471 + 1;\n                int param_5 = _402;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _453.y);\n            }\n            if ((_406 & 2) != 0)\n            {\n                int param_6 = _471 + _410;\n                int param_7 = _402;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _453.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _530 = tangent;\n    vec3 _532 = _530.xyz + dt;\n    tangent.x = _532.x;\n    tangent.y = _532.y;\n    tangent.z = _532.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _144 = cross(model[1].xyz, model[2].xyz);\n    float _148 = (dot(model[0].xyz, _144) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_144 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _148, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _148), texcoord0 * fa_mesh_vs_params[8].xy, color, position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _82 = fa_vs_points.data[gl_InstanceID].pos.w < 0.5;\n    bool _97;\n    if (!_82)\n    {\n        _97 = fa_vs_extra.data[gl_InstanceID].pos.w < (-1.0);\n    }\n    else\n    {\n        _97 = _82;\n    }\n    if (_97)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[gl_InstanceID].pos.xyz;\n    v.color = fa_vs_points.data[gl_InstanceID].tint;\n}\n\nvoid main()\n{\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_2 = p;\n    vec3 param_3 = fa_normal;\n    vec4 param_4 = fa_tangent;\n    fa_morph(param_2, param_3, param_4);\n    p = param_2;\n    mat4 param_5 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * fa_skin_matrix(param, param_1);\n    vec3 param_6 = param_2;\n    vec3 param_7 = param_3;\n    vec4 param_8 = param_4;\n    vec2 param_9 = fa_texcoord0;\n    vec4 param_10 = fa_color;\n    VertexData param_11 = fa_vertex_data(param_5, param_6, param_7, param_8, param_9, param_10);\n    vertex(param_11);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_11.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_202",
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
            "inst_name": "_241",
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
            "inst_name": "_554",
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
      }
    }
  }
}
