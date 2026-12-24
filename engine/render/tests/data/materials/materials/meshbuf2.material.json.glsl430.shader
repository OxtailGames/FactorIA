{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "5c318d801aa107855a5d20a6b3635804b50d78bb15df7b3f4dcccb4f9458d420",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _235 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _235) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_235 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _138 = fa_mesh_vs_params[20].x > 0.5;\n    int _140;\n    if (_138)\n    {\n        _140 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _140 = gl_InstanceID;\n    }\n    bool _156 = fa_vs_points.data[_140].pos.w < 0.5;\n    bool _180;\n    if (!_156)\n    {\n        int _168;\n        if (_138)\n        {\n            _168 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _168 = gl_InstanceID;\n        }\n        _180 = fa_vs_extra.data[_168].pos.w < (-1.0);\n    }\n    else\n    {\n        _180 = _156;\n    }\n    if (_180)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_140].pos.xyz;\n    int _197;\n    if (_138)\n    {\n        _197 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _197 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_197].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _74;\n    if (_66)\n    {\n        _74 = p.w > 0.0;\n    }\n    else\n    {\n        _74 = _66;\n    }\n    if (_74)\n    {\n        vec2 _88 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _89 = p;\n        float _92 = p.w;\n        float _103 = p.w;\n        vec2 _104 = (floor(((_89.xy / vec2(_92)) * _88) + vec2(0.5)) / _88) * _103;\n        p.x = _104.x;\n        p.y = _104.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _116;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _116 = uv * p.w;\n    }\n    else\n    {\n        _116 = uv;\n    }\n    return _116;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _418 = _321.uv;\n    VertexData param_6 = _321;\n    vertex(param_6);\n    _418 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _352 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _352;\n    vec4 param_7 = _352;\n    vec4 _355 = fa_retro_snap(param_7);\n    clip = _355;\n    vec2 param_8 = _418;\n    vec4 param_9 = _355;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5021[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8223;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8223 = uv;\n    }\n    return _8223;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1675 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1682;\n    if (!_1675)\n    {\n        _1682 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    bool _1690;\n    if (!_1682)\n    {\n        _1690 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1690 = _1682;\n    }\n    bool _1697;\n    if (!_1690)\n    {\n        _1697 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1697 = _1690;\n    }\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    if (_1704)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1714 = vec4(world_pos, 1.0);\n    float _1720 = dot(fa_mesh_fs_params[16], _1714);\n    if (!(_1720 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1742 = vec2(dot(fa_mesh_fs_params[14], _1714), dot(fa_mesh_fs_params[15], _1714)) / vec2(_1720);\n    int _1746 = int(fa_mesh_fs_params[18].x);\n    int _1750 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1750) + clamp(int(floor(((_1742.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1750 - 1)) * _1746)) + clamp(int(floor(((_1742.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1746 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1826 = fa_cluster_texel(param);\n    return ivec2(int(_1826.x), int(_1826.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6967 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6970 = fwidth(_6967);\n    bool _6973 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6980;\n    if (!_6973)\n    {\n        _6980 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6980 = _6973;\n    }\n    if (_6980)\n    {\n        fa_rt_slope = min(1.5 * _6970, 0.100000001490116119384765625 * _6967);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6996 = fa_cluster_lookup(param);\n    fa_cl_slot = _6996.x;\n    fa_cl_local = _6996.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8207 = fa_linear_to_srgb(param);\n        c = _8207;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8215 = fa_srgb_to_linear(param_1);\n            c = _8215;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _597;\n    if (i.front_facing)\n    {\n        _597 = i.world_normal;\n    }\n    else\n    {\n        _597 = -i.world_normal;\n    }\n    vec3 _621 = normalize(i.world_tangent.xyz - (_597 * dot(_597, i.world_tangent.xyz)));\n    vec3 _648 = normalize(((_621 * m.x) + ((cross(_597, _621) * i.world_tangent.w) * m.y)) + (_597 * m.z));\n    vec3 _651;\n    if (i.front_facing)\n    {\n        _651 = _648;\n    }\n    else\n    {\n        _651 = -_648;\n    }\n    return _651;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8369 = fa_tex_fix(param_2, param_3);\n    vec4 _11790 = base_t;\n    _11790.x = _8369.x;\n    _11790.y = _8369.y;\n    _11790.z = _8369.z;\n    base_t = _11790;\n    vec4 _8383 = (_11790 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11516 = i.world_normal;\n    vec2 _11539 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8418 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8418 * 2.0) - vec3(1.0);\n        bool _8425 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8432;\n        if (_8425)\n        {\n            _8432 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8432 = _8425;\n        }\n        if (_8432)\n        {\n            _11539 = m.xy;\n        }\n        else\n        {\n            vec3 _8441 = m;\n            vec2 _8443 = _8441.xy * fa_mesh_fs_params[6].x;\n            vec3 _11798 = _8441;\n            _11798.x = _8443.x;\n            _11798.y = _8443.y;\n            m = _11798;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11798;\n            _11516 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8473 = fa_tex_fix(param_12, param_13);\n    vec4 _11801 = mrt;\n    _11801.x = _8473.x;\n    _11801.y = _8473.y;\n    _11801.z = _8473.z;\n    mrt = _11801;\n    vec4 _8503 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8503.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8514 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8546 = fa_tex_fix(param_20, param_21);\n    float _11521 = fa_mesh_fs_params[20].x;\n    float _11522 = fa_mesh_fs_params[20].y;\n    float _11525 = fa_mesh_fs_params[20].z;\n    float _11524 = fa_mesh_fs_params[21].w;\n    float _11527 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11521 *= _8514.y;\n            _11522 *= _8514.z;\n            _11524 *= _8503.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11525 *= mrt.x;\n            _11527 *= mrt.w;\n        }\n    }\n    return Surface(_8383.xyz, _8383.w, _11516, clamp(fa_mesh_fs_params[5].x * _8473.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8473.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8514.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8546), _11521, _11522, fa_mesh_fs_params[21].xyz, _11524, _11525, fa_mesh_fs_params[20].w, _11527, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11539);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1906 = rect.zw - rect.xy;\n    vec2 _1910 = _1906 * atlas;\n    vec2 _1914 = ddx * _1910;\n    vec2 _1918 = ddy * _1910;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1906), clamp(0.5 * log2(max(max(dot(_1914, _1914), dot(_1918, _1918)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1951 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1958;\n    if (!_1951)\n    {\n        _1958 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1958 = _1951;\n    }\n    if (_1958)\n    {\n        return;\n    }\n    vec3 _1964 = dFdx(world_pos);\n    vec3 _1967 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1971 = fa_cluster_texel(param);\n    int _1975 = int(_1971.w);\n    if (_1975 < 1)\n    {\n        return;\n    }\n    int _1985 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1985;\n    vec4 _1989 = fa_light_texel(param_1);\n    vec2 _1992 = _1989.yz;\n    int _1996 = int(_1989.w);\n    int param_2 = _1985 + 1;\n    vec4 _2001 = fa_light_texel(param_2);\n    float _2002 = _2001.x;\n    int _2008 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2012 = int(_1971.z);\n    vec3 _2277;\n    for (int k = 0; k < _1975; k++)\n    {\n        int _2025 = _2012 + k;\n        int param_3 = _1996 + (_2025 >> 2);\n        int _2042 = (_1985 + 2) + (int(fa_light_texel(param_3)[_2025 & 3]) * 7);\n        int param_4 = _2042 + 6;\n        vec4 _2047 = fa_light_texel(param_4);\n        if (((int(_2047.w + 0.5) >> _2008) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2042;\n        vec4 _2062 = fa_light_texel(param_5);\n        int param_6 = _2042 + 1;\n        vec4 _2067 = fa_light_texel(param_6);\n        int param_7 = _2042 + 2;\n        vec4 _2072 = fa_light_texel(param_7);\n        vec3 _2075 = _2062.xyz;\n        float _2080 = dot(_2075, world_pos) + _2062.w;\n        vec3 _2082 = _2067.xyz;\n        float _2087 = dot(_2082, world_pos) + _2067.w;\n        vec3 _2089 = _2072.xyz;\n        float _2094 = dot(_2089, world_pos) + _2072.w;\n        bool _2099 = abs(_2080) > 0.5;\n        bool _2107;\n        if (!_2099)\n        {\n            _2107 = abs(_2087) > 0.5;\n        }\n        else\n        {\n            _2107 = _2099;\n        }\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2094) > 0.5;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        if (_2115)\n        {\n            continue;\n        }\n        float _2130 = clamp(dot(geo_normal, normalize(_2089)) * _2047.z, 0.0, 1.0);\n        if (_2130 <= 0.0)\n        {\n            continue;\n        }\n        float _2150 = (clamp((0.5 - abs(_2094)) * 10.0, 0.0, 1.0) * _2130) * _2047.x;\n        vec2 _2158 = vec2(_2080 + 0.5, 0.5 - _2087);\n        vec2 _2168 = vec2(dot(_2075, _1964), dot(_2082, _1964));\n        vec2 _2178 = vec2(dot(_2075, _1967), dot(_2082, _1967));\n        int param_8 = _2042 + 5;\n        vec4 _2183 = fa_light_texel(param_8);\n        int param_9 = _2042 + 3;\n        vec4 _2188 = fa_light_texel(param_9);\n        int param_10 = _2042 + 4;\n        vec4 _2193 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2183.xyz;\n        bool _2203 = _2188.z > _2188.x;\n        if (_2203)\n        {\n            vec4 param_11 = _2188;\n            vec2 param_12 = _2158;\n            vec2 param_13 = _1992;\n            vec2 param_14 = _2168;\n            vec2 param_15 = _2178;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2002 > 0.5) && (_2002 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2229 = fa_dc_to_linear(param_16);\n                vec4 _11617 = tx;\n                _11617.x = _2229.x;\n                _11617.y = _2229.y;\n                _11617.z = _2229.z;\n                tx = _11617;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2150 * tex_a) * _2183.w, 0.0, 1.0)));\n        if (_2193.z > _2193.x)\n        {\n            vec4 param_17 = _2193;\n            vec2 param_18 = _2158;\n            vec2 param_19 = _1992;\n            vec2 param_20 = _2168;\n            vec2 param_21 = _2178;\n            vec4 _2273 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2002 > 1.5)\n            {\n                vec3 param_22 = _2273.xyz;\n                vec3 _2283 = fa_dc_to_srgb(param_22);\n                _2277 = _2283;\n            }\n            else\n            {\n                _2277 = _2273.xyz;\n            }\n            vec3 _2292 = (_2277 * 2.0) - vec3(1.0);\n            vec2 _2297 = _2292.xy * _2047.y;\n            vec3 _2319 = (normalize(_2075) * _2297.x) + (normalize(_2082) * _2297.y);\n            vec3 _2322 = normalize(normal);\n            normal = normalize(mix(_2322, normalize((_2322 * max(_2292.z, 0.0500000007450580596923828125)) + (_2319 - (_2322 * dot(_2322, _2319)))), vec3(clamp(_2150 * (_2203 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8875 = ix < org.x;\n    bool _8884;\n    if (!_8875)\n    {\n        _8884 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8884 = _8875;\n    }\n    bool _8892;\n    if (!_8884)\n    {\n        _8892 = iz < org.y;\n    }\n    else\n    {\n        _8892 = _8884;\n    }\n    bool _8901;\n    if (!_8892)\n    {\n        _8901 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8901 = _8892;\n    }\n    if (_8901)\n    {\n        return 0.0;\n    }\n    int _8911 = ((ix & 31) * 32) + (iz & 31);\n    int _8916 = base + (_8911 >> 2);\n    vec4 _8927 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8916 & 1023, _8916 >> 10), 0);\n    int _8930 = _8911 & 3;\n    float _8934;\n    if (_8930 == 0)\n    {\n        _8934 = _8927.x;\n    }\n    else\n    {\n        float _8942;\n        if (_8930 == 1)\n        {\n            _8942 = _8927.y;\n        }\n        else\n        {\n            float _8950;\n            if (_8930 == 2)\n            {\n                _8950 = _8927.z;\n            }\n            else\n            {\n                _8950 = _8927.w;\n            }\n            _8942 = _8950;\n        }\n        _8934 = _8942;\n    }\n    return float(y < (_8934 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8980 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8985 = _8980.xz - vec2(0.5);\n    vec2 _8988 = floor(_8985);\n    vec2 _8992 = _8985 - _8988;\n    int _8996 = int(_8988.x);\n    int _9000 = int(_8988.y);\n    int _9004 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9012 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8996;\n    int param_1 = _9000;\n    float _9020 = _8980.y;\n    float param_2 = _9020;\n    int param_3 = _9004;\n    ivec2 param_4 = _9012;\n    int _9028 = _8996 + 1;\n    int param_5 = _9028;\n    int param_6 = _9000;\n    float param_7 = _9020;\n    int param_8 = _9004;\n    ivec2 param_9 = _9012;\n    int _9042 = _9000 + 1;\n    int param_10 = _8996;\n    int param_11 = _9042;\n    float param_12 = _9020;\n    int param_13 = _9004;\n    ivec2 param_14 = _9012;\n    int param_15 = _9028;\n    int param_16 = _9042;\n    float param_17 = _9020;\n    int param_18 = _9004;\n    ivec2 param_19 = _9012;\n    float _9072 = _8992.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9072), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9072), _8992.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8662 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8672 = _8662 + vec3(dot(_8662, _8662.yzx + vec3(33.3300018310546875)));\n    return fract((_8672.x + _8672.y) * _8672.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8686 = floor(p);\n    vec2 _8689 = fract(p);\n    vec2 _8697 = (_8689 * _8689) * (vec2(3.0) - (_8689 * 2.0));\n    vec2 _8702 = mod(_8686, vec2(period));\n    vec2 _8709 = mod(_8686 + vec2(1.0), vec2(period));\n    vec2 param = _8702;\n    vec2 param_1 = vec2(_8709.x, _8702.y);\n    float _8721 = _8697.x;\n    vec2 param_2 = vec2(_8702.x, _8709.y);\n    vec2 param_3 = _8709;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8721), mix(fa_hash21(param_2), fa_hash21(param_3), _8721), _8697.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8764 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8764 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8772 = xz * 3.0;\n    vec2 _8778 = mod(floor(_8772), vec2(3840.0));\n    vec2 param = _8778 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8796 = fract(_8772) - vec2(0.5);\n    vec2 param_1 = _8778 + vec2(3.0);\n    vec2 param_2 = _8778 + vec2(29.0);\n    vec2 _8814 = _8796 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8778 + vec2(17.0);\n    float _8826 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8829 = length(_8814);\n    float _8834 = _8829 - (_8826 * 0.3499999940395355224609375);\n    return (_8814 / vec2(max(_8829, 9.9999997473787516355514526367188e-05))) * ((sin(_8834 * 70.0) * (((1.0 - _8826) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8834)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8796.x), abs(_8796.y))))) * _8764);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9088 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9088;\n    float _9092 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9092;\n    float _9096 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9096;\n    if (((_9088 <= 0.0) && (_9092 <= 0.0)) && (_9096 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9114 = 1.0 - fa_shelter(param);\n    float _9116 = wet;\n    float _9117 = _9116 * _9114;\n    wet = _9117;\n    float _9119 = snow;\n    float _9120 = _9119 * _9114;\n    snow = _9120;\n    float _9122 = pud;\n    float _9123 = _9122 * _9114;\n    pud = _9123;\n    if (((_9117 <= 0.0) && (_9120 <= 0.0)) && (_9123 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9138 = s.normal;\n    float _9142 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9138).y);\n    float _9145 = s.metallic;\n    float _9147 = 1.0 - clamp(_9145, 0.0, 1.0);\n    float _9151 = 1.0 - _9142;\n    float _9152 = wet * _9151;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9152) * _9147));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9152);\n    float _9175 = (0.300000011920928955078125 * _9152) * _9147;\n    if (_9175 > s.clearcoat)\n    {\n        s.clearcoat = _9175;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9188;\n    if (pud > 0.0)\n    {\n        _9188 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9188 = 0.0;\n    }\n    if (_9188 > 0.0)\n    {\n        vec2 _9206 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9206 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9206 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9239 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9188) * _9151;\n        if (_9239 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9239));\n            float _9254 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9254 > 0.0)\n            {\n                vec2 param_5 = _9206;\n                float param_6 = _9254;\n                float param_7 = fa_footprint;\n                vec2 _9266 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9266.x, 0.0, _9266.y) * _9239);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9239));\n            s.metallic *= (1.0 - _9239);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9239);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9239);\n            s.clearcoat = max(s.clearcoat, _9239);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9142 * 0.949999988079071044921875));\n    s.metallic *= _9151;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9142);\n    s.clearcoat *= _9151;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4946 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4954 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4957 = int(_4946);\n    int _4960 = int(_4954);\n    float _4970 = _4954 - float(_4960);\n    int _5025 = (_4957 * 9) + _4960;\n    int _5045 = ((_4957 + 1) * 9) + _4960;\n    return mix(mix(_5021[_5025], _5021[_5025 + 1], _4970), mix(_5021[_5045], _5021[_5045 + 1], _4970), _4946 - float(_4957));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11425 = false;\n    float _11426 = 1.0;\n    float _11427 = 1.0;\n    float _11428 = 1.0;\n    float _11429 = 0.0;\n    float _11430 = 0.0;\n    float _11431 = 0.0;\n    float _11432 = 0.0;\n    float _11434 = 1.0;\n    bool _11435 = false;\n    vec3 _11436 = vec3(0.0);\n    float _11437 = 1.0;\n    float _11438 = 1.0;\n    float _11439 = 1.0;\n    float _11440 = 0.0;\n    float _11441 = 0.0;\n    vec3 _11442 = vec3(1.0, 0.0, 0.0);\n    vec3 _11443 = vec3(0.0, 0.0, 1.0);\n    float _11444 = 1.0;\n    float _11445 = 1.0;\n    bool _11446 = false;\n    float _11447 = 0.0;\n    vec3 _11448 = vec3(1.0, 0.0, 0.0);\n    float _11449 = 0.0;\n    float _11450 = 0.0;\n    vec3 _11451 = vec3(1.0);\n    float _11452 = 0.0;\n    float _5105 = clamp(s.specular, 0.0, 1.0);\n    float _5109 = clamp(s.ior, 1.0, 3.0);\n    bool _5114 = (_5105 != 1.0) || (_5109 != 1.5);\n    bool _5123;\n    if (!_5114)\n    {\n        _5123 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5123 = _5114;\n    }\n    if (_5123)\n    {\n        float _5131 = (_5109 - 1.0) / (_5109 + 1.0);\n        f0 = mix(min(vec3(_5131 * _5131) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5105, s.albedo, vec3(metallic));\n        _11426 = mix(_5105, 1.0, metallic);\n        _11425 = true;\n    }\n    float _5158 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5158 > 0.0)\n    {\n        float _5166 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11429 = _5158;\n        _11430 = _5166;\n        float _5173 = _5166 * _5166;\n        _11431 = _5173;\n        _11432 = _5173 * _5173;\n        float _5185 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11434 = _5185;\n        _11427 = 1.0 - (_5158 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5185, 0.0, 1.0), 5.0))));\n        _11425 = true;\n    }\n    vec3 _5204 = max(s.sheen_color, vec3(0.0));\n    float _5213 = max(_5204.x, max(_5204.y, _5204.z));\n    if (_5213 > 0.0)\n    {\n        float _5221 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11435 = true;\n        _11436 = _5204;\n        _11437 = _5221;\n        _11438 = _5221 * _5221;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5221;\n        float _5238 = fa_sheen_albedo(param, param_1);\n        _11440 = _5238;\n        _11439 = 1.0 - min(_5213 * _5238, 1.0);\n        _11425 = true;\n    }\n    _11428 = _11427 * _11439;\n    float _5257 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5257 != 0.0)\n    {\n        vec3 _5272 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5272;\n        if (dot(_5272, _5272) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5284 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5284.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5284.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5284.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5288 = t;\n        vec3 _5289 = normalize(_5288);\n        t = _5289;\n        vec3 _5314 = normalize((_5289 * cos(s.anisotropy_rotation)) + ((cross(n, _5289) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11442 = _5314;\n        _11443 = cross(n, _5314);\n        float _5324 = roughness * roughness;\n        float _5330 = mix(_5324, 1.0, _5257 * _5257);\n        bool _5332 = _5257 > 0.0;\n        _11444 = _5332 ? _5330 : _5324;\n        _11445 = _5332 ? _5324 : _5330;\n        _11441 = _5257;\n        _11425 = true;\n    }\n    float _5349 = clamp(s.hair, 0.0, 1.0);\n    if (_5349 > 0.0)\n    {\n        vec3 _5364 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5364;\n        if (dot(_5364, _5364) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5375 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5375.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5375.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5375.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5379 = t_1;\n        vec3 _5380 = normalize(_5379);\n        t_1 = _5380;\n        vec3 _5389 = cross(n, _5380) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11448 = normalize((t_1 * s.hair_flow.x) + (_5389 * s.hair_flow.y));\n        }\n        else\n        {\n            _11448 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5389 * sin(s.anisotropy_rotation)));\n        }\n        _11446 = true;\n        _11447 = _5349;\n        _11449 = clamp(s.hair_shift, -1.0, 1.0);\n        _11450 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11451 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11452 = clamp(s.hair_wrap, 0.0, 1.0) * _5349;\n        _11425 = true;\n    }\n    return FaLayers(_11425, _11426, _11427, _11428, _11429, _11430, _11431, _11432, i.world_normal, _11434, _11435, _11436, _11437, _11438, _11439, _11440, _11441, _11442, _11443, _11444, _11445, _11446, _11447, _11448, _11449, _11450, _11451, _11452);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4101 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4101;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4757 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4762 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4757 > 0.0005000000237487256526947021484375)\n    {\n        if (_4762)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4757;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4757;\n        }\n    }\n    bool _4813 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4813)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4844 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4844)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4762 || _4813) || _4844)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4121 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4124 = _4121.x;\n    float _4126 = _4121.z;\n    vec2 e = vec2(_4124, _4126);\n    if (_4121.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4126)) * ((_4124 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4124)) * ((_4126 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9355 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9360 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9365 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9370 = fa_light_texel(param_3);\n    bool _9373 = _9370.z < 0.5;\n    bool _9381;\n    if (!_9373)\n    {\n        _9381 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9381 = _9373;\n    }\n    if (_9381)\n    {\n        return vec3(0.0);\n    }\n    float _9388 = max(_9355.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9391 = _9360.xyz;\n    vec3 _9395 = _9355.xyz;\n    vec3 _9399 = (fa_world_pos - _9395) / vec3(_9388);\n    vec3 _9408 = min(_9399 + vec3(0.5), (_9391 - vec3(0.5)) - _9399);\n    float _9417 = min(_9408.x, min(_9408.y, _9408.z));\n    if (!(_9417 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9432 = _9391 - vec3(1.0);\n    vec3 _9433 = clamp(_9399, vec3(0.0), _9432);\n    vec3 _9441 = min(floor(_9433), max(_9391 - vec3(2.0), vec3(0.0)));\n    vec3 _9445 = _9433 - _9441;\n    vec3 _9456 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9388));\n    int _9461 = int(_9365.y + 0.5);\n    float _9466 = 0.3257350027561187744140625 * n.y;\n    float _9470 = 0.3257350027561187744140625 * n.z;\n    float _9474 = 0.3257350027561187744140625 * n.x;\n    float _9481 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9488 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9497 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9504 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9517 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9524 = 8 + int(_9370.w);\n    float _9551;\n    float _9564;\n    float _9578;\n    for (int k = 0; k < _9524; k++)\n    {\n        float _9537 = float(k & 1);\n        float _9541 = float((k >> 1) & 1);\n        float _9545 = float((k >> 2) & 1);\n        if (_9537 > 0.5)\n        {\n            _9551 = _9445.x;\n        }\n        else\n        {\n            _9551 = 1.0 - _9445.x;\n        }\n        if (_9541 > 0.5)\n        {\n            _9564 = _9445.y;\n        }\n        else\n        {\n            _9564 = 1.0 - _9445.y;\n        }\n        if (_9545 > 0.5)\n        {\n            _9578 = _9445.z;\n        }\n        else\n        {\n            _9578 = 1.0 - _9445.z;\n        }\n        float _9588 = (_9551 * _9564) * _9578;\n        if (!(_9588 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9601 = min(_9441 + vec3(_9537, _9541, _9545), _9432);\n        int _9621 = int(((_9365.x + _9601.x) + (_9360.x * (_9601.y + (_9360.y * _9601.z)))) + 0.5);\n        vec2 _9636 = vec2(float(_9621 % _9461) * 10.0, 1024.0 + (float(_9621 / _9461) * 11.0));\n        vec2 param_4 = _9636 + vec2(9.5, 10.5);\n        vec4 _9644 = fa_gi_fetch(param_4);\n        bool _9647 = _9644.y < 0.5;\n        bool _9656;\n        if (!_9647)\n        {\n            _9656 = _9644.x > _9370.y;\n        }\n        else\n        {\n            _9656 = _9647;\n        }\n        if (_9656)\n        {\n            continue;\n        }\n        vec3 _9668 = _9456 - (_9395 + (_9601 * _9388));\n        float _9671 = length(_9668);\n        vec3 _9677 = _9668 / vec3(max(_9671, 9.9999997473787516355514526367188e-05));\n        float _9687 = max(9.9999997473787516355514526367188e-05, (dot(-_9677, n) + 1.0) * 0.5);\n        float w = _9588 * (_9687 * _9687);\n        vec3 param_5 = _9677;\n        vec2 param_6 = (_9636 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9706 = fa_gi_fetch(param_6);\n        float _9713 = _9671 / max(_9365.z, 9.9999997473787516355514526367188e-05);\n        float _9716 = _9706.x;\n        if (_9713 > _9716)\n        {\n            float _9729 = max(_9706.y - (_9716 * _9716), 0.0);\n            float _9734 = _9713 - _9716;\n            float _9743 = _9729 / max(_9729 + (_9734 * _9734), 9.9999999600419720025001879548654e-13);\n            w *= ((_9743 * _9743) * _9743);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9636 + vec2(0.5, 10.5);\n        vec2 param_8 = _9636 + vec2(1.5, 10.5);\n        vec2 param_9 = _9636 + vec2(2.5, 10.5);\n        vec2 param_10 = _9636 + vec2(3.5, 10.5);\n        vec2 param_11 = _9636 + vec2(4.5, 10.5);\n        vec2 param_12 = _9636 + vec2(5.5, 10.5);\n        vec2 param_13 = _9636 + vec2(6.5, 10.5);\n        vec2 param_14 = _9636 + vec2(7.5, 10.5);\n        vec2 param_15 = _9636 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9466)) + (fa_gi_fetch(param_9).xyz * _9470)) + (fa_gi_fetch(param_10).xyz * _9474)) + (fa_gi_fetch(param_11).xyz * _9481)) + (fa_gi_fetch(param_12).xyz * _9488)) + (fa_gi_fetch(param_13).xyz * _9497)) + (fa_gi_fetch(param_14).xyz * _9504)) + (fa_gi_fetch(param_15).xyz * _9517)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9417 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9867;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9867 = _9370.x;\n    }\n    else\n    {\n        _9867 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9365.w * _9867);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _9888 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9896;\n    if (_9888)\n    {\n        _9896 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9896 = _9888;\n    }\n    vec4 _9897;\n    if (_9896)\n    {\n        _9897 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9897 = fa_mesh_fs_params[0];\n    }\n    vec3 _9909 = normalize(_9897.xyz - fa_world_pos);\n    int _9914 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9919 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9919) && (k < 8); k++)\n    {\n        int param = _9914 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9909;\n        vec3 _9944 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9949 = param_3 * left;\n        acc += (_9944 * _9949);\n        left -= _9949;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9978 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9978;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10020 = vec4(fa_world_pos, 1.0);\n        vec2 _10039 = vec2(dot(fa_mesh_fs_params[26], _10020), dot(fa_mesh_fs_params[27], _10020)) / vec2(max(dot(fa_mesh_fs_params[28], _10020), 9.9999997473787516355514526367188e-05));\n        float _10048;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10048 = (_10039.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10048 = 0.5 - (_10039.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10039.x * 0.5) + 0.5, _10048) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6937;\n    if (fa_lm.z > 0.5)\n    {\n        _6937 = 0.0;\n    }\n    else\n    {\n        _6937 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6948 = _6937 < 1.0;\n    bool _6954;\n    if (_6948)\n    {\n        int param = li;\n        _6954 = fa_light_baked(param);\n    }\n    else\n    {\n        _6954 = _6948;\n    }\n    return _6954 ? _6937 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7169 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7175;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7175 = normalize(_7169);\n    }\n    else\n    {\n        _7175 = normalize(_7169 - world_pos);\n    }\n    vec3 _7190;\n    if (dot(gn, _7175) < 0.0)\n    {\n        _7190 = -gn;\n    }\n    else\n    {\n        _7190 = gn;\n    }\n    return _7190;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _901 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _914 = (c - (ru * hx)) - p;\n        vec3 _920 = ru * (2.0 * hx);\n        float _926 = max(dot(_920, _920), 9.9999999392252902907785028219223e-09);\n        float _930 = dot(_914, _920);\n        float t = clamp((-_930) / _926, 0.0, 1.0);\n        if (_901)\n        {\n            float _945 = dot(r, _920);\n            float _951 = _926 - (_945 * _945);\n            if (abs(_951) > (9.9999997473787516355514526367188e-06 * _926))\n            {\n                t = clamp(((dot(r, _914) * _945) - _930) / _951, 0.0, 1.0);\n            }\n        }\n        return (p + _914) + (_920 * t);\n    }\n    vec3 q = p;\n    float _983 = dot(r, axis);\n    bool _991;\n    if (_901)\n    {\n        _991 = abs(_983) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _991 = _901;\n    }\n    if (_991)\n    {\n        float _1001 = dot(c - p, axis) / _983;\n        if (_1001 > 0.0)\n        {\n            q = p + (r * _1001);\n        }\n    }\n    vec3 _1014 = q - c;\n    vec2 xy = vec2(dot(_1014, ru), dot(_1014, uu));\n    if (shape > 0.5)\n    {\n        float _1029 = length(xy);\n        if (_1029 > hx)\n        {\n            xy *= (hx / _1029);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _663 = abs(d);\n    float _665 = _663.x;\n    float _667 = _663.y;\n    bool _668 = _665 >= _667;\n    bool _676;\n    if (_668)\n    {\n        _676 = _665 >= _663.z;\n    }\n    else\n    {\n        _676 = _668;\n    }\n    int _677;\n    if (_676)\n    {\n        _677 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _691;\n        if (_667 >= _663.z)\n        {\n            _691 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _691 = (d.z > 0.0) ? 4 : 5;\n        }\n        _677 = _691;\n    }\n    return _677;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _821 = dot(d, right);\n    float _825 = dot(d, up);\n    float _836;\n    if (((_821 * _821) + (_825 * _825)) > 1.0000000133514319600180897396058e-10)\n    {\n        _836 = atan(_825, _821) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _836 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_836 - floor(_836)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1067 = fa_light_base(param);\n    bool _1071 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1067;\n    vec4 _1075 = fa_light_texel(param_1);\n    int param_2 = _1067 + 1;\n    vec4 _1080 = fa_light_texel(param_2);\n    float _1083 = _1080.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1095 = _1071 && (_1083 > 2.5);\n    fa_light_is_area = _1095;\n    bool _1097 = _1083 < 0.5;\n    vec3 l;\n    if (_1097)\n    {\n        l = normalize(_1075.xyz);\n        if (_1071)\n        {\n            int param_3 = _1067 + 6;\n            vec4 _1111 = fa_light_texel(param_3);\n            if (_1111.z > 0.5)\n            {\n                int param_4 = _1067 + 4;\n                vec4 _1121 = fa_light_texel(param_4);\n                int param_5 = _1067 + 5;\n                vec4 _1126 = fa_light_texel(param_5);\n                vec2 param_6 = _1111.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1121.xyz) * _1121.w, (-dot(world_pos, _1126.xyz)) * _1126.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1156 = _1075.xyz;\n        vec3 _1158 = _1156 - world_pos;\n        vec3 to_light = _1158;\n        float _1161 = length(_1158);\n        float reach = _1161;\n        bool front = true;\n        if (_1095)\n        {\n            int param_8 = _1067 + 7;\n            reach = max(_1161 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1067 + 4;\n            vec4 _1185 = fa_light_texel(param_9);\n            int param_10 = _1067 + 5;\n            vec4 _1190 = fa_light_texel(param_10);\n            int param_11 = _1067 + 6;\n            vec4 _1195 = fa_light_texel(param_11);\n            float _1196 = _1195.w;\n            int param_12 = _1067 + 2;\n            vec3 _1203 = normalize(fa_light_texel(param_12).xyz);\n            bool _1205 = _1196 > 1.5;\n            bool _1213;\n            if (!_1205)\n            {\n                _1213 = dot(_1203, to_light) < 0.0;\n            }\n            else\n            {\n                _1213 = _1205;\n            }\n            front = _1213;\n            vec3 r = vec3(0.0);\n            bool _1220 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1231;\n            if (_1220)\n            {\n                _1231 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1231 = _1220;\n            }\n            vec4 _1232;\n            if (_1231)\n            {\n                _1232 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1232 = fa_mesh_fs_params[0];\n            }\n            vec3 _1245 = _1232.xyz - world_pos;\n            bool _1249 = dot(n, n) > 0.5;\n            bool _1257;\n            if (_1249)\n            {\n                _1257 = dot(_1245, _1245) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1257 = _1249;\n            }\n            if (_1257)\n            {\n                r = reflect(-normalize(_1245), normalize(n));\n            }\n            vec3 param_13 = _1156;\n            vec3 param_14 = _1203;\n            vec3 param_15 = _1185.xyz;\n            vec3 param_16 = _1190.xyz;\n            float param_17 = _1185.w;\n            float param_18 = _1190.w;\n            float param_19 = _1196;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1293 = length(to_light);\n        dist = _1293;\n        l = to_light / vec3(max(_1293, 9.9999997473787516355514526367188e-05));\n        float _1307 = reach / max(_1075.w, 0.001000000047497451305389404296875);\n        float _1313 = clamp(1.0 - (_1307 * _1307), 0.0, 1.0);\n        float _1315;\n        if (front)\n        {\n            _1315 = _1313 * _1313;\n        }\n        else\n        {\n            _1315 = 0.0;\n        }\n        atten = _1315;\n        bool _1326 = _1083 < 2.5;\n        if ((_1083 > 1.5) && _1326)\n        {\n            int param_22 = _1067 + 2;\n            vec4 _1334 = fa_light_texel(param_22);\n            float _1344 = _1334.w;\n            int param_23 = _1067 + 3;\n            vec4 _1349 = fa_light_texel(param_23);\n            float _1350 = _1349.x;\n            float cos_inner = _1350;\n            if (_1350 > 1.5)\n            {\n                cos_inner = mix(_1344, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1344, cos_inner, dot(-l, normalize(_1334.xyz)));\n        }\n        if (_1071 && (_1083 < 1.5))\n        {\n            int param_24 = _1067 + 6;\n            vec4 _1374 = fa_light_texel(param_24);\n            if (_1374.z > 0.5)\n            {\n                vec3 _1382 = -to_light;\n                int param_25 = _1067 + 4;\n                int param_26 = _1067 + 5;\n                vec3 _1396 = fa_light_texel(param_25).xyz;\n                vec3 _1400 = fa_light_texel(param_26).xyz;\n                vec3 _1409 = vec3(dot(_1382, _1396), dot(_1382, _1400), dot(_1382, cross(_1396, _1400)));\n                vec3 param_27 = _1409;\n                int _1413 = fa_cube_face(param_27);\n                int param_28 = _1413;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1440 = vec2(dot(_1409, cross(param_29, param_30)), dot(_1409, param_30)) / vec2(max(dot(_1409, param_29), 9.9999997473787516355514526367188e-05));\n                int _1444 = _1413 / 3;\n                vec2 param_31 = _1374.xy + (vec2(float(_1413 - (_1444 * 3)), float(_1444)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1440.x), 0.5 - (0.5 * _1440.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1067 + 7;\n            vec4 _1474 = fa_light_texel(param_33);\n            if (_1474.z > 0.5)\n            {\n                int param_34 = _1067 + 2;\n                int param_35 = _1067 + 4;\n                int param_36 = _1067 + 5;\n                vec2 param_37 = _1474.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1071 && _1326)\n            {\n                int param_42 = _1067 + 6;\n                vec4 _1521 = fa_light_texel(param_42);\n                int param_43 = _1067 + 7;\n                vec4 _1526 = fa_light_texel(param_43);\n                bool _1529 = _1521.z > 0.5;\n                bool _1536;\n                if (!_1529)\n                {\n                    _1536 = _1526.z > 0.5;\n                }\n                else\n                {\n                    _1536 = _1529;\n                }\n                if (_1536)\n                {\n                    int param_44 = _1067 + 2;\n                    vec4 _1543 = fa_light_texel(param_44);\n                    vec3 _1547 = normalize(_1543.xyz);\n                    int param_45 = _1067 + 4;\n                    vec4 _1552 = fa_light_texel(param_45);\n                    int param_46 = _1067 + 5;\n                    vec4 _1557 = fa_light_texel(param_46);\n                    if (_1529)\n                    {\n                        vec3 _1565 = -to_light;\n                        float _1572 = _1543.w;\n                        float _1588 = 0.5 / max(dot(_1565, _1547) * (sqrt(max(1.0 - (_1572 * _1572), 0.0)) / max(_1572, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1521.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1565, _1552.xyz) * _1588), 0.5 - (dot(_1565, _1557.xyz) * _1588));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1526.z > 0.5)\n                    {\n                        vec2 param_49 = _1526.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1547;\n                        vec3 param_52 = _1552.xyz;\n                        vec3 param_53 = _1557.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11413 = _1080.xyz * atten;\n    if (_1071)\n    {\n        _11413 *= fa_light_tint;\n    }\n    int _1657;\n    if (_1097)\n    {\n        _1657 = 0;\n    }\n    else\n    {\n        _1657 = ((_1083 > 1.5) && (_1083 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11413, atten, 1.0, dist, _1657);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2401;\n    if (i == 0)\n    {\n        _2401 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2417;\n        if (i == 1)\n        {\n            _2417 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2425;\n            if (i == 2)\n            {\n                _2425 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2425 = fa_shadows[24].w;\n            }\n            _2417 = _2425;\n        }\n        _2401 = _2417;\n    }\n    return _2401;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2458 = fa_shadow_depth(param, param_1);\n    float _2462;\n    if (conv.x < 0.5)\n    {\n        _2462 = _2458;\n    }\n    else\n    {\n        _2462 = (conv.y * conv.z) / (conv.z - (_2458 * (conv.z - conv.y)));\n    }\n    return _2462;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2362;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2362 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2362 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2362, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2508 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2514 = vec2(cos(_2508), sin(_2508));\n    vec2 dir = _2514;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2523;\n        if (k < 0.0)\n        {\n            _2523 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2523 = k;\n        }\n        float _2542 = clamp((_2523 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2561 = sqrt((float(i) + 0.5) * 0.0625) * _2542;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2561));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2575 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2575 < (zr - (_2561 * plane)))\n            {\n                sum += _2575;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2603 = sum / cnt;\n        float _2613;\n        if (k < 0.0)\n        {\n            _2613 = (-k) / max(_2603, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2613 = k;\n        }\n        radius = clamp(((max(zr - _2603, 0.0) * unit) * _2613) / texel_m, 1.5, 16.0);\n        dir = _2514;\n    }\n    float lit = 0.0;\n    int _2639 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2639; i_1++)\n    {\n        float _2658 = sqrt((float(i_1) + 0.5) / float(_2639)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2658));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2658 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2639);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2704 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2709 = clamp(dot(n, l), 0.0, 1.0);\n    float _2715 = sqrt(1.0 - (_2709 * _2709));\n    float _2723 = min(_2715 / max(_2709, 0.20000000298023223876953125), 4.0);\n    float _2728;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2728 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2728 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2753 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2728 * _2715)), 1.0);\n    float _2760 = _2753.x;\n    bool _2763 = _2760 < fa_shadows[ci * 1 + 16].x;\n    bool _2772;\n    if (!_2763)\n    {\n        _2772 = _2760 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2772 = _2763;\n    }\n    bool _2781;\n    if (!_2772)\n    {\n        _2781 = _2753.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2781 = _2772;\n    }\n    bool _2790;\n    if (!_2781)\n    {\n        _2790 = _2753.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2790 = _2781;\n    }\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2753.z > 1.0;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return -1.0;\n    }\n    float _2805;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2805 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2805 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2753.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2753.z - ((_2805 * (1.0 + (0.5 * _2723))) / _2704);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2704;\n    float param_5 = _2704 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2723, 3.0)) * 0.5) / _2704;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3183 = int(fa_shadows[25].x + 0.5);\n    if (_3183 < 1)\n    {\n        return 1.0;\n    }\n    float _3198 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3183 - 1;\n    if (_3198 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3210 = _3183 > 1;\n    bool _3217;\n    if (_3210)\n    {\n        _3217 = _3198 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3217 = _3210;\n    }\n    if (_3217)\n    {\n        ci = 1;\n    }\n    bool _3221 = _3183 > 2;\n    bool _3228;\n    if (_3221)\n    {\n        _3228 = _3198 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3228 = _3221;\n    }\n    if (_3228)\n    {\n        ci = 2;\n    }\n    bool _3232 = _3183 > 3;\n    bool _3239;\n    if (_3232)\n    {\n        _3239 = _3198 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3239 = _3232;\n    }\n    if (_3239)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3250 = min(_3183, 4);\n    float _3291;\n    for (int c = ci; c < _3250; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3270 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3270;\n            break;\n        }\n        if (_3270 < 0.0)\n        {\n            continue;\n        }\n        s = _3270;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3291 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3291 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3310 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3291, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3198 - (fa_shadow_split_at(param_7) - _3310)) / _3310, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3342;\n        if ((ci + 1) < _3183)\n        {\n            _3342 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3342 = 1.0;\n        }\n        s = mix(s, _3342, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3450 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3456;\n    if (_3450)\n    {\n        _3456 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3456 = _3450;\n    }\n    if (_3456)\n    {\n        float _3470 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3478 = vec4(fa_world_pos, 1.0);\n        float _3484 = dot(fa_mesh_fs_params[28], _3478);\n        if (_3484 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3503 = vec2(dot(fa_mesh_fs_params[26], _3478), dot(fa_mesh_fs_params[27], _3478)) / vec2(_3484);\n            float _3508 = (_3503.x * 0.5) + 0.5;\n            float _3512;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3512 = (_3503.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3512 = 0.5 - (_3503.y * 0.5);\n            }\n            bool _3528 = _3508 >= 0.0;\n            bool _3534;\n            if (_3528)\n            {\n                _3534 = _3508 < 1.0;\n            }\n            else\n            {\n                _3534 = _3528;\n            }\n            bool _3540;\n            if (_3534)\n            {\n                _3540 = _3512 >= 0.0;\n            }\n            else\n            {\n                _3540 = _3534;\n            }\n            bool _3546;\n            if (_3540)\n            {\n                _3546 = _3512 < 1.0;\n            }\n            else\n            {\n                _3546 = _3540;\n            }\n            if (_3546)\n            {\n                vec4 _3571 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3508, _3512) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3574 = _3571.w > 0.5;\n                bool _3590;\n                if (_3574)\n                {\n                    _3590 = abs(_3470 - _3571.x) <= (((0.00200000009499490261077880859375 * _3470) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3590 = _3574;\n                }\n                if (_3590)\n                {\n                    rt_hit = true;\n                    rt_vis = _3571.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3597 = !rt_hit;\n    bool _3604;\n    if (!_3597)\n    {\n        _3604 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3604 = _3597;\n    }\n    if (_3604)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3620;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3620 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3620 = rt_vis;\n        }\n        return _3620;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3643 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3646 = _3643.w > 0.5;\n    bool _3656;\n    if (_3646)\n    {\n        _3656 = abs(d - _3643.x) <= tol;\n    }\n    else\n    {\n        _3656 = _3646;\n    }\n    if (_3656)\n    {\n        best = min(best, mod(floor(_3643.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2863 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2870;\n    if (!_2863)\n    {\n        _2870 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2870 = _2863;\n    }\n    if (_2870)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2883 = fa_light_texel(param);\n    float _2884 = _2883.x;\n    if (_2884 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2893 = int(_2884 + 0.5);\n    int param_1 = _2893;\n    vec4 _2897 = fa_light_texel(param_1);\n    int param_2 = _2893 + 1;\n    vec4 _2902 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2905 = _2897.y;\n    if (_2905 > 0.0)\n    {\n        float _2922 = 1.0 - smoothstep(0.75 * _2905, _2905, length(world - fa_shadows[27].xyz));\n        fade = _2922;\n        if (_2922 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2897.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2946 = (_2893 + 2) + (face * 6);\n    int param_4 = _2946;\n    int param_5 = _2946 + 1;\n    int param_6 = _2946 + 3;\n    vec4 _2960 = fa_light_texel(param_6);\n    int param_7 = _2946 + 4;\n    vec4 _2965 = fa_light_texel(param_7);\n    int param_8 = _2946 + 5;\n    vec4 _2970 = fa_light_texel(param_8);\n    float _2982 = _2970.x * max(dot(_2960, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2987 = clamp(dot(n, l), 0.0, 1.0);\n    float _3010 = clamp(dot(n, _2960.xyz), -1.0, 1.0);\n    float _3029 = min(sqrt(1.0 - (_3010 * _3010)) / max(abs(dot(n, world - lpos)) / max(dot(_2960, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3032 = _2902.y;\n    float _3034;\n    if (_3032 > 0.0)\n    {\n        _3034 = _3032;\n    }\n    else\n    {\n        _3034 = 1.5 * _2982;\n    }\n    vec4 _3054 = vec4(world + (n * (_3034 * sqrt(1.0 - (_2987 * _2987)))), 1.0);\n    float _3058 = dot(_2960, _3054);\n    float _3061 = _2970.y;\n    if (_3058 < _3061)\n    {\n        return 1.0;\n    }\n    vec2 _3076 = vec2(dot(fa_light_texel(param_4), _3054), dot(fa_light_texel(param_5), _3054)) / vec2(_3058);\n    float _3078 = _3076.x;\n    bool _3081 = _3078 < _2965.x;\n    bool _3090;\n    if (!_3081)\n    {\n        _3090 = _3078 > _2965.z;\n    }\n    else\n    {\n        _3090 = _3081;\n    }\n    bool _3099;\n    if (!_3090)\n    {\n        _3099 = _3076.y < _2965.y;\n    }\n    else\n    {\n        _3099 = _3090;\n    }\n    bool _3108;\n    if (!_3099)\n    {\n        _3108 = _3076.y > _2965.w;\n    }\n    else\n    {\n        _3108 = _3099;\n    }\n    if (_3108)\n    {\n        return 1.0;\n    }\n    float _3114 = _2902.x;\n    float _3116;\n    if (_3114 > 0.0)\n    {\n        _3116 = _3114;\n    }\n    else\n    {\n        _3116 = 1.5 * _2982;\n    }\n    vec2 param_9 = _3076;\n    vec4 param_10 = _2965;\n    float param_11 = _3058 - (_3116 * (1.0 + (0.5 * _3029)));\n    float param_12 = _2982;\n    float param_13 = 1.0;\n    float param_14 = _2970.z * 0.25;\n    float param_15 = (_2982 * min(_3029, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3061, _2970.z);\n    int param_17 = int(_2897.z + 0.5);\n    float param_18 = _2897.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3676 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3682;\n    if (_3676)\n    {\n        _3682 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3682 = _3676;\n    }\n    bool _3688;\n    if (_3682)\n    {\n        _3688 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3688 = _3682;\n    }\n    if (_3688)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3700 = fa_light_texel(param);\n        float _3701 = _3700.z;\n        if (_3701 > 0.5)\n        {\n            traced = true;\n            float _3714 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3720 = ((0.00200000009499490261077880859375 * _3714) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3726 = vec4(world, 1.0);\n            float _3731 = dot(fa_mesh_fs_params[28], _3726);\n            if (_3731 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3748 = vec2(dot(fa_mesh_fs_params[26], _3726), dot(fa_mesh_fs_params[27], _3726)) / vec2(_3731);\n                float _3753 = (_3748.x * 0.5) + 0.5;\n                float _3757;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3757 = (_3748.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3757 = 0.5 - (_3748.y * 0.5);\n                }\n                bool _3773 = _3753 >= 0.0;\n                bool _3779;\n                if (_3773)\n                {\n                    _3779 = _3753 < 1.0;\n                }\n                else\n                {\n                    _3779 = _3773;\n                }\n                bool _3785;\n                if (_3779)\n                {\n                    _3785 = _3757 >= 0.0;\n                }\n                else\n                {\n                    _3785 = _3779;\n                }\n                bool _3791;\n                if (_3785)\n                {\n                    _3791 = _3757 < 1.0;\n                }\n                else\n                {\n                    _3791 = _3785;\n                }\n                if (_3791)\n                {\n                    ivec2 _3798 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3809 = clamp(ivec2(vec2(_3753, _3757) * fa_mesh_fs_params[24].zw), ivec2(0), _3798 - ivec2(1));\n                    float _3813;\n                    if (_3701 < 1.5)\n                    {\n                        _3813 = 1.0;\n                    }\n                    else\n                    {\n                        _3813 = (_3701 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3828 = texelFetch(fa_screen_tex_fa_shadow_smp, _3809, 0);\n                    bool _3831 = _3828.w > 0.5;\n                    bool _3841;\n                    if (_3831)\n                    {\n                        _3841 = abs(_3714 - _3828.x) <= _3720;\n                    }\n                    else\n                    {\n                        _3841 = _3831;\n                    }\n                    if (_3841)\n                    {\n                        best = mod(floor(_3828.z / _3813), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3809 + ivec2(-1);\n                        ivec2 param_2 = _3798;\n                        float param_3 = _3714;\n                        float param_4 = _3720;\n                        float param_5 = _3813;\n                        float param_6 = best;\n                        float _3867 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3867;\n                        ivec2 param_7 = _3809 + ivec2(0, -1);\n                        ivec2 param_8 = _3798;\n                        float param_9 = _3714;\n                        float param_10 = _3720;\n                        float param_11 = _3813;\n                        float param_12 = _3867;\n                        float _3882 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3882;\n                        ivec2 param_13 = _3809 + ivec2(1, -1);\n                        ivec2 param_14 = _3798;\n                        float param_15 = _3714;\n                        float param_16 = _3720;\n                        float param_17 = _3813;\n                        float param_18 = _3882;\n                        float _3897 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3897;\n                        ivec2 param_19 = _3809 + ivec2(-1, 0);\n                        ivec2 param_20 = _3798;\n                        float param_21 = _3714;\n                        float param_22 = _3720;\n                        float param_23 = _3813;\n                        float param_24 = _3897;\n                        float _3912 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3912;\n                        ivec2 param_25 = _3809 + ivec2(1, 0);\n                        ivec2 param_26 = _3798;\n                        float param_27 = _3714;\n                        float param_28 = _3720;\n                        float param_29 = _3813;\n                        float param_30 = _3912;\n                        float _3927 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3927;\n                        ivec2 param_31 = _3809 + ivec2(-1, 1);\n                        ivec2 param_32 = _3798;\n                        float param_33 = _3714;\n                        float param_34 = _3720;\n                        float param_35 = _3813;\n                        float param_36 = _3927;\n                        float _3942 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3942;\n                        ivec2 param_37 = _3809 + ivec2(0, 1);\n                        ivec2 param_38 = _3798;\n                        float param_39 = _3714;\n                        float param_40 = _3720;\n                        float param_41 = _3813;\n                        float param_42 = _3942;\n                        float _3957 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3957;\n                        ivec2 param_43 = _3809 + ivec2(1);\n                        ivec2 param_44 = _3798;\n                        float param_45 = _3714;\n                        float param_46 = _3720;\n                        float param_47 = _3813;\n                        float param_48 = _3957;\n                        float _3972 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3972;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3975 = !traced;\n    bool _3982;\n    if (!_3975)\n    {\n        _3982 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3982 = _3975;\n    }\n    if (_3982)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6134 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6141;\n    if (!_6134)\n    {\n        _6141 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6141 = _6134;\n    }\n    if (_6141)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6154 = fa_light_texel(param);\n    float _6155 = _6154.y;\n    float len = _6155;\n    if (_6155 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6165 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6173;\n    if (_6165)\n    {\n        _6173 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6173 = _6165;\n    }\n    vec4 _6174;\n    if (_6173)\n    {\n        _6174 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6174 = fa_mesh_fs_params[0];\n    }\n    float _6185 = length(world - _6174.xyz);\n    float _6194 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6185);\n    if (_6194 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6200 = len;\n    float _6203 = min(_6200, 0.89999997615814208984375 * dist);\n    len = _6203;\n    float _6208 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6185);\n    float _6213 = _6208 + (0.5 * _6203);\n    vec3 _6219 = world + (gn * _6208);\n    float _6221 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6282;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6236 = (float(k) + _6221) * 0.083333335816860198974609375;\n        vec3 _6244 = _6219 + (l * (_6236 * len));\n        vec4 _6250 = vec4(_6244, 1.0);\n        float _6255 = dot(fa_mesh_fs_params[28], _6250);\n        if (_6255 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6273 = vec2(dot(fa_mesh_fs_params[26], _6250), dot(fa_mesh_fs_params[27], _6250)) / vec2(_6255);\n        float _6277 = _6273.x * 0.5;\n        float _6278 = _6277 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6282 = (_6273.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6282 = 0.5 - (_6273.y * 0.5);\n        }\n        bool _6298 = _6278 < 0.0;\n        bool _6305;\n        if (!_6298)\n        {\n            _6305 = _6278 >= 1.0;\n        }\n        else\n        {\n            _6305 = _6298;\n        }\n        bool _6312;\n        if (!_6305)\n        {\n            _6312 = _6282 < 0.0;\n        }\n        else\n        {\n            _6312 = _6305;\n        }\n        bool _6319;\n        if (!_6312)\n        {\n            _6319 = _6282 >= 1.0;\n        }\n        else\n        {\n            _6319 = _6312;\n        }\n        if (_6319)\n        {\n            break;\n        }\n        vec4 _6343 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6278, _6282) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6343.w < 0.5)\n        {\n            continue;\n        }\n        float _6361 = (dot(fa_mesh_fs_params[29].xyz, _6244) + fa_mesh_fs_params[29].w) - _6343.x;\n        if ((_6361 > _6208) && (_6361 < _6213))\n        {\n            occ = max(occ, (1.0 - (_6236 * _6236)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6278, 0.5 - _6277), min(_6282, 1.0 - _6282))));\n        }\n    }\n    return 1.0 - (occ * _6194);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7022 = fa_baked_keep(param);\n    if (_7022 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7048 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11496 = _7048.color;\n    float _11497 = _7048.attenuation;\n    float _11498 = _7048.shadow;\n    bool _7051 = _7048.type == 0;\n    if (_7051 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7048.direction;\n        float _7062 = fa_shadow_factor(param_5, param_6);\n        _11498 = _7062;\n        _11496 *= _7062;\n    }\n    else\n    {\n        bool _7073 = _7048.type != 0;\n        bool _7079;\n        if (_7073)\n        {\n            _7079 = _11497 > 0.0;\n        }\n        else\n        {\n            _7079 = _7073;\n        }\n        if (_7079)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7048.direction;\n            float _7098 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11498 = _7098;\n            _11496 *= _7098;\n        }\n    }\n    bool _7108 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7114;\n    if (_7108)\n    {\n        _7114 = _11497 > 0.0;\n    }\n    else\n    {\n        _7114 = _7108;\n    }\n    if (_7114)\n    {\n        float _7121;\n        if (_7051)\n        {\n            _7121 = 1000000000.0;\n        }\n        else\n        {\n            _7121 = _7048._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7048.direction;\n        float param_18 = _7121;\n        float _7139 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11498 *= _7139;\n        _11496 *= _7139;\n    }\n    float _7152 = _11497;\n    float _7153 = _7152 * _7022;\n    _11497 = _7153;\n    vec3 _7157 = _11496;\n    vec3 _7158 = _7157 * _7022;\n    _11496 = _7158;\n    return LightSample(_7048.direction, _7158, _7153, _11498, _7048._distance, _7048.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7229 = v - (n * dot(v, n));\n    vec3 t = _7229;\n    float _7233 = dot(_7229, _7229);\n    float l2 = _7233;\n    if (_7233 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7243;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7243 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7243 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7243;\n        l2 = dot(_7243, _7243);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7630;\n    if ((j == 0) || (j == 7))\n    {\n        _7630 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7640;\n        if ((j == 3) || (j == 4))\n        {\n            _7640 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7640 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7630 = _7640;\n    }\n    float _7661;\n    if ((j == 1) || (j == 2))\n    {\n        _7661 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7670;\n        if ((j == 5) || (j == 6))\n        {\n            _7670 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7670 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7661 = _7670;\n    }\n    return (pc + (ex * _7630)) + (ey * _7661);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7278 = dot(a, a);\n    float _7282 = dot(b, b);\n    if ((_7278 < 1.0000000195414813782625560981111e-24) || (_7282 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7296 = a * inversesqrt(_7278);\n    vec3 _7301 = b * inversesqrt(_7282);\n    float _7305 = dot(_7296, _7301);\n    float _7308 = abs(_7305);\n    float g = (((((((((((0.0416471660137176513671875 * _7308) - 0.1924748718738555908203125) * _7308) + 0.4179156124591827392578125) * _7308) - 0.616057217121124267578125) * _7308) + 0.777722418308258056640625) * _7308) - 0.999542415142059326171875) * _7308) + 1.570791721343994140625;\n    if (_7305 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7305 * _7305), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7296, _7301) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7365 = a.z > 0.0;\n    bool _7369 = b.z > 0.0;\n    if (_7365 && _7369)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7365 != _7369)\n        {\n            vec3 _7404 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7404.z = 0.0;\n            if (_7365)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7404;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7404;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7404;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7404;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7453 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7479 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7505 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7531 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7453;\n    vec3 param_1 = _7479;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7479;\n    vec3 param_7 = _7505;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7505;\n    vec3 param_13 = _7531;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7531;\n    vec3 param_19 = _7453;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7699 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7717;\n    for (int k = 0; k < (2 * _7699); k++)\n    {\n        bool _7714 = k >= _7699;\n        if (_7714)\n        {\n            _7717 = k - _7699;\n        }\n        else\n        {\n            _7717 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7699 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7763 = 2 * _7717;\n            int param_4 = _7763 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7763 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7763 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7800 = bvec4(_7714);\n        vec4 param_16 = vec4(_7800.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7800.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7800.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7800.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7811 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7714)\n        {\n            vec2 _11767 = sum;\n            _11767.y = _11767.y + _7811;\n            sum = _11767;\n        }\n        else\n        {\n            vec2 _11770 = sum;\n            _11770.x = _11770.x + _7811;\n            sum = _11770;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7835 = fa_light_base(param);\n    int param_1 = _7835;\n    int param_2 = _7835 + 1;\n    int param_3 = _7835 + 2;\n    int param_4 = _7835 + 4;\n    vec4 _7857 = fa_light_texel(param_4);\n    int param_5 = _7835 + 5;\n    vec4 _7862 = fa_light_texel(param_5);\n    int param_6 = _7835 + 6;\n    vec4 _7867 = fa_light_texel(param_6);\n    float _7868 = _7867.w;\n    vec3 _7873 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7875 = _7868 < 1.5;\n    bool _7882;\n    if (_7875)\n    {\n        _7882 = dot(normalize(fa_light_texel(param_3).xyz), _7873) >= 0.0;\n    }\n    else\n    {\n        _7882 = _7875;\n    }\n    if (_7882)\n    {\n        return vec3(0.0);\n    }\n    bool _7891 = (_7868 > 0.5) && _7875;\n    float _7895 = _7891 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7898 = _7857.xyz;\n    float _7900 = _7857.w;\n    vec3 _7906 = _7862.xyz;\n    float _7908 = _7862.w;\n    vec3 up = _7906 * (_7908 * _7895);\n    float _7914;\n    if (_7891)\n    {\n        _7914 = (3.1415927410125732421875 * _7900) * _7900;\n    }\n    else\n    {\n        _7914 = (4.0 * _7900) * _7908;\n    }\n    if (_7868 > 1.5)\n    {\n        vec3 _7940 = cross(_7898, -_7873);\n        vec3 perp = _7940;\n        float _7944 = dot(_7940, _7940);\n        vec3 _7947;\n        if (_7944 > 1.0000000133514319600180897396058e-10)\n        {\n            _7947 = perp * inversesqrt(_7944);\n        }\n        else\n        {\n            _7947 = _7906;\n        }\n        perp = _7947;\n        up = _7947 * _7908;\n    }\n    float _7968 = max(_7914, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7978 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7978;\n    vec3 param_10 = n;\n    vec3 param_11 = _7873;\n    vec3 param_12 = _7978;\n    vec3 param_13 = n;\n    vec3 param_14 = _7898 * (_7900 * _7895);\n    vec3 param_15 = _7978;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8009 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8009;\n    vec2 param_21 = _8009 + vec2(64.0, 0.0);\n    vec4 _8019 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7868;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8031 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8031.x) + (((f0 * _8019.x) + ((vec3(f90) - f0) * _8019.y)) * _8031.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7873, _7873)) + _7968) / _7968) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5745 = 1.0 / alpha;\n    return ((2.0 + _5745) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5745)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5780 = max(dot(L.nc, l), 0.0);\n    float _5786 = max(dot(L.nc, h), 0.0);\n    float _5795 = ((_5786 * _5786) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5795) * _5795)) * (0.5 / max(mix((2.0 * _5780) * L.coat_ndv, _5780 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5780)) * _5780;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8068;\n    if (L.sheen_on)\n    {\n        _8068 = L.sheen_scale;\n    }\n    else\n    {\n        _8068 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8068);\n    vec3 _8081 = normalize(l + v);\n    int param = li;\n    vec3 _8092 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8101 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8081), 0.0);\n        float param_3 = _8101;\n        float param_4 = ndv;\n        result += ((L.sheen * _8092) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8101)) * _8101) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8081;\n        float param_8 = max(dot(v, _8081), 0.0);\n        result += (_8092 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5648 = tdh / at;\n    float _5652 = bdh / ab;\n    float _5664 = ((_5648 * _5648) + (_5652 * _5652)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5664) * _5664);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5848 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5852 = max(_5848 * 0.25, 1.0);\n    float _5874 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5878 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5874) * pow(sqrt(max(1.0 - (_5874 * _5874), 0.0)), _5848)) * (_5848 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5878) * pow(sqrt(max(1.0 - (_5878 * _5878), 0.0)), _5852)) * (_5852 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5925 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5938 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6004 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6004) * _6004);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5925);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5938;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5938 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5925, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5925));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4910 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4913 = _4910.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4913 * _4913, exp2((-9.27999973297119140625) * ndv)) * _4913) + _4910.y)) + _4910.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4341 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4348 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4355 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4361 = dot(bx.xyz, d);\n    float _4365 = dot(by.xyz, d);\n    float _4369 = dot(bz.xyz, d);\n    float _4375;\n    if (_4361 > 9.9999999747524270787835121154785e-07)\n    {\n        _4375 = (1.0 - _4341) / _4361;\n    }\n    else\n    {\n        float _4389;\n        if (_4361 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4389 = ((-1.0) - _4341) / _4361;\n        }\n        else\n        {\n            _4389 = 1000000015047466219876688855040.0;\n        }\n        _4375 = _4389;\n    }\n    float tx = _4375;\n    float _4406;\n    if (_4365 > 9.9999999747524270787835121154785e-07)\n    {\n        _4406 = (1.0 - _4348) / _4365;\n    }\n    else\n    {\n        float _4419;\n        if (_4365 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4419 = ((-1.0) - _4348) / _4365;\n        }\n        else\n        {\n            _4419 = 1000000015047466219876688855040.0;\n        }\n        _4406 = _4419;\n    }\n    float ty = _4406;\n    float _4435;\n    if (_4369 > 9.9999999747524270787835121154785e-07)\n    {\n        _4435 = (1.0 - _4355) / _4369;\n    }\n    else\n    {\n        float _4448;\n        if (_4369 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4448 = ((-1.0) - _4355) / _4369;\n        }\n        else\n        {\n            _4448 = 1000000015047466219876688855040.0;\n        }\n        _4435 = _4448;\n    }\n    float _4460 = tx;\n    float _4463 = (_4460 > 0.0) ? _4460 : 1000000015047466219876688855040.0;\n    tx = _4463;\n    float _4464 = ty;\n    float _4467 = (_4464 > 0.0) ? _4464 : 1000000015047466219876688855040.0;\n    ty = _4467;\n    float _4477 = min(_4463, min(_4467, (_4435 > 0.0) ? _4435 : 1000000015047466219876688855040.0));\n    if (_4477 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4493 = (fa_world_pos + (d * _4477)) - posw.xyz;\n    vec3 _4498;\n    if (dot(_4493, _4493) > 1.0000000133514319600180897396058e-10)\n    {\n        _4498 = normalize(_4493);\n    }\n    else\n    {\n        _4498 = d;\n    }\n    return _4498;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4173;\n    if (lv == 0)\n    {\n        _4173 = 0.0;\n    }\n    else\n    {\n        _4173 = res + 2.0;\n    }\n    float _4183;\n    if (lv == 0)\n    {\n        _4183 = 0.0;\n    }\n    else\n    {\n        _4183 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4173, _4183)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4229;\n    if (res > 64.5)\n    {\n        _4229 = 5.0;\n    }\n    else\n    {\n        _4229 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4244 = clamp(rough, 0.0, 1.0) * (_4229 - 1.0);\n    int _4251 = int(min(floor(_4244), _4229 - 2.0));\n    float _4256 = _4244 - float(_4251);\n    vec3 param = d;\n    vec2 _4260 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4251;\n    vec2 param_4 = _4260;\n    vec3 _4270 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4256 < 0.00200000009499490261077880859375)\n    {\n        return _4270;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4251 + 1;\n    vec2 param_8 = _4260;\n    return mix(_4270, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4256));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4524 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4528 = _4524 > 0.0005000000237487256526947021484375;\n    bool _4535;\n    if (_4528)\n    {\n        _4535 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4535 = _4528;\n    }\n    if (_4535)\n    {\n        float _4541 = rough * rough;\n        float _4572 = 0.60000002384185791015625 * _4541;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4541)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4572, 0.0500000007450580596923828125 + _4572, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4541 * 0.60000002384185791015625)) * _4524;\n    }\n    vec4 _4636;\n    vec4 _4657;\n    vec4 _4671;\n    vec4 _4685;\n    vec4 _4699;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4524;\n        bool _4626;\n        if (_4528)\n        {\n            _4626 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4626 = _4528;\n        }\n        bool run = _4626;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4636 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4636 = fa_mesh_fs_params[47];\n            }\n            origin = _4636.xy;\n            res = _4636.z;\n            wgt = _4636.w;\n            run = _4636.w > 0.0;\n            if (t == 1)\n            {\n                _4657 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4657 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4671 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4671 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4685 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4685 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4699 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4699 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4657;\n                vec4 param_2 = _4671;\n                vec4 param_3 = _4685;\n                vec4 param_4 = _4699;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5468 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5468, _5468) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5468), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5496;\n            if (L.aniso >= 0.0)\n            {\n                _5496 = L.b;\n            }\n            else\n            {\n                _5496 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5496, v), _5496), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5527 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5527.x) + (vec3(L.f90) * _5527.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5597 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5597.x) + _5597.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6465 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6469 = fa_xm_origin(param_1);\n    vec2 _6475 = (uv * _6465) - vec2(0.5);\n    vec2 _6478 = fract(_6475);\n    vec2 _6481 = floor(_6475);\n    vec2 param_2 = _6465;\n    vec2 param_3 = _6469;\n    vec2 param_4 = _6481;\n    vec2 param_5 = _6465;\n    vec2 param_6 = _6469;\n    vec2 param_7 = _6481 + vec2(1.0, 0.0);\n    vec2 param_8 = _6465;\n    vec2 param_9 = _6469;\n    vec2 param_10 = _6481 + vec2(0.0, 1.0);\n    vec2 param_11 = _6465;\n    vec2 param_12 = _6469;\n    vec2 param_13 = _6481 + vec2(1.0);\n    vec3 _6523 = vec3(_6478.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6523), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6523), vec3(_6478.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6542 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6546 = clamp(lod, 0.0, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6561));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6596 = fa_env_brdf(param, param_1);\n    vec3 _6620 = ((vec3(1.0) - clamp((f0 * _6596.x) + (vec3(f90) * _6596.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6620;\n    float _6626 = max(s.thickness, 0.0);\n    bool _6631 = _6626 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6631)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6626);\n    }\n    bool _6656 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6684 = vec4(fa_world_pos, 1.0);\n    float _6689 = dot(fa_mesh_fs_params[28], _6684);\n    vec2 uv0 = vec2(0.5);\n    if (_6689 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6707 = vec2(dot(fa_mesh_fs_params[26], _6684), dot(fa_mesh_fs_params[27], _6684)) / vec2(_6689);\n        float _6715;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6715 = (_6707.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6715 = 0.5 - (_6707.y * 0.5);\n        }\n        uv0 = vec2((_6707.x * 0.5) + 0.5, _6715);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6736 = fa_xm_size(param_2);\n        vec2 _6744 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6736);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6744), 0).w > 0.5)\n        {\n            int _6764 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    vec4 _6816 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6744 + vec2(float(dx), float(dy)), vec2(0.0), _6736 - vec2(1.0))), 0);\n                    if (_6816.w > 0.5)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6620 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6631)\n    {\n        vec4 _6864 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6626), 1.0);\n        float _6869 = dot(fa_mesh_fs_params[28], _6864);\n        uv = vec2(0.5);\n        if (_6869 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6886 = vec2(dot(fa_mesh_fs_params[26], _6864), dot(fa_mesh_fs_params[27], _6864)) / vec2(_6869);\n            float _6894;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6894 = (_6886.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6894 = 0.5 - (_6886.y * 0.5);\n            }\n            uv = vec2((_6886.x * 0.5) + 0.5, _6894);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3370 = int(fa_shadows[25].x + 0.5);\n    float _3380 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3385 = _3370 > 0;\n    bool _3394;\n    if (_3385)\n    {\n        int param = _3370 - 1;\n        _3394 = _3380 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3394 = _3385;\n    }\n    if (_3394)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3400 = _3370 > 1;\n        bool _3407;\n        if (_3400)\n        {\n            _3407 = _3380 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3407 = _3400;\n        }\n        if (_3407)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3413 = _3370 > 2;\n        bool _3420;\n        if (_3413)\n        {\n            _3420 = _3380 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3420 = _3413;\n        }\n        if (_3420)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3426 = _3370 > 3;\n        bool _3433;\n        if (_3426)\n        {\n            _3433 = _3380 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3433 = _3426;\n        }\n        if (_3433)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8239 = ivec2(frag) & ivec2(3);\n    int _8242 = _8239.x;\n    int _8245 = _8239.y;\n    int _8246 = _8245 & 1;\n    int _8259 = _8245 >> 1;\n    return (float((4 * ((2 * ((_8242 & 1) ^ _8246)) + _8246)) + ((2 * ((_8242 >> 1) ^ _8259)) + _8259)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8282 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8282)\n    {\n        vec3 param = c;\n        vec3 _8287 = fa_linear_to_srgb(param);\n        c = _8287;\n    }\n    float _8292 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8297;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8307;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8307 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8307 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8307, 0.0);\n        _8297 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8297 = 0.5;\n    }\n    c = floor((c * _8292) + vec3(_8297)) / vec3(_8292);\n    if (_8282)\n    {\n        vec3 param_2 = c;\n        vec3 _8337 = fa_srgb_to_linear(param_2);\n        c = _8337;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11017 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11017 = -_11017;\n    }\n    vec2 param = fa_uv;\n    vec2 _10154 = fa_retro_uv(param);\n    bool _10161 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10169;\n    if (_10161)\n    {\n        _10169 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10169 = _10161;\n    }\n    vec4 _10170;\n    if (_10169)\n    {\n        _10170 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10170 = fa_mesh_fs_params[0];\n    }\n    vec3 _10182 = normalize(_10170.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11017, fa_world_tangent, _10154, fa_vertex_color, _10182, gl_FrontFacing);\n    Surface _10190 = fa_standard_surface(param_2);\n    vec3 _11048 = _10190.albedo;\n    float _11049 = _10190.alpha;\n    vec3 _11050 = _10190.normal;\n    float _11051 = _10190.metallic;\n    float _11052 = _10190.roughness;\n    float _11053 = _10190.occlusion;\n    vec3 _11054 = _10190.emission;\n    float _11055 = _10190.clearcoat;\n    float _11056 = _10190.clearcoat_roughness;\n    vec3 _11057 = _10190.sheen_color;\n    float _11058 = _10190.sheen_roughness;\n    float _11059 = _10190.anisotropy;\n    float _11060 = _10190.anisotropy_rotation;\n    float _11061 = _10190.specular;\n    float _11062 = _10190.ior;\n    vec3 _11063 = _10190.specular_color;\n    float _11064 = _10190.transmission;\n    float _11065 = _10190.thickness;\n    vec3 _11066 = _10190.attenuation_color;\n    float _11067 = _10190.attenuation_distance;\n    float _11068 = _10190.hair;\n    float _11069 = _10190.hair_shift;\n    float _11070 = _10190.hair_secondary_shift;\n    vec3 _11071 = _10190.hair_secondary_color;\n    float _11072 = _10190.hair_wrap;\n    vec2 _11073 = _10190.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11017, fa_world_tangent, _10154, fa_vertex_color, _10182, gl_FrontFacing);\n    Surface param_4 = _10190;\n    surface(param_3, param_4);\n    _11048 = param_4.albedo;\n    _11049 = param_4.alpha;\n    _11050 = param_4.normal;\n    _11051 = param_4.metallic;\n    _11052 = param_4.roughness;\n    _11053 = param_4.occlusion;\n    _11054 = param_4.emission;\n    _11055 = param_4.clearcoat;\n    _11056 = param_4.clearcoat_roughness;\n    _11057 = param_4.sheen_color;\n    _11058 = param_4.sheen_roughness;\n    _11059 = param_4.anisotropy;\n    _11060 = param_4.anisotropy_rotation;\n    _11061 = param_4.specular;\n    _11062 = param_4.ior;\n    _11063 = param_4.specular_color;\n    _11064 = param_4.transmission;\n    _11065 = param_4.thickness;\n    _11066 = param_4.attenuation_color;\n    _11067 = param_4.attenuation_distance;\n    _11068 = param_4.hair;\n    _11069 = param_4.hair_shift;\n    _11070 = param_4.hair_secondary_shift;\n    _11071 = param_4.hair_secondary_color;\n    _11072 = param_4.hair_wrap;\n    _11073 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11017;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11048 = param_7;\n    _11050 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073);\n        vec3 param_10 = _11017;\n        fa_apply_weather(param_9, param_10);\n        _11048 = param_9.albedo;\n        _11049 = param_9.alpha;\n        _11050 = param_9.normal;\n        _11051 = param_9.metallic;\n        _11052 = param_9.roughness;\n        _11053 = param_9.occlusion;\n        _11054 = param_9.emission;\n        _11055 = param_9.clearcoat;\n        _11056 = param_9.clearcoat_roughness;\n        _11057 = param_9.sheen_color;\n        _11058 = param_9.sheen_roughness;\n        _11059 = param_9.anisotropy;\n        _11060 = param_9.anisotropy_rotation;\n        _11061 = param_9.specular;\n        _11062 = param_9.ior;\n        _11063 = param_9.specular_color;\n        _11064 = param_9.transmission;\n        _11065 = param_9.thickness;\n        _11066 = param_9.attenuation_color;\n        _11067 = param_9.attenuation_distance;\n        _11068 = param_9.hair;\n        _11069 = param_9.hair_shift;\n        _11070 = param_9.hair_secondary_shift;\n        _11071 = param_9.hair_secondary_color;\n        _11072 = param_9.hair_wrap;\n        _11073 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11048;\n    }\n    else\n    {\n        vec3 _10242 = normalize(_11050);\n        float _10249 = clamp(_11051, 0.0, 1.0);\n        float _10253 = clamp(_11052, 0.0500000007450580596923828125, 1.0);\n        float _10257 = _10253 * _10253;\n        float _10261 = _10257 * _10257;\n        float _10266 = max(dot(_10242, _10182), 9.9999997473787516355514526367188e-05);\n        float _10272 = 1.0 - _10249;\n        float _10273 = clamp(_11064, 0.0, 1.0) * _10272;\n        vec3 _10282 = (_11048 * _10272) * (1.0 - _10273);\n        vec3 _10289 = mix(vec3(0.039999999105930328369140625), _11048, vec3(_10249));\n        vec3 f0 = _10289;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11017, fa_world_tangent, _10154, fa_vertex_color, _10182, gl_FrontFacing);\n        Surface param_12 = Surface(_11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073);\n        vec3 param_13 = _10242;\n        vec3 param_14 = _10182;\n        float param_15 = _10249;\n        float param_16 = _10253;\n        vec3 param_17 = _10289;\n        FaLayers _10305 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10242;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10282) * _11053;\n        if (_10305.on)\n        {\n            lit *= _10305.base_scale;\n        }\n        int _10327 = fa_cl_ndir + fa_cl_local;\n        float _10415;\n        for (int ln = 0; ln < _10327; ln++)\n        {\n            int param_19 = ln;\n            int _10340 = fa_cl_light(param_19);\n            int param_20 = _10340;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11017;\n            bool _10353 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10360;\n            if (_10353)\n            {\n                int param_21 = _10340;\n                _10360 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _10360 = _10353;\n            }\n            if (_10360)\n            {\n                int param_22 = _10340;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11017;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10340;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _10379 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10386 = dot(_10242, _10379.direction);\n            float _10387 = max(_10386, 0.0);\n            float _10393 = _10379.attenuation * _10379.shadow;\n            vec3 _10398 = normalize(_10379.direction + _10182);\n            float _10403 = max(dot(_10242, _10398), 0.0);\n            float _10408 = max(dot(_10182, _10398), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10305.on)\n                {\n                    _10415 = _10305.f90;\n                }\n                else\n                {\n                    _10415 = 1.0;\n                }\n                int param_28 = _10340;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10242;\n                vec3 param_31 = _10182;\n                vec3 param_32 = _10282;\n                vec3 param_33 = f0;\n                float param_34 = _10415;\n                float param_35 = _10253;\n                float param_36 = _10266;\n                float param_37 = _10393;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10305.on)\n                {\n                    FaLayers param_38 = _10305;\n                    vec3 param_39 = area;\n                    int param_40 = _10340;\n                    vec3 param_41 = _10242;\n                    vec3 param_42 = _10182;\n                    vec3 param_43 = _10379.direction;\n                    float param_44 = _10266;\n                    float param_45 = _10393;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10305.on)\n                {\n                    FaLayers param_46 = _10305;\n                    vec3 param_47 = _10282;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10242;\n                    vec3 param_50 = _10182;\n                    vec3 param_51 = _10379.direction;\n                    vec3 param_52 = _10398;\n                    float param_53 = _10387;\n                    float param_54 = _10266;\n                    float param_55 = _10403;\n                    float param_56 = _10408;\n                    float param_57 = _10257;\n                    float param_58 = _10261;\n                    int param_59 = _10340;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10393));\n                }\n                else\n                {\n                    float _10517 = ((_10403 * _10403) * (_10261 - 1.0)) + 1.0;\n                    int param_60 = _10340;\n                    lit += (((_10282 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10408, 5.0))) * (((_10261 / ((3.1415927410125732421875 * _10517) * _10517)) * (0.5 / max(mix((2.0 * _10387) * _10266, _10387 + _10266, _10257), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10387))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10387 * _10393));\n                }\n            }\n            if (_10353 && (!fa_light_is_area))\n            {\n                float _10585 = clamp(-_10386, 0.0, 1.0);\n                if (_10585 > 0.0)\n                {\n                    int param_61 = _10340;\n                    lit += (((_10282 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10393 * _10585) * pow(clamp(dot(_10182, -_10379.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10305;\n        vec3 param_63 = _10242;\n        vec3 param_64 = _10182;\n        vec3 param_65 = f0;\n        float param_66 = _10253;\n        float param_67 = _11053;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10273 > 0.0)\n        {\n            float _10646;\n            if (_10305.on)\n            {\n                _10646 = _10305.f90;\n            }\n            else\n            {\n                _10646 = 1.0;\n            }\n            float _10654;\n            if (_10305.on)\n            {\n                _10654 = _10305.base_scale;\n            }\n            else\n            {\n                _10654 = 1.0;\n            }\n            Surface param_68 = Surface(_11048, _11049, _11050, _11051, _11052, _11053, _11054, _11055, _11056, _11057, _11058, _11059, _11060, _11061, _11062, _11063, _11064, _11065, _11066, _11067, _11068, _11069, _11070, _11071, _11072, _11073);\n            vec3 param_69 = _10242;\n            vec3 param_70 = _10182;\n            float param_71 = _10253;\n            vec3 param_72 = f0;\n            float param_73 = _10646;\n            float param_74 = _10654;\n            float param_75 = _10273;\n            float param_76 = fa_tr_blend;\n            vec3 _10678 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10678;\n        }\n        result = lit;\n    }\n    vec3 _10685 = result;\n    vec3 _10686 = _10685 + _11054;\n    result = _10686;\n    vec3 param_77 = _10686;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10695 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10702;\n    if (!_10695)\n    {\n        _10702 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10702 = _10695;\n    }\n    if (_10702)\n    {\n        bool _10718;\n        if (_10161)\n        {\n            _10718 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10718 = _10161;\n        }\n        vec4 _10719;\n        if (_10718)\n        {\n            _10719 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10719 = fa_mesh_fs_params[0];\n        }\n        vec3 _10729 = fa_world_pos - _10719.xyz;\n        float _10735 = dot(_10729, fa_mesh_fs_params[9].xyz);\n        bool _10739 = fa_mesh_fs_params[9].w > 0.5;\n        float _10740;\n        if (_10739)\n        {\n            _10740 = _10735;\n        }\n        else\n        {\n            _10740 = length(_10729);\n        }\n        float _10752 = _10740 - fa_mesh_fs_params[8].x;\n        if (_10752 > 0.0)\n        {\n            float _10761 = fa_mesh_fs_params[7].w * _10752;\n            float tau = _10761 * _10761;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10777;\n                if (_10739)\n                {\n                    _10777 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10735);\n                }\n                else\n                {\n                    bool _10797;\n                    if (_10161)\n                    {\n                        _10797 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10797 = _10161;\n                    }\n                    vec4 _10798;\n                    if (_10797)\n                    {\n                        _10798 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10798 = fa_mesh_fs_params[0];\n                    }\n                    _10777 = _10798.y;\n                }\n                float _10817 = mix(_10777, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10740, 0.0, 1.0));\n                float _10821 = fa_world_pos.y - _10817;\n                float _10826 = _10817 - fa_mesh_fs_params[8].z;\n                float _10831 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10834 = _10826 <= 0.0;\n                bool _10835 = !_10834;\n                bool _10841;\n                if (_10835)\n                {\n                    _10841 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10841 = _10834;\n                }\n                float _10842;\n                if (_10841)\n                {\n                    _10842 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10842 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10826, 80.0));\n                }\n                bool _10869;\n                if (_10835)\n                {\n                    _10869 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10869 = _10834;\n                }\n                float _10870;\n                if (_10869)\n                {\n                    _10870 = fa_mesh_fs_params[8].y * _10826;\n                }\n                else\n                {\n                    _10870 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10826, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10895 = _10831 <= 0.0;\n                bool _10902;\n                if (!_10895)\n                {\n                    _10902 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10902 = _10895;\n                }\n                float _10903;\n                if (_10902)\n                {\n                    _10903 = fa_mesh_fs_params[8].y * _10831;\n                }\n                else\n                {\n                    _10903 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10831, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10930;\n                if (abs(_10821) < 0.001000000047497451305389404296875)\n                {\n                    _10930 = _10842;\n                }\n                else\n                {\n                    _10930 = (_10903 - _10870) / _10821;\n                }\n                tau += (_10752 * max(_10930, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10740 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10983 = 1.0 - fa_tr_blend;\n        result /= vec3(_10983);\n        _11049 *= _10983;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11000 = fa_retro_depth(param_79);\n        result = _11000;\n    }\n    fa_frag_color = vec4(result, _11049);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_57",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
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
            "inst_name": "_373",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2411",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _381 = int(fa_skin[0].y);\n    return (_381 == (-2)) ? fa_anim_header : _381;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _391 = fa_morph_header();\n    if (_391 < 0)\n    {\n        return;\n    }\n    int param = _391;\n    vec4 _400 = fa_pal_texel(param);\n    int _406 = min(int(_400.x), 64);\n    int _410 = int(_400.y);\n    int _415 = max(int(_400.z), 1);\n    int _419 = int(_400.w);\n    int _422 = _419 & 1;\n    int _423 = 1 + _422;\n    int _427 = _423 + ((_419 >> 1) & 1);\n    if (gl_VertexID >= _410)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _466;\n    for (int i = 0; i < _406; i++)\n    {\n        int param_1 = (_391 + 1) + (i >> 1);\n        vec4 _461 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _466 = _461.xy;\n        }\n        else\n        {\n            _466 = _461.zw;\n        }\n        int _484 = ((int(_466.x) * _410) + gl_VertexID) * _427;\n        int param_2 = _484;\n        int param_3 = _415;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _466.y);\n        if (shading)\n        {\n            if (_422 != 0)\n            {\n                int param_4 = _484 + 1;\n                int param_5 = _415;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _466.y);\n            }\n            if ((_419 & 2) != 0)\n            {\n                int param_6 = _484 + _423;\n                int param_7 = _415;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _466.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _543 = tangent;\n    vec3 _545 = _543.xyz + dt;\n    tangent.x = _545.x;\n    tangent.y = _545.y;\n    tangent.z = _545.z;\n    bool _559;\n    if (shading)\n    {\n        _559 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _559 = shading;\n    }\n    if (_559)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_419 & 2) != 0)\n        {\n            vec4 _575 = tangent;\n            vec4 _577 = tangent;\n            vec4 _582 = tangent;\n            vec3 _584 = _582.xyz * inversesqrt(max(dot(_575.xyz, _577.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _584.x;\n            tangent.y = _584.y;\n            tangent.z = _584.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _265 = cross(model[1].xyz, model[2].xyz);\n    float _268 = (dot(model[0].xyz, _265) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_265 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _268, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _268), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _169 = fa_mesh_vs_params[20].x > 0.5;\n    int _170;\n    if (_169)\n    {\n        _170 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _170 = gl_InstanceID;\n    }\n    bool _186 = fa_vs_points.data[_170].pos.w < 0.5;\n    bool _210;\n    if (!_186)\n    {\n        int _198;\n        if (_169)\n        {\n            _198 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _198 = gl_InstanceID;\n        }\n        _210 = fa_vs_extra.data[_198].pos.w < (-1.0);\n    }\n    else\n    {\n        _210 = _186;\n    }\n    if (_210)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_170].pos.xyz;\n    int _227;\n    if (_169)\n    {\n        _227 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _227 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_227].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _105;\n    if (_97)\n    {\n        _105 = p.w > 0.0;\n    }\n    else\n    {\n        _105 = _97;\n    }\n    if (_105)\n    {\n        vec2 _119 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _120 = p;\n        float _123 = p.w;\n        float _134 = p.w;\n        vec2 _135 = (floor(((_120.xy / vec2(_123)) * _119) + vec2(0.5)) / _119) * _134;\n        p.x = _135.x;\n        p.y = _135.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _147;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _147 = uv * p.w;\n    }\n    else\n    {\n        _147 = uv;\n    }\n    return _147;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _616 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _731 = _616.uv;\n    VertexData param_6 = _616;\n    vertex(param_6);\n    _731 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _647 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _647;\n    vec4 param_7 = _647;\n    vec4 _650 = fa_retro_snap(param_7);\n    clip = _650;\n    vec2 param_8 = _731;\n    vec4 param_9 = _650;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_skin[0].w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_89",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_378",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_692",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2411",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _355 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _355) & 65535u);\n    return float((weights[i >> 1] >> _355) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _402 = int(fa_skin[1].x);\n    if (_402 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _419 = uintBitsToFloat(weights[i]);\n            int _432 = base + ((int(joints[i]) + ((_419 < 0.0) ? 256 : 0)) * 3);\n            float _435 = abs(_419);\n            int param = _432;\n            r0 += (fa_pal_texel(param) * _435);\n            int param_1 = _432 + 1;\n            r1 += (fa_pal_texel(param_1) * _435);\n            int param_2 = _432 + 2;\n            r2 += (fa_pal_texel(param_2) * _435);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _402)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _487 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_487 == 0.0)\n            {\n                break;\n            }\n            int _498 = base + (param_6 * 3);\n            total += _487;\n            int param_7 = _498;\n            r0 += (fa_pal_texel(param_7) * _487);\n            int param_8 = _498 + 1;\n            r1 += (fa_pal_texel(param_8) * _487);\n            int param_9 = _498 + 2;\n            r2 += (fa_pal_texel(param_9) * _487);\n        }\n        if ((_402 < 8) && (total > 0.0))\n        {\n            vec4 _536 = vec4(total);\n            r0 /= _536;\n            r1 /= _536;\n            r2 /= _536;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _254 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _254) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_254 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _158 = fa_mesh_vs_params[20].x > 0.5;\n    int _159;\n    if (_158)\n    {\n        _159 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _159 = gl_InstanceID;\n    }\n    bool _175 = fa_vs_points.data[_159].pos.w < 0.5;\n    bool _199;\n    if (!_175)\n    {\n        int _187;\n        if (_158)\n        {\n            _187 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _187 = gl_InstanceID;\n        }\n        _199 = fa_vs_extra.data[_187].pos.w < (-1.0);\n    }\n    else\n    {\n        _199 = _175;\n    }\n    if (_199)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_159].pos.xyz;\n    int _216;\n    if (_158)\n    {\n        _216 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _216 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_216].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _94;\n    if (_86)\n    {\n        _94 = p.w > 0.0;\n    }\n    else\n    {\n        _94 = _86;\n    }\n    if (_94)\n    {\n        vec2 _108 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _109 = p;\n        float _112 = p.w;\n        float _123 = p.w;\n        vec2 _124 = (floor(((_109.xy / vec2(_112)) * _108) + vec2(0.5)) / _108) * _123;\n        p.x = _124.x;\n        p.y = _124.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _136;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _136 = uv * p.w;\n    }\n    else\n    {\n        _136 = uv;\n    }\n    return _136;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _610 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _720 = _610.uv;\n    VertexData param_6 = _610;\n    vertex(param_6);\n    _720 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _641 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _641;\n    vec4 param_7 = _641;\n    vec4 _644 = fa_retro_snap(param_7);\n    clip = _644;\n    vec2 param_8 = _720;\n    vec4 param_9 = _644;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _676 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _676;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_79",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_389",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_662",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2411",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _641 = int(fa_skin[0].y);\n    return (_641 == (-2)) ? fa_anim_header : _641;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _651 = fa_morph_header();\n    if (_651 < 0)\n    {\n        return;\n    }\n    int param = _651;\n    vec4 _660 = fa_pal_texel(param);\n    int _666 = min(int(_660.x), 64);\n    int _670 = int(_660.y);\n    int _675 = max(int(_660.z), 1);\n    int _679 = int(_660.w);\n    int _682 = _679 & 1;\n    int _683 = 1 + _682;\n    int _687 = _683 + ((_679 >> 1) & 1);\n    if (gl_VertexID >= _670)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _726;\n    for (int i = 0; i < _666; i++)\n    {\n        int param_1 = (_651 + 1) + (i >> 1);\n        vec4 _721 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _726 = _721.xy;\n        }\n        else\n        {\n            _726 = _721.zw;\n        }\n        int _744 = ((int(_726.x) * _670) + gl_VertexID) * _687;\n        int param_2 = _744;\n        int param_3 = _675;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _726.y);\n        if (shading)\n        {\n            if (_682 != 0)\n            {\n                int param_4 = _744 + 1;\n                int param_5 = _675;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _726.y);\n            }\n            if ((_679 & 2) != 0)\n            {\n                int param_6 = _744 + _683;\n                int param_7 = _675;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _726.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _803 = tangent;\n    vec3 _805 = _803.xyz + dt;\n    tangent.x = _805.x;\n    tangent.y = _805.y;\n    tangent.z = _805.z;\n    bool _819;\n    if (shading)\n    {\n        _819 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _819 = shading;\n    }\n    if (_819)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_679 & 2) != 0)\n        {\n            vec4 _835 = tangent;\n            vec4 _837 = tangent;\n            vec4 _842 = tangent;\n            vec3 _844 = _842.xyz * inversesqrt(max(dot(_835.xyz, _837.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _844.x;\n            tangent.y = _844.y;\n            tangent.z = _844.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _381 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _381) & 65535u);\n    return float((weights[i >> 1] >> _381) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _428 = int(fa_skin[1].x);\n    if (_428 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _445 = uintBitsToFloat(weights[i]);\n            int _458 = base + ((int(joints[i]) + ((_445 < 0.0) ? 256 : 0)) * 3);\n            float _461 = abs(_445);\n            int param = _458;\n            r0 += (fa_pal_texel(param) * _461);\n            int param_1 = _458 + 1;\n            r1 += (fa_pal_texel(param_1) * _461);\n            int param_2 = _458 + 2;\n            r2 += (fa_pal_texel(param_2) * _461);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _428)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _513 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_513 == 0.0)\n            {\n                break;\n            }\n            int _524 = base + (param_6 * 3);\n            total += _513;\n            int param_7 = _524;\n            r0 += (fa_pal_texel(param_7) * _513);\n            int param_8 = _524 + 1;\n            r1 += (fa_pal_texel(param_8) * _513);\n            int param_9 = _524 + 2;\n            r2 += (fa_pal_texel(param_9) * _513);\n        }\n        if ((_428 < 8) && (total > 0.0))\n        {\n            vec4 _562 = vec4(total);\n            r0 /= _562;\n            r1 /= _562;\n            r2 /= _562;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _184 = fa_mesh_vs_params[20].x > 0.5;\n    int _185;\n    if (_184)\n    {\n        _185 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _185 = gl_InstanceID;\n    }\n    bool _201 = fa_vs_points.data[_185].pos.w < 0.5;\n    bool _225;\n    if (!_201)\n    {\n        int _213;\n        if (_184)\n        {\n            _213 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _213 = gl_InstanceID;\n        }\n        _225 = fa_vs_extra.data[_213].pos.w < (-1.0);\n    }\n    else\n    {\n        _225 = _201;\n    }\n    if (_225)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_185].pos.xyz;\n    int _242;\n    if (_184)\n    {\n        _242 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _242 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_242].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _120;\n    if (_112)\n    {\n        _120 = p.w > 0.0;\n    }\n    else\n    {\n        _120 = _112;\n    }\n    if (_120)\n    {\n        vec2 _134 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _135 = p;\n        float _138 = p.w;\n        float _149 = p.w;\n        vec2 _150 = (floor(((_135.xy / vec2(_138)) * _134) + vec2(0.5)) / _134) * _149;\n        p.x = _150.x;\n        p.y = _150.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _162;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _162 = uv * p.w;\n    }\n    else\n    {\n        _162 = uv;\n    }\n    return _162;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _876 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1001 = _876.uv;\n    VertexData param_6 = _876;\n    vertex(param_6);\n    _1001 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _907 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _907;\n    vec4 param_7 = _907;\n    vec4 _910 = fa_retro_snap(param_7);\n    clip = _910;\n    vec2 param_8 = _1001;\n    vec4 param_9 = _910;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_skin[0].w);\n    mat4 _963 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _963;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_105",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_415",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_949",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_714",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
            "inst_name": "_2411",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _254 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _254, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _254), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _155 = fa_mesh_vs_params[20].x > 0.5;\n    int _157;\n    if (_155)\n    {\n        _157 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _157 = gl_InstanceID;\n    }\n    bool _172 = fa_vs_points.data[_157].pos.w < 0.5;\n    bool _196;\n    if (!_172)\n    {\n        int _184;\n        if (_155)\n        {\n            _184 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _184 = gl_InstanceID;\n        }\n        _196 = fa_vs_extra.data[_184].pos.w < (-1.0);\n    }\n    else\n    {\n        _196 = _172;\n    }\n    if (_196)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_157].pos.xyz;\n    int _213;\n    if (_155)\n    {\n        _213 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _213 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_213].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _85;\n    if (_77)\n    {\n        _85 = p.w > 0.0;\n    }\n    else\n    {\n        _85 = _77;\n    }\n    if (_85)\n    {\n        vec2 _99 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _100 = p;\n        float _103 = p.w;\n        float _114 = p.w;\n        vec2 _115 = (floor(((_100.xy / vec2(_103)) * _99) + vec2(0.5)) / _99) * _114;\n        p.x = _115.x;\n        p.y = _115.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _127;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _127 = uv * p.w;\n    }\n    else\n    {\n        _127 = uv;\n    }\n    return _127;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _333;\n    if (has_prev)\n    {\n        _333 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _333 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _348 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _555 = _348.uv;\n    VertexData param_6 = _348;\n    vertex(param_6);\n    _555 = param_6.uv;\n    mat4 _356 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _363 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _382 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _363;\n    vec4 clip = _382;\n    vec4 param_7 = _382;\n    vec4 _388 = fa_retro_snap(param_7);\n    clip = _388;\n    vec2 param_8 = _555;\n    vec4 param_9 = _388;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_356 * _363).z;\n    fa_pre_r0 = vec3(_356[0].x, _356[1].x, _356[2].x);\n    fa_pre_r1 = vec3(_356[0].y, _356[1].y, _356[2].y);\n    fa_pre_r2 = vec3(_356[0].z, _356[1].z, _356[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_333)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _363).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = false;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _222;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _222 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _222 = uv;\n    }\n    return _222;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _200 = fa_linear_to_srgb(param);\n        c = _200;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _209 = fa_srgb_to_linear(param_1);\n            c = _209;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _275 = fa_tex_fix(param_2, param_3);\n    vec4 _990 = base_t;\n    _990.x = _275.x;\n    _990.y = _275.y;\n    _990.z = _275.z;\n    base_t = _990;\n    vec4 _290 = (_990 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _933 = i.world_normal;\n    vec2 _956 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _328 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_328 * 2.0) - vec3(1.0);\n        bool _336 = fa_mesh_fs_params[57].w > 0.5;\n        bool _343;\n        if (_336)\n        {\n            _343 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _343 = _336;\n        }\n        if (_343)\n        {\n            _956 = m.xy;\n        }\n        else\n        {\n            vec3 _352 = m;\n            vec2 _354 = _352.xy * fa_mesh_fs_params[6].x;\n            vec3 _998 = _352;\n            _998.x = _354.x;\n            _998.y = _354.y;\n            m = _998;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _998;\n            _933 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _385 = fa_tex_fix(param_12, param_13);\n    vec4 _1001 = mrt;\n    _1001.x = _385.x;\n    _1001.y = _385.y;\n    _1001.z = _385.z;\n    mrt = _1001;\n    vec4 _417 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _417.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _429 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _461 = fa_tex_fix(param_20, param_21);\n    float _938 = fa_mesh_fs_params[20].x;\n    float _939 = fa_mesh_fs_params[20].y;\n    float _942 = fa_mesh_fs_params[20].z;\n    float _941 = fa_mesh_fs_params[21].w;\n    float _944 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _938 *= _429.y;\n            _939 *= _429.z;\n            _941 *= _417.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _942 *= mrt.x;\n            _944 *= mrt.w;\n        }\n    }\n    return Surface(_290.xyz, _290.w, _933, clamp(fa_mesh_fs_params[5].x * _385.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _385.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_429.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _461), _938, _939, fa_mesh_fs_params[21].xyz, _941, _942, fa_mesh_fs_params[20].w, _944, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _956);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _804 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _804 = -_804;\n    }\n    vec2 param = fa_uv;\n    vec2 _631 = fa_retro_uv(param);\n    bool _639 = fa_mesh_fs_params[65].x > 0.0;\n    bool _647;\n    if (_639)\n    {\n        _647 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _647 = _639;\n    }\n    vec4 _648;\n    if (_647)\n    {\n        _648 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _648 = fa_mesh_fs_params[0];\n    }\n    vec3 _661 = normalize(_648.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _804, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _804, fa_world_tangent, _631, fa_vertex_color, _661, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _676 = normalize(param_3.normal);\n    vec3 _691 = normalize(vec3(dot(fa_pre_r0, _676), dot(fa_pre_r1, _676), dot(fa_pre_r2, _676)));\n    float _703 = _691.z;\n    vec2 e = _691.xy / vec2((abs(_691.x) + abs(_691.y)) + abs(_703));\n    if (_703 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _746 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _753;\n    if (_746)\n    {\n        _753 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _753 = _746;\n    }\n    if (_753)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_69",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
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
            "inst_name": "_329",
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
            "inst_name": "_510",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _395 = int(fa_skin[0].y);\n    return (_395 == (-2)) ? fa_anim_header : _395;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _405 = fa_morph_header();\n    if (_405 < 0)\n    {\n        return;\n    }\n    int param = _405;\n    vec4 _414 = fa_pal_texel(param);\n    int _420 = min(int(_414.x), 64);\n    int _424 = int(_414.y);\n    int _429 = max(int(_414.z), 1);\n    int _433 = int(_414.w);\n    int _436 = _433 & 1;\n    int _437 = 1 + _436;\n    int _441 = _437 + ((_433 >> 1) & 1);\n    if (gl_VertexID >= _424)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _480;\n    for (int i = 0; i < _420; i++)\n    {\n        int param_1 = (_405 + 1) + (i >> 1);\n        vec4 _475 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _480 = _475.xy;\n        }\n        else\n        {\n            _480 = _475.zw;\n        }\n        int _498 = ((int(_480.x) * _424) + gl_VertexID) * _441;\n        int param_2 = _498;\n        int param_3 = _429;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _480.y);\n        if (shading)\n        {\n            if (_436 != 0)\n            {\n                int param_4 = _498 + 1;\n                int param_5 = _429;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _480.y);\n            }\n            if ((_433 & 2) != 0)\n            {\n                int param_6 = _498 + _437;\n                int param_7 = _429;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _480.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _557 = tangent;\n    vec3 _559 = _557.xyz + dt;\n    tangent.x = _559.x;\n    tangent.y = _559.y;\n    tangent.z = _559.z;\n    bool _573;\n    if (shading)\n    {\n        _573 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _573 = shading;\n    }\n    if (_573)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_433 & 2) != 0)\n        {\n            vec4 _589 = tangent;\n            vec4 _591 = tangent;\n            vec4 _596 = tangent;\n            vec3 _598 = _596.xyz * inversesqrt(max(dot(_589.xyz, _591.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _598.x;\n            tangent.y = _598.y;\n            tangent.z = _598.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _280 = cross(model[1].xyz, model[2].xyz);\n    float _283 = (dot(model[0].xyz, _280) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_280 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _283, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _283), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _185 = fa_mesh_vs_params[20].x > 0.5;\n    int _186;\n    if (_185)\n    {\n        _186 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _186 = gl_InstanceID;\n    }\n    bool _201 = fa_vs_points.data[_186].pos.w < 0.5;\n    bool _225;\n    if (!_201)\n    {\n        int _213;\n        if (_185)\n        {\n            _213 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _213 = gl_InstanceID;\n        }\n        _225 = fa_vs_extra.data[_213].pos.w < (-1.0);\n    }\n    else\n    {\n        _225 = _201;\n    }\n    if (_225)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_186].pos.xyz;\n    int _242;\n    if (_185)\n    {\n        _242 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _242 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_242].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _115;\n    if (_107)\n    {\n        _115 = p.w > 0.0;\n    }\n    else\n    {\n        _115 = _107;\n    }\n    if (_115)\n    {\n        vec2 _129 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _130 = p;\n        float _133 = p.w;\n        float _144 = p.w;\n        vec2 _145 = (floor(((_130.xy / vec2(_133)) * _129) + vec2(0.5)) / _129) * _144;\n        p.x = _145.x;\n        p.y = _145.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _157;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _157 = uv * p.w;\n    }\n    else\n    {\n        _157 = uv;\n    }\n    return _157;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _627;\n    if (has_prev)\n    {\n        _627 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _627 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _642 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _867 = _642.uv;\n    VertexData param_6 = _642;\n    vertex(param_6);\n    _867 = param_6.uv;\n    mat4 _650 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _657 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _676 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _657;\n    vec4 clip = _676;\n    vec4 param_7 = _676;\n    vec4 _682 = fa_retro_snap(param_7);\n    clip = _682;\n    vec2 param_8 = _867;\n    vec4 param_9 = _682;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_650 * _657).z;\n    fa_pre_r0 = vec3(_650[0].x, _650[1].x, _650[2].x);\n    fa_pre_r1 = vec3(_650[0].y, _650[1].y, _650[2].y);\n    fa_pre_r2 = vec3(_650[0].z, _650[1].z, _650[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_627)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _657).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_skin[0].w);\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_100",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_392",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_623",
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
            "inst_name": "_827",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _370 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _370) & 65535u);\n    return float((weights[i >> 1] >> _370) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _416 = int(fa_skin[1].x);\n    if (_416 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _433 = uintBitsToFloat(weights[i]);\n            int _446 = base + ((int(joints[i]) + ((_433 < 0.0) ? 256 : 0)) * 3);\n            float _449 = abs(_433);\n            int param = _446;\n            r0 += (fa_pal_texel(param) * _449);\n            int param_1 = _446 + 1;\n            r1 += (fa_pal_texel(param_1) * _449);\n            int param_2 = _446 + 2;\n            r2 += (fa_pal_texel(param_2) * _449);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _416)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _501 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_501 == 0.0)\n            {\n                break;\n            }\n            int _512 = base + (param_6 * 3);\n            total += _501;\n            int param_7 = _512;\n            r0 += (fa_pal_texel(param_7) * _501);\n            int param_8 = _512 + 1;\n            r1 += (fa_pal_texel(param_8) * _501);\n            int param_9 = _512 + 2;\n            r2 += (fa_pal_texel(param_9) * _501);\n        }\n        if ((_416 < 8) && (total > 0.0))\n        {\n            vec4 _550 = vec4(total);\n            r0 /= _550;\n            r1 /= _550;\n            r2 /= _550;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _273 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _273, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _273), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _175 = fa_mesh_vs_params[20].x > 0.5;\n    int _176;\n    if (_175)\n    {\n        _176 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _176 = gl_InstanceID;\n    }\n    bool _191 = fa_vs_points.data[_176].pos.w < 0.5;\n    bool _215;\n    if (!_191)\n    {\n        int _203;\n        if (_175)\n        {\n            _203 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _203 = gl_InstanceID;\n        }\n        _215 = fa_vs_extra.data[_203].pos.w < (-1.0);\n    }\n    else\n    {\n        _215 = _191;\n    }\n    if (_215)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_176].pos.xyz;\n    int _232;\n    if (_175)\n    {\n        _232 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _232 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_232].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _105;\n    if (_97)\n    {\n        _105 = p.w > 0.0;\n    }\n    else\n    {\n        _105 = _97;\n    }\n    if (_105)\n    {\n        vec2 _119 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _120 = p;\n        float _123 = p.w;\n        float _134 = p.w;\n        vec2 _135 = (floor(((_120.xy / vec2(_123)) * _119) + vec2(0.5)) / _119) * _134;\n        p.x = _135.x;\n        p.y = _135.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _147;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _147 = uv * p.w;\n    }\n    else\n    {\n        _147 = uv;\n    }\n    return _147;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _621;\n    if (has_prev)\n    {\n        _621 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _621 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _636 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _852 = _636.uv;\n    VertexData param_6 = _636;\n    vertex(param_6);\n    _852 = param_6.uv;\n    mat4 _644 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _651 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _670 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _651;\n    vec4 clip = _670;\n    vec4 param_7 = _670;\n    vec4 _676 = fa_retro_snap(param_7);\n    clip = _676;\n    vec2 param_8 = _852;\n    vec4 param_9 = _676;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_644 * _651).z;\n    fa_pre_r0 = vec3(_644[0].x, _644[1].x, _644[2].x);\n    fa_pre_r1 = vec3(_644[0].y, _644[1].y, _644[2].y);\n    fa_pre_r2 = vec3(_644[0].z, _644[1].z, _644[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_621)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _651).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _807 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _807;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = false;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_91",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_404",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_617",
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
            "inst_name": "_793",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 8) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _654 = int(fa_skin[0].y);\n    return (_654 == (-2)) ? fa_anim_header : _654;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _664 = fa_morph_header();\n    if (_664 < 0)\n    {\n        return;\n    }\n    int param = _664;\n    vec4 _673 = fa_pal_texel(param);\n    int _679 = min(int(_673.x), 64);\n    int _683 = int(_673.y);\n    int _688 = max(int(_673.z), 1);\n    int _692 = int(_673.w);\n    int _695 = _692 & 1;\n    int _696 = 1 + _695;\n    int _700 = _696 + ((_692 >> 1) & 1);\n    if (gl_VertexID >= _683)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _739;\n    for (int i = 0; i < _679; i++)\n    {\n        int param_1 = (_664 + 1) + (i >> 1);\n        vec4 _734 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _739 = _734.xy;\n        }\n        else\n        {\n            _739 = _734.zw;\n        }\n        int _757 = ((int(_739.x) * _683) + gl_VertexID) * _700;\n        int param_2 = _757;\n        int param_3 = _688;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _739.y);\n        if (shading)\n        {\n            if (_695 != 0)\n            {\n                int param_4 = _757 + 1;\n                int param_5 = _688;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _739.y);\n            }\n            if ((_692 & 2) != 0)\n            {\n                int param_6 = _757 + _696;\n                int param_7 = _688;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _739.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _816 = tangent;\n    vec3 _818 = _816.xyz + dt;\n    tangent.x = _818.x;\n    tangent.y = _818.y;\n    tangent.z = _818.z;\n    bool _832;\n    if (shading)\n    {\n        _832 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _832 = shading;\n    }\n    if (_832)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_692 & 2) != 0)\n        {\n            vec4 _848 = tangent;\n            vec4 _850 = tangent;\n            vec4 _855 = tangent;\n            vec3 _857 = _855.xyz * inversesqrt(max(dot(_848.xyz, _850.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _857.x;\n            tangent.y = _857.y;\n            tangent.z = _857.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _526 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_526 == 0.0)\n            {\n                break;\n            }\n            int _537 = base + (param_6 * 3);\n            total += _526;\n            int param_7 = _537;\n            r0 += (fa_pal_texel(param_7) * _526);\n            int param_8 = _537 + 1;\n            r1 += (fa_pal_texel(param_8) * _526);\n            int param_9 = _537 + 2;\n            r2 += (fa_pal_texel(param_9) * _526);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _575 = vec4(total);\n            r0 /= _575;\n            r1 /= _575;\n            r2 /= _575;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _295 = cross(model[1].xyz, model[2].xyz);\n    float _298 = (dot(model[0].xyz, _295) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_295 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _298, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _298), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _200 = fa_mesh_vs_params[20].x > 0.5;\n    int _201;\n    if (_200)\n    {\n        _201 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _201 = gl_InstanceID;\n    }\n    bool _216 = fa_vs_points.data[_201].pos.w < 0.5;\n    bool _240;\n    if (!_216)\n    {\n        int _228;\n        if (_200)\n        {\n            _228 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _228 = gl_InstanceID;\n        }\n        _240 = fa_vs_extra.data[_228].pos.w < (-1.0);\n    }\n    else\n    {\n        _240 = _216;\n    }\n    if (_240)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_201].pos.xyz;\n    int _257;\n    if (_200)\n    {\n        _257 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _257 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_257].tint;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _122 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_122)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _122;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_prev_model()\n{\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _886;\n    if (has_prev)\n    {\n        _886 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _886 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _901 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1132 = _901.uv;\n    VertexData param_6 = _901;\n    vertex(param_6);\n    _1132 = param_6.uv;\n    mat4 _909 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _916 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _935 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _916;\n    vec4 clip = _935;\n    vec4 param_7 = _935;\n    vec4 _941 = fa_retro_snap(param_7);\n    clip = _941;\n    vec2 param_8 = _1132;\n    vec4 param_9 = _941;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_909 * _916).z;\n    fa_pre_r0 = vec3(_909[0].x, _909[1].x, _909[2].x);\n    fa_pre_r1 = vec3(_909[0].y, _909[1].y, _909[2].y);\n    fa_pre_r2 = vec3(_909[0].z, _909[1].z, _909[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_886)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _916).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_skin[0].w);\n    mat4 _1092 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _1092;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = false;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 10,
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_weights"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_429",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_882",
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
            "inst_name": "_1078",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 66,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_inst_base[4];\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _55 = fa_mesh_vs_params[20].x > 0.5;\n    int _57;\n    if (_55)\n    {\n        _57 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _57 = gl_InstanceID;\n    }\n    bool _75 = fa_vs_points.data[_57].pos.w < 0.5;\n    bool _99;\n    if (!_75)\n    {\n        int _87;\n        if (_55)\n        {\n            _87 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _87 = gl_InstanceID;\n        }\n        _99 = fa_vs_extra.data[_87].pos.w < (-1.0);\n    }\n    else\n    {\n        _99 = _75;\n    }\n    if (_99)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_57].pos.xyz;\n    int _116;\n    if (_55)\n    {\n        _116 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _116 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_116].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_46",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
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
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _304 = int(fa_skin[0].y);\n    return (_304 == (-2)) ? fa_anim_header : _304;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _314 = fa_morph_header();\n    if (_314 < 0)\n    {\n        return;\n    }\n    int param = _314;\n    vec4 _323 = fa_pal_texel(param);\n    int _329 = min(int(_323.x), 64);\n    int _333 = int(_323.y);\n    int _338 = max(int(_323.z), 1);\n    int _342 = int(_323.w);\n    int _345 = _342 & 1;\n    int _346 = 1 + _345;\n    int _350 = _346 + ((_342 >> 1) & 1);\n    if (gl_VertexID >= _333)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _389;\n    for (int i = 0; i < _329; i++)\n    {\n        int param_1 = (_314 + 1) + (i >> 1);\n        vec4 _384 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _389 = _384.xy;\n        }\n        else\n        {\n            _389 = _384.zw;\n        }\n        int _407 = ((int(_389.x) * _333) + gl_VertexID) * _350;\n        int param_2 = _407;\n        int param_3 = _338;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _389.y);\n        if (shading)\n        {\n            if (_345 != 0)\n            {\n                int param_4 = _407 + 1;\n                int param_5 = _338;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _389.y);\n            }\n            if ((_342 & 2) != 0)\n            {\n                int param_6 = _407 + _346;\n                int param_7 = _338;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _389.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _466 = tangent;\n    vec3 _468 = _466.xyz + dt;\n    tangent.x = _468.x;\n    tangent.y = _468.y;\n    tangent.z = _468.z;\n    bool _482;\n    if (shading)\n    {\n        _482 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _482 = shading;\n    }\n    if (_482)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_342 & 2) != 0)\n        {\n            vec4 _498 = tangent;\n            vec4 _500 = tangent;\n            vec4 _505 = tangent;\n            vec3 _507 = _505.xyz * inversesqrt(max(dot(_498.xyz, _500.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _507.x;\n            tangent.y = _507.y;\n            tangent.z = _507.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _184 = cross(model[1].xyz, model[2].xyz);\n    float _188 = (dot(model[0].xyz, _184) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_184 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _188, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _188), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _86 = fa_mesh_vs_params[20].x > 0.5;\n    int _87;\n    if (_86)\n    {\n        _87 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _87 = gl_InstanceID;\n    }\n    bool _105 = fa_vs_points.data[_87].pos.w < 0.5;\n    bool _129;\n    if (!_105)\n    {\n        int _117;\n        if (_86)\n        {\n            _117 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _117 = gl_InstanceID;\n        }\n        _129 = fa_vs_extra.data[_117].pos.w < (-1.0);\n    }\n    else\n    {\n        _129 = _105;\n    }\n    if (_129)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_87].pos.xyz;\n    int _146;\n    if (_86)\n    {\n        _146 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _146 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_146].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_skin[0].w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]);\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_78",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_301",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_532",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _278 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _278) & 65535u);\n    return float((weights[i >> 1] >> _278) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _325 = int(fa_skin[1].x);\n    if (_325 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _342 = uintBitsToFloat(weights[i]);\n            int _355 = base + ((int(joints[i]) + ((_342 < 0.0) ? 256 : 0)) * 3);\n            float _358 = abs(_342);\n            int param = _355;\n            r0 += (fa_pal_texel(param) * _358);\n            int param_1 = _355 + 1;\n            r1 += (fa_pal_texel(param_1) * _358);\n            int param_2 = _355 + 2;\n            r2 += (fa_pal_texel(param_2) * _358);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _325)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _410 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_410 == 0.0)\n            {\n                break;\n            }\n            int _421 = base + (param_6 * 3);\n            total += _410;\n            int param_7 = _421;\n            r0 += (fa_pal_texel(param_7) * _410);\n            int param_8 = _421 + 1;\n            r1 += (fa_pal_texel(param_8) * _410);\n            int param_9 = _421 + 2;\n            r2 += (fa_pal_texel(param_9) * _410);\n        }\n        if ((_325 < 8) && (total > 0.0))\n        {\n            vec4 _459 = vec4(total);\n            r0 /= _459;\n            r1 /= _459;\n            r2 /= _459;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _173 = cross(model[1].xyz, model[2].xyz);\n    float _177 = (dot(model[0].xyz, _173) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_173 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _177, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _177), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _75 = fa_mesh_vs_params[20].x > 0.5;\n    int _76;\n    if (_75)\n    {\n        _76 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _76 = gl_InstanceID;\n    }\n    bool _94 = fa_vs_points.data[_76].pos.w < 0.5;\n    bool _118;\n    if (!_94)\n    {\n        int _106;\n        if (_75)\n        {\n            _106 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _106 = gl_InstanceID;\n        }\n        _118 = fa_vs_extra.data[_106].pos.w < (-1.0);\n    }\n    else\n    {\n        _118 = _94;\n    }\n    if (_118)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_76].pos.xyz;\n    int _135;\n    if (_75)\n    {\n        _135 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _135 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_135].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _538 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _538;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_67",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_312",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_523",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nstruct extra_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 1, std430) readonly buffer fa_vs_points_buf\n{\n    points_item data[];\n} fa_vs_points;\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0, std430) readonly buffer fa_vs_extra_buf\n{\n    extra_item data[];\n} fa_vs_extra;\n\nuniform vec4 fa_skin[2];\nuniform vec4 fa_inst_base[4];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 4) in vec4 fa_inst_m3;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _304 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _304) & 65535u);\n    return float((weights[i >> 1] >> _304) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _351 = int(fa_skin[1].x);\n    if (_351 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _368 = uintBitsToFloat(weights[i]);\n            int _381 = base + ((int(joints[i]) + ((_368 < 0.0) ? 256 : 0)) * 3);\n            float _384 = abs(_368);\n            int param = _381;\n            r0 += (fa_pal_texel(param) * _384);\n            int param_1 = _381 + 1;\n            r1 += (fa_pal_texel(param_1) * _384);\n            int param_2 = _381 + 2;\n            r2 += (fa_pal_texel(param_2) * _384);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _351)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _436 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_436 == 0.0)\n            {\n                break;\n            }\n            int _447 = base + (param_6 * 3);\n            total += _436;\n            int param_7 = _447;\n            r0 += (fa_pal_texel(param_7) * _436);\n            int param_8 = _447 + 1;\n            r1 += (fa_pal_texel(param_8) * _436);\n            int param_9 = _447 + 2;\n            r2 += (fa_pal_texel(param_9) * _436);\n        }\n        if ((_351 < 8) && (total > 0.0))\n        {\n            vec4 _485 = vec4(total);\n            r0 /= _485;\n            r1 /= _485;\n            r2 /= _485;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvoid fa_inst_begin()\n{\n    fa_inst_tint = vec3(1.0);\n}\n\nint fa_morph_header()\n{\n    int _564 = int(fa_skin[0].y);\n    return (_564 == (-2)) ? fa_anim_header : _564;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _574 = fa_morph_header();\n    if (_574 < 0)\n    {\n        return;\n    }\n    int param = _574;\n    vec4 _583 = fa_pal_texel(param);\n    int _589 = min(int(_583.x), 64);\n    int _593 = int(_583.y);\n    int _598 = max(int(_583.z), 1);\n    int _602 = int(_583.w);\n    int _605 = _602 & 1;\n    int _606 = 1 + _605;\n    int _610 = _606 + ((_602 >> 1) & 1);\n    if (gl_VertexID >= _593)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _649;\n    for (int i = 0; i < _589; i++)\n    {\n        int param_1 = (_574 + 1) + (i >> 1);\n        vec4 _644 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _649 = _644.xy;\n        }\n        else\n        {\n            _649 = _644.zw;\n        }\n        int _667 = ((int(_649.x) * _593) + gl_VertexID) * _610;\n        int param_2 = _667;\n        int param_3 = _598;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _649.y);\n        if (shading)\n        {\n            if (_605 != 0)\n            {\n                int param_4 = _667 + 1;\n                int param_5 = _598;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _649.y);\n            }\n            if ((_602 & 2) != 0)\n            {\n                int param_6 = _667 + _606;\n                int param_7 = _598;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _649.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _726 = tangent;\n    vec3 _728 = _726.xyz + dt;\n    tangent.x = _728.x;\n    tangent.y = _728.y;\n    tangent.z = _728.z;\n    bool _742;\n    if (shading)\n    {\n        _742 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _742 = shading;\n    }\n    if (_742)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_602 & 2) != 0)\n        {\n            vec4 _758 = tangent;\n            vec4 _760 = tangent;\n            vec4 _765 = tangent;\n            vec3 _767 = _765.xyz * inversesqrt(max(dot(_758.xyz, _760.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _767.x;\n            tangent.y = _767.y;\n            tangent.z = _767.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _199 = cross(model[1].xyz, model[2].xyz);\n    float _203 = (dot(model[0].xyz, _199) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_199 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _203, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _203), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    bool _101 = fa_mesh_vs_params[20].x > 0.5;\n    int _102;\n    if (_101)\n    {\n        _102 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _102 = gl_InstanceID;\n    }\n    bool _120 = fa_vs_points.data[_102].pos.w < 0.5;\n    bool _144;\n    if (!_120)\n    {\n        int _132;\n        if (_101)\n        {\n            _132 = gl_InstanceID >> 1;\n        }\n        else\n        {\n            _132 = gl_InstanceID;\n        }\n        _144 = fa_vs_extra.data[_132].pos.w < (-1.0);\n    }\n    else\n    {\n        _144 = _120;\n    }\n    if (_144)\n    {\n        v.world_pos = vec3(1000000000.0);\n        return;\n    }\n    v.world_pos += fa_vs_points.data[_102].pos.xyz;\n    int _161;\n    if (_101)\n    {\n        _161 = gl_InstanceID >> 1;\n    }\n    else\n    {\n        _161 = gl_InstanceID;\n    }\n    v.color = fa_vs_points.data[_161].tint;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_skin[0].w);\n    mat4 _804 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(fa_inst_base[0], fa_inst_base[1], fa_inst_base[2], fa_inst_base[3]) * _804;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "uvec4",
            "base_type": "UInt",
            "glsl_name": "fa_joints"
          },
          {
            "slot": 6,
            "type": "uvec4",
            "base_type": "UInt",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_94",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_338",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
            "inst_name": "_789",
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
