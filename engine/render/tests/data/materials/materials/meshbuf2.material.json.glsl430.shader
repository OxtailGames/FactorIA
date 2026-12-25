{
  "format": "factoria.shader/1",
  "engine": "0.79.0",
  "template": "b08eda4ce4e93a2ecd4b2179d3374bcce0a0ff7afcab0ef3c778db4304328105",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5022[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8246;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8246 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8246 = uv;\n    }\n    return _8246;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1676 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1691;\n    if (!_1683)\n    {\n        _1691 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1691 = _1683;\n    }\n    bool _1698;\n    if (!_1691)\n    {\n        _1698 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1698 = _1691;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    if (_1705)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1715 = vec4(world_pos, 1.0);\n    float _1721 = dot(fa_mesh_fs_params[16], _1715);\n    if (!(_1721 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1743 = vec2(dot(fa_mesh_fs_params[14], _1715), dot(fa_mesh_fs_params[15], _1715)) / vec2(_1721);\n    int _1747 = int(fa_mesh_fs_params[18].x);\n    int _1751 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1751) + clamp(int(floor(((_1743.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1751 - 1)) * _1747)) + clamp(int(floor(((_1743.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1747 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1827 = fa_cluster_texel(param);\n    return ivec2(int(_1827.x), int(_1827.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6990 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6993 = fwidth(_6990);\n    bool _6996 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7003;\n    if (!_6996)\n    {\n        _7003 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7003 = _6996;\n    }\n    if (_7003)\n    {\n        fa_rt_slope = min(1.5 * _6993, 0.100000001490116119384765625 * _6990);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7019 = fa_cluster_lookup(param);\n    fa_cl_slot = _7019.x;\n    fa_cl_local = _7019.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8230 = fa_linear_to_srgb(param);\n        c = _8230;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8238 = fa_srgb_to_linear(param_1);\n            c = _8238;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _598;\n    if (i.front_facing)\n    {\n        _598 = i.world_normal;\n    }\n    else\n    {\n        _598 = -i.world_normal;\n    }\n    vec3 _622 = normalize(i.world_tangent.xyz - (_598 * dot(_598, i.world_tangent.xyz)));\n    vec3 _649 = normalize(((_622 * m.x) + ((cross(_598, _622) * i.world_tangent.w) * m.y)) + (_598 * m.z));\n    vec3 _652;\n    if (i.front_facing)\n    {\n        _652 = _649;\n    }\n    else\n    {\n        _652 = -_649;\n    }\n    return _652;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8392 = fa_tex_fix(param_2, param_3);\n    vec4 _11818 = base_t;\n    _11818.x = _8392.x;\n    _11818.y = _8392.y;\n    _11818.z = _8392.z;\n    base_t = _11818;\n    vec4 _8406 = (_11818 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11543 = i.world_normal;\n    vec2 _11566 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8441 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8441 * 2.0) - vec3(1.0);\n        bool _8448 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8455;\n        if (_8448)\n        {\n            _8455 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8455 = _8448;\n        }\n        if (_8455)\n        {\n            _11566 = m.xy;\n        }\n        else\n        {\n            vec3 _8464 = m;\n            vec2 _8466 = _8464.xy * fa_mesh_fs_params[6].x;\n            vec3 _11826 = _8464;\n            _11826.x = _8466.x;\n            _11826.y = _8466.y;\n            m = _11826;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11826;\n            _11543 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8496 = fa_tex_fix(param_12, param_13);\n    vec4 _11829 = mrt;\n    _11829.x = _8496.x;\n    _11829.y = _8496.y;\n    _11829.z = _8496.z;\n    mrt = _11829;\n    vec4 _8526 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8526.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8537 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8569 = fa_tex_fix(param_20, param_21);\n    float _11548 = fa_mesh_fs_params[20].x;\n    float _11549 = fa_mesh_fs_params[20].y;\n    float _11552 = fa_mesh_fs_params[20].z;\n    float _11551 = fa_mesh_fs_params[21].w;\n    float _11554 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11548 *= _8537.y;\n            _11549 *= _8537.z;\n            _11551 *= _8526.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11552 *= mrt.x;\n            _11554 *= mrt.w;\n        }\n    }\n    return Surface(_8406.xyz, _8406.w, _11543, clamp(fa_mesh_fs_params[5].x * _8496.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8496.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8537.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8569), _11548, _11549, fa_mesh_fs_params[21].xyz, _11551, _11552, fa_mesh_fs_params[20].w, _11554, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11566);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1907 = rect.zw - rect.xy;\n    vec2 _1911 = _1907 * atlas;\n    vec2 _1915 = ddx * _1911;\n    vec2 _1919 = ddy * _1911;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1907), clamp(0.5 * log2(max(max(dot(_1915, _1915), dot(_1919, _1919)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1952 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1959;\n    if (!_1952)\n    {\n        _1959 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1959 = _1952;\n    }\n    if (_1959)\n    {\n        return;\n    }\n    vec3 _1965 = dFdx(world_pos);\n    vec3 _1968 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1972 = fa_cluster_texel(param);\n    int _1976 = int(_1972.w);\n    if (_1976 < 1)\n    {\n        return;\n    }\n    int _1986 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1986;\n    vec4 _1990 = fa_light_texel(param_1);\n    vec2 _1993 = _1990.yz;\n    int _1997 = int(_1990.w);\n    int param_2 = _1986 + 1;\n    vec4 _2002 = fa_light_texel(param_2);\n    float _2003 = _2002.x;\n    int _2009 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2013 = int(_1972.z);\n    vec3 _2278;\n    for (int k = 0; k < _1976; k++)\n    {\n        int _2026 = _2013 + k;\n        int param_3 = _1997 + (_2026 >> 2);\n        int _2043 = (_1986 + 2) + (int(fa_light_texel(param_3)[_2026 & 3]) * 7);\n        int param_4 = _2043 + 6;\n        vec4 _2048 = fa_light_texel(param_4);\n        if (((int(_2048.w + 0.5) >> _2009) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2043;\n        vec4 _2063 = fa_light_texel(param_5);\n        int param_6 = _2043 + 1;\n        vec4 _2068 = fa_light_texel(param_6);\n        int param_7 = _2043 + 2;\n        vec4 _2073 = fa_light_texel(param_7);\n        vec3 _2076 = _2063.xyz;\n        float _2081 = dot(_2076, world_pos) + _2063.w;\n        vec3 _2083 = _2068.xyz;\n        float _2088 = dot(_2083, world_pos) + _2068.w;\n        vec3 _2090 = _2073.xyz;\n        float _2095 = dot(_2090, world_pos) + _2073.w;\n        bool _2100 = abs(_2081) > 0.5;\n        bool _2108;\n        if (!_2100)\n        {\n            _2108 = abs(_2088) > 0.5;\n        }\n        else\n        {\n            _2108 = _2100;\n        }\n        bool _2116;\n        if (!_2108)\n        {\n            _2116 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2116 = _2108;\n        }\n        if (_2116)\n        {\n            continue;\n        }\n        float _2131 = clamp(dot(geo_normal, normalize(_2090)) * _2048.z, 0.0, 1.0);\n        if (_2131 <= 0.0)\n        {\n            continue;\n        }\n        float _2151 = (clamp((0.5 - abs(_2095)) * 10.0, 0.0, 1.0) * _2131) * _2048.x;\n        vec2 _2159 = vec2(_2081 + 0.5, 0.5 - _2088);\n        vec2 _2169 = vec2(dot(_2076, _1965), dot(_2083, _1965));\n        vec2 _2179 = vec2(dot(_2076, _1968), dot(_2083, _1968));\n        int param_8 = _2043 + 5;\n        vec4 _2184 = fa_light_texel(param_8);\n        int param_9 = _2043 + 3;\n        vec4 _2189 = fa_light_texel(param_9);\n        int param_10 = _2043 + 4;\n        vec4 _2194 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2184.xyz;\n        bool _2204 = _2189.z > _2189.x;\n        if (_2204)\n        {\n            vec4 param_11 = _2189;\n            vec2 param_12 = _2159;\n            vec2 param_13 = _1993;\n            vec2 param_14 = _2169;\n            vec2 param_15 = _2179;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2003 > 0.5) && (_2003 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2230 = fa_dc_to_linear(param_16);\n                vec4 _11644 = tx;\n                _11644.x = _2230.x;\n                _11644.y = _2230.y;\n                _11644.z = _2230.z;\n                tx = _11644;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2151 * tex_a) * _2184.w, 0.0, 1.0)));\n        if (_2194.z > _2194.x)\n        {\n            vec4 param_17 = _2194;\n            vec2 param_18 = _2159;\n            vec2 param_19 = _1993;\n            vec2 param_20 = _2169;\n            vec2 param_21 = _2179;\n            vec4 _2274 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2003 > 1.5)\n            {\n                vec3 param_22 = _2274.xyz;\n                vec3 _2284 = fa_dc_to_srgb(param_22);\n                _2278 = _2284;\n            }\n            else\n            {\n                _2278 = _2274.xyz;\n            }\n            vec3 _2293 = (_2278 * 2.0) - vec3(1.0);\n            vec2 _2298 = _2293.xy * _2048.y;\n            vec3 _2320 = (normalize(_2076) * _2298.x) + (normalize(_2083) * _2298.y);\n            vec3 _2323 = normalize(normal);\n            normal = normalize(mix(_2323, normalize((_2323 * max(_2293.z, 0.0500000007450580596923828125)) + (_2320 - (_2323 * dot(_2323, _2320)))), vec3(clamp(_2151 * (_2204 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8898 = ix < org.x;\n    bool _8907;\n    if (!_8898)\n    {\n        _8907 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8907 = _8898;\n    }\n    bool _8915;\n    if (!_8907)\n    {\n        _8915 = iz < org.y;\n    }\n    else\n    {\n        _8915 = _8907;\n    }\n    bool _8924;\n    if (!_8915)\n    {\n        _8924 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8924 = _8915;\n    }\n    if (_8924)\n    {\n        return 0.0;\n    }\n    int _8934 = ((ix & 31) * 32) + (iz & 31);\n    int _8939 = base + (_8934 >> 2);\n    vec4 _8950 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8939 & 1023, _8939 >> 10), 0);\n    int _8953 = _8934 & 3;\n    float _8957;\n    if (_8953 == 0)\n    {\n        _8957 = _8950.x;\n    }\n    else\n    {\n        float _8965;\n        if (_8953 == 1)\n        {\n            _8965 = _8950.y;\n        }\n        else\n        {\n            float _8973;\n            if (_8953 == 2)\n            {\n                _8973 = _8950.z;\n            }\n            else\n            {\n                _8973 = _8950.w;\n            }\n            _8965 = _8973;\n        }\n        _8957 = _8965;\n    }\n    return float(y < (_8957 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9003 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9008 = _9003.xz - vec2(0.5);\n    vec2 _9011 = floor(_9008);\n    vec2 _9015 = _9008 - _9011;\n    int _9019 = int(_9011.x);\n    int _9023 = int(_9011.y);\n    int _9027 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9035 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9019;\n    int param_1 = _9023;\n    float _9043 = _9003.y;\n    float param_2 = _9043;\n    int param_3 = _9027;\n    ivec2 param_4 = _9035;\n    int _9051 = _9019 + 1;\n    int param_5 = _9051;\n    int param_6 = _9023;\n    float param_7 = _9043;\n    int param_8 = _9027;\n    ivec2 param_9 = _9035;\n    int _9065 = _9023 + 1;\n    int param_10 = _9019;\n    int param_11 = _9065;\n    float param_12 = _9043;\n    int param_13 = _9027;\n    ivec2 param_14 = _9035;\n    int param_15 = _9051;\n    int param_16 = _9065;\n    float param_17 = _9043;\n    int param_18 = _9027;\n    ivec2 param_19 = _9035;\n    float _9095 = _9015.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9095), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9095), _9015.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8685 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8695 = _8685 + vec3(dot(_8685, _8685.yzx + vec3(33.3300018310546875)));\n    return fract((_8695.x + _8695.y) * _8695.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8709 = floor(p);\n    vec2 _8712 = fract(p);\n    vec2 _8720 = (_8712 * _8712) * (vec2(3.0) - (_8712 * 2.0));\n    vec2 _8725 = mod(_8709, vec2(period));\n    vec2 _8732 = mod(_8709 + vec2(1.0), vec2(period));\n    vec2 param = _8725;\n    vec2 param_1 = vec2(_8732.x, _8725.y);\n    float _8744 = _8720.x;\n    vec2 param_2 = vec2(_8725.x, _8732.y);\n    vec2 param_3 = _8732;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8744), mix(fa_hash21(param_2), fa_hash21(param_3), _8744), _8720.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8787 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8787 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8795 = xz * 3.0;\n    vec2 _8801 = mod(floor(_8795), vec2(3840.0));\n    vec2 param = _8801 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8819 = fract(_8795) - vec2(0.5);\n    vec2 param_1 = _8801 + vec2(3.0);\n    vec2 param_2 = _8801 + vec2(29.0);\n    vec2 _8837 = _8819 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8801 + vec2(17.0);\n    float _8849 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8852 = length(_8837);\n    float _8857 = _8852 - (_8849 * 0.3499999940395355224609375);\n    return (_8837 / vec2(max(_8852, 9.9999997473787516355514526367188e-05))) * ((sin(_8857 * 70.0) * (((1.0 - _8849) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8857)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8819.x), abs(_8819.y))))) * _8787);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9111 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9111;\n    float _9115 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9115;\n    float _9119 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9119;\n    if (((_9111 <= 0.0) && (_9115 <= 0.0)) && (_9119 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9137 = 1.0 - fa_shelter(param);\n    float _9139 = wet;\n    float _9140 = _9139 * _9137;\n    wet = _9140;\n    float _9142 = snow;\n    float _9143 = _9142 * _9137;\n    snow = _9143;\n    float _9145 = pud;\n    float _9146 = _9145 * _9137;\n    pud = _9146;\n    if (((_9140 <= 0.0) && (_9143 <= 0.0)) && (_9146 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9161 = s.normal;\n    float _9165 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9161).y);\n    float _9168 = s.metallic;\n    float _9170 = 1.0 - clamp(_9168, 0.0, 1.0);\n    float _9174 = 1.0 - _9165;\n    float _9175 = wet * _9174;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9175) * _9170));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9175);\n    float _9198 = (0.300000011920928955078125 * _9175) * _9170;\n    if (_9198 > s.clearcoat)\n    {\n        s.clearcoat = _9198;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9211;\n    if (pud > 0.0)\n    {\n        _9211 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9211 = 0.0;\n    }\n    if (_9211 > 0.0)\n    {\n        vec2 _9229 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9229 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9229 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9262 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9211) * _9174;\n        if (_9262 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9262));\n            float _9277 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9277 > 0.0)\n            {\n                vec2 param_5 = _9229;\n                float param_6 = _9277;\n                float param_7 = fa_footprint;\n                vec2 _9289 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9289.x, 0.0, _9289.y) * _9262);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9262));\n            s.metallic *= (1.0 - _9262);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9262);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9262);\n            s.clearcoat = max(s.clearcoat, _9262);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9165 * 0.949999988079071044921875));\n    s.metallic *= _9174;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9165);\n    s.clearcoat *= _9174;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4947 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4955 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4958 = int(_4947);\n    int _4961 = int(_4955);\n    float _4971 = _4955 - float(_4961);\n    int _5026 = (_4958 * 9) + _4961;\n    int _5046 = ((_4958 + 1) * 9) + _4961;\n    return mix(mix(_5022[_5026], _5022[_5026 + 1], _4971), mix(_5022[_5046], _5022[_5046 + 1], _4971), _4947 - float(_4958));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11452 = false;\n    float _11453 = 1.0;\n    float _11454 = 1.0;\n    float _11455 = 1.0;\n    float _11456 = 0.0;\n    float _11457 = 0.0;\n    float _11458 = 0.0;\n    float _11459 = 0.0;\n    float _11461 = 1.0;\n    bool _11462 = false;\n    vec3 _11463 = vec3(0.0);\n    float _11464 = 1.0;\n    float _11465 = 1.0;\n    float _11466 = 1.0;\n    float _11467 = 0.0;\n    float _11468 = 0.0;\n    vec3 _11469 = vec3(1.0, 0.0, 0.0);\n    vec3 _11470 = vec3(0.0, 0.0, 1.0);\n    float _11471 = 1.0;\n    float _11472 = 1.0;\n    bool _11473 = false;\n    float _11474 = 0.0;\n    vec3 _11475 = vec3(1.0, 0.0, 0.0);\n    float _11476 = 0.0;\n    float _11477 = 0.0;\n    vec3 _11478 = vec3(1.0);\n    float _11479 = 0.0;\n    float _5106 = clamp(s.specular, 0.0, 1.0);\n    float _5110 = clamp(s.ior, 1.0, 3.0);\n    bool _5115 = (_5106 != 1.0) || (_5110 != 1.5);\n    bool _5124;\n    if (!_5115)\n    {\n        _5124 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5124 = _5115;\n    }\n    if (_5124)\n    {\n        float _5132 = (_5110 - 1.0) / (_5110 + 1.0);\n        f0 = mix(min(vec3(_5132 * _5132) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5106, s.albedo, vec3(metallic));\n        _11453 = mix(_5106, 1.0, metallic);\n        _11452 = true;\n    }\n    float _5159 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5159 > 0.0)\n    {\n        float _5167 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11456 = _5159;\n        _11457 = _5167;\n        float _5174 = _5167 * _5167;\n        _11458 = _5174;\n        _11459 = _5174 * _5174;\n        float _5186 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11461 = _5186;\n        _11454 = 1.0 - (_5159 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5186, 0.0, 1.0), 5.0))));\n        _11452 = true;\n    }\n    vec3 _5205 = max(s.sheen_color, vec3(0.0));\n    float _5214 = max(_5205.x, max(_5205.y, _5205.z));\n    if (_5214 > 0.0)\n    {\n        float _5222 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11462 = true;\n        _11463 = _5205;\n        _11464 = _5222;\n        _11465 = _5222 * _5222;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5222;\n        float _5239 = fa_sheen_albedo(param, param_1);\n        _11467 = _5239;\n        _11466 = 1.0 - min(_5214 * _5239, 1.0);\n        _11452 = true;\n    }\n    _11455 = _11454 * _11466;\n    float _5258 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5258 != 0.0)\n    {\n        vec3 _5273 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5273;\n        if (dot(_5273, _5273) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5285 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5285.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5285.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5285.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5289 = t;\n        vec3 _5290 = normalize(_5289);\n        t = _5290;\n        vec3 _5315 = normalize((_5290 * cos(s.anisotropy_rotation)) + ((cross(n, _5290) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11469 = _5315;\n        _11470 = cross(n, _5315);\n        float _5325 = roughness * roughness;\n        float _5331 = mix(_5325, 1.0, _5258 * _5258);\n        bool _5333 = _5258 > 0.0;\n        _11471 = _5333 ? _5331 : _5325;\n        _11472 = _5333 ? _5325 : _5331;\n        _11468 = _5258;\n        _11452 = true;\n    }\n    float _5350 = clamp(s.hair, 0.0, 1.0);\n    if (_5350 > 0.0)\n    {\n        vec3 _5365 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5365;\n        if (dot(_5365, _5365) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5376 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5376.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5376.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5376.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5380 = t_1;\n        vec3 _5381 = normalize(_5380);\n        t_1 = _5381;\n        vec3 _5390 = cross(n, _5381) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11475 = normalize((t_1 * s.hair_flow.x) + (_5390 * s.hair_flow.y));\n        }\n        else\n        {\n            _11475 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5390 * sin(s.anisotropy_rotation)));\n        }\n        _11473 = true;\n        _11474 = _5350;\n        _11476 = clamp(s.hair_shift, -1.0, 1.0);\n        _11477 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11478 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11479 = clamp(s.hair_wrap, 0.0, 1.0) * _5350;\n        _11452 = true;\n    }\n    return FaLayers(_11452, _11453, _11454, _11455, _11456, _11457, _11458, _11459, i.world_normal, _11461, _11462, _11463, _11464, _11465, _11466, _11467, _11468, _11469, _11470, _11471, _11472, _11473, _11474, _11475, _11476, _11477, _11478, _11479);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4102 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4102;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4758 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4763 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4758 > 0.0005000000237487256526947021484375)\n    {\n        if (_4763)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4758;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4758;\n        }\n    }\n    bool _4814 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4845 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4763 || _4814) || _4845)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4122 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4125 = _4122.x;\n    float _4127 = _4122.z;\n    vec2 e = vec2(_4125, _4127);\n    if (_4122.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4127)) * ((_4125 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4125)) * ((_4127 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9378 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9383 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9388 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9393 = fa_light_texel(param_3);\n    bool _9396 = _9393.z < 0.5;\n    bool _9404;\n    if (!_9396)\n    {\n        _9404 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9404 = _9396;\n    }\n    if (_9404)\n    {\n        return vec3(0.0);\n    }\n    float _9411 = max(_9378.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9414 = _9383.xyz;\n    vec3 _9418 = _9378.xyz;\n    vec3 _9422 = (fa_world_pos - _9418) / vec3(_9411);\n    vec3 _9431 = min(_9422 + vec3(0.5), (_9414 - vec3(0.5)) - _9422);\n    float _9440 = min(_9431.x, min(_9431.y, _9431.z));\n    if (!(_9440 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9455 = _9414 - vec3(1.0);\n    vec3 _9456 = clamp(_9422, vec3(0.0), _9455);\n    vec3 _9464 = min(floor(_9456), max(_9414 - vec3(2.0), vec3(0.0)));\n    vec3 _9468 = _9456 - _9464;\n    vec3 _9479 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9411));\n    int _9484 = int(_9388.y + 0.5);\n    float _9489 = 0.3257350027561187744140625 * n.y;\n    float _9493 = 0.3257350027561187744140625 * n.z;\n    float _9497 = 0.3257350027561187744140625 * n.x;\n    float _9504 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9511 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9520 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9527 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9540 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9547 = 8 + int(_9393.w);\n    float _9574;\n    float _9587;\n    float _9601;\n    for (int k = 0; k < _9547; k++)\n    {\n        float _9560 = float(k & 1);\n        float _9564 = float((k >> 1) & 1);\n        float _9568 = float((k >> 2) & 1);\n        if (_9560 > 0.5)\n        {\n            _9574 = _9468.x;\n        }\n        else\n        {\n            _9574 = 1.0 - _9468.x;\n        }\n        if (_9564 > 0.5)\n        {\n            _9587 = _9468.y;\n        }\n        else\n        {\n            _9587 = 1.0 - _9468.y;\n        }\n        if (_9568 > 0.5)\n        {\n            _9601 = _9468.z;\n        }\n        else\n        {\n            _9601 = 1.0 - _9468.z;\n        }\n        float _9611 = (_9574 * _9587) * _9601;\n        if (!(_9611 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9624 = min(_9464 + vec3(_9560, _9564, _9568), _9455);\n        int _9644 = int(((_9388.x + _9624.x) + (_9383.x * (_9624.y + (_9383.y * _9624.z)))) + 0.5);\n        vec2 _9659 = vec2(float(_9644 % _9484) * 10.0, 1024.0 + (float(_9644 / _9484) * 11.0));\n        vec2 param_4 = _9659 + vec2(9.5, 10.5);\n        vec4 _9667 = fa_gi_fetch(param_4);\n        bool _9670 = _9667.y < 0.5;\n        bool _9679;\n        if (!_9670)\n        {\n            _9679 = _9667.x > _9393.y;\n        }\n        else\n        {\n            _9679 = _9670;\n        }\n        if (_9679)\n        {\n            continue;\n        }\n        vec3 _9691 = _9479 - (_9418 + (_9624 * _9411));\n        float _9694 = length(_9691);\n        vec3 _9700 = _9691 / vec3(max(_9694, 9.9999997473787516355514526367188e-05));\n        float _9710 = max(9.9999997473787516355514526367188e-05, (dot(-_9700, n) + 1.0) * 0.5);\n        float w = _9611 * (_9710 * _9710);\n        vec3 param_5 = _9700;\n        vec2 param_6 = (_9659 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9729 = fa_gi_fetch(param_6);\n        float _9736 = _9694 / max(_9388.z, 9.9999997473787516355514526367188e-05);\n        float _9739 = _9729.x;\n        if (_9736 > _9739)\n        {\n            float _9752 = max(_9729.y - (_9739 * _9739), 0.0);\n            float _9757 = _9736 - _9739;\n            float _9766 = _9752 / max(_9752 + (_9757 * _9757), 9.9999999600419720025001879548654e-13);\n            w *= ((_9766 * _9766) * _9766);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9659 + vec2(0.5, 10.5);\n        vec2 param_8 = _9659 + vec2(1.5, 10.5);\n        vec2 param_9 = _9659 + vec2(2.5, 10.5);\n        vec2 param_10 = _9659 + vec2(3.5, 10.5);\n        vec2 param_11 = _9659 + vec2(4.5, 10.5);\n        vec2 param_12 = _9659 + vec2(5.5, 10.5);\n        vec2 param_13 = _9659 + vec2(6.5, 10.5);\n        vec2 param_14 = _9659 + vec2(7.5, 10.5);\n        vec2 param_15 = _9659 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9489)) + (fa_gi_fetch(param_9).xyz * _9493)) + (fa_gi_fetch(param_10).xyz * _9497)) + (fa_gi_fetch(param_11).xyz * _9504)) + (fa_gi_fetch(param_12).xyz * _9511)) + (fa_gi_fetch(param_13).xyz * _9520)) + (fa_gi_fetch(param_14).xyz * _9527)) + (fa_gi_fetch(param_15).xyz * _9540)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9440 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9890;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9890 = _9393.x;\n    }\n    else\n    {\n        _9890 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9388.w * _9890);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _9911 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9919;\n    if (_9911)\n    {\n        _9919 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9919 = _9911;\n    }\n    vec4 _9920;\n    if (_9919)\n    {\n        _9920 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9920 = fa_mesh_fs_params[0];\n    }\n    vec3 _9932 = normalize(_9920.xyz - fa_world_pos);\n    int _9937 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9942 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9942) && (k < 8); k++)\n    {\n        int param = _9937 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9932;\n        vec3 _9967 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9972 = param_3 * left;\n        acc += (_9967 * _9972);\n        left -= _9972;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10001 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10001;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10043 = vec4(fa_world_pos, 1.0);\n        vec2 _10062 = vec2(dot(fa_mesh_fs_params[26], _10043), dot(fa_mesh_fs_params[27], _10043)) / vec2(max(dot(fa_mesh_fs_params[28], _10043), 9.9999997473787516355514526367188e-05));\n        float _10071;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10071 = (_10062.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10071 = 0.5 - (_10062.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10062.x * 0.5) + 0.5, _10071) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6960;\n    if (fa_lm.z > 0.5)\n    {\n        _6960 = 0.0;\n    }\n    else\n    {\n        _6960 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6971 = _6960 < 1.0;\n    bool _6977;\n    if (_6971)\n    {\n        int param = li;\n        _6977 = fa_light_baked(param);\n    }\n    else\n    {\n        _6977 = _6971;\n    }\n    return _6977 ? _6960 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7192 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7198;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7198 = normalize(_7192);\n    }\n    else\n    {\n        _7198 = normalize(_7192 - world_pos);\n    }\n    vec3 _7213;\n    if (dot(gn, _7198) < 0.0)\n    {\n        _7213 = -gn;\n    }\n    else\n    {\n        _7213 = gn;\n    }\n    return _7213;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _902 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _915 = (c - (ru * hx)) - p;\n        vec3 _921 = ru * (2.0 * hx);\n        float _927 = max(dot(_921, _921), 9.9999999392252902907785028219223e-09);\n        float _931 = dot(_915, _921);\n        float t = clamp((-_931) / _927, 0.0, 1.0);\n        if (_902)\n        {\n            float _946 = dot(r, _921);\n            float _952 = _927 - (_946 * _946);\n            if (abs(_952) > (9.9999997473787516355514526367188e-06 * _927))\n            {\n                t = clamp(((dot(r, _915) * _946) - _931) / _952, 0.0, 1.0);\n            }\n        }\n        return (p + _915) + (_921 * t);\n    }\n    vec3 q = p;\n    float _984 = dot(r, axis);\n    bool _992;\n    if (_902)\n    {\n        _992 = abs(_984) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _992 = _902;\n    }\n    if (_992)\n    {\n        float _1002 = dot(c - p, axis) / _984;\n        if (_1002 > 0.0)\n        {\n            q = p + (r * _1002);\n        }\n    }\n    vec3 _1015 = q - c;\n    vec2 xy = vec2(dot(_1015, ru), dot(_1015, uu));\n    if (shape > 0.5)\n    {\n        float _1030 = length(xy);\n        if (_1030 > hx)\n        {\n            xy *= (hx / _1030);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _664 = abs(d);\n    float _666 = _664.x;\n    float _668 = _664.y;\n    bool _669 = _666 >= _668;\n    bool _677;\n    if (_669)\n    {\n        _677 = _666 >= _664.z;\n    }\n    else\n    {\n        _677 = _669;\n    }\n    int _678;\n    if (_677)\n    {\n        _678 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _692;\n        if (_668 >= _664.z)\n        {\n            _692 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _692 = (d.z > 0.0) ? 4 : 5;\n        }\n        _678 = _692;\n    }\n    return _678;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _822 = dot(d, right);\n    float _826 = dot(d, up);\n    float _837;\n    if (((_822 * _822) + (_826 * _826)) > 1.0000000133514319600180897396058e-10)\n    {\n        _837 = atan(_826, _822) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _837 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_837 - floor(_837)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1068 = fa_light_base(param);\n    bool _1072 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1068;\n    vec4 _1076 = fa_light_texel(param_1);\n    int param_2 = _1068 + 1;\n    vec4 _1081 = fa_light_texel(param_2);\n    float _1084 = _1081.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1096 = _1072 && (_1084 > 2.5);\n    fa_light_is_area = _1096;\n    bool _1098 = _1084 < 0.5;\n    vec3 l;\n    if (_1098)\n    {\n        l = normalize(_1076.xyz);\n        if (_1072)\n        {\n            int param_3 = _1068 + 6;\n            vec4 _1112 = fa_light_texel(param_3);\n            if (_1112.z > 0.5)\n            {\n                int param_4 = _1068 + 4;\n                vec4 _1122 = fa_light_texel(param_4);\n                int param_5 = _1068 + 5;\n                vec4 _1127 = fa_light_texel(param_5);\n                vec2 param_6 = _1112.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1122.xyz) * _1122.w, (-dot(world_pos, _1127.xyz)) * _1127.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1157 = _1076.xyz;\n        vec3 _1159 = _1157 - world_pos;\n        vec3 to_light = _1159;\n        float _1162 = length(_1159);\n        float reach = _1162;\n        bool front = true;\n        if (_1096)\n        {\n            int param_8 = _1068 + 7;\n            reach = max(_1162 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1068 + 4;\n            vec4 _1186 = fa_light_texel(param_9);\n            int param_10 = _1068 + 5;\n            vec4 _1191 = fa_light_texel(param_10);\n            int param_11 = _1068 + 6;\n            vec4 _1196 = fa_light_texel(param_11);\n            float _1197 = _1196.w;\n            int param_12 = _1068 + 2;\n            vec3 _1204 = normalize(fa_light_texel(param_12).xyz);\n            bool _1206 = _1197 > 1.5;\n            bool _1214;\n            if (!_1206)\n            {\n                _1214 = dot(_1204, to_light) < 0.0;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            front = _1214;\n            vec3 r = vec3(0.0);\n            bool _1221 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1232;\n            if (_1221)\n            {\n                _1232 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1232 = _1221;\n            }\n            vec4 _1233;\n            if (_1232)\n            {\n                _1233 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1233 = fa_mesh_fs_params[0];\n            }\n            vec3 _1246 = _1233.xyz - world_pos;\n            bool _1250 = dot(n, n) > 0.5;\n            bool _1258;\n            if (_1250)\n            {\n                _1258 = dot(_1246, _1246) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1258 = _1250;\n            }\n            if (_1258)\n            {\n                r = reflect(-normalize(_1246), normalize(n));\n            }\n            vec3 param_13 = _1157;\n            vec3 param_14 = _1204;\n            vec3 param_15 = _1186.xyz;\n            vec3 param_16 = _1191.xyz;\n            float param_17 = _1186.w;\n            float param_18 = _1191.w;\n            float param_19 = _1197;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1294 = length(to_light);\n        dist = _1294;\n        l = to_light / vec3(max(_1294, 9.9999997473787516355514526367188e-05));\n        float _1308 = reach / max(_1076.w, 0.001000000047497451305389404296875);\n        float _1314 = clamp(1.0 - (_1308 * _1308), 0.0, 1.0);\n        float _1316;\n        if (front)\n        {\n            _1316 = _1314 * _1314;\n        }\n        else\n        {\n            _1316 = 0.0;\n        }\n        atten = _1316;\n        bool _1327 = _1084 < 2.5;\n        if ((_1084 > 1.5) && _1327)\n        {\n            int param_22 = _1068 + 2;\n            vec4 _1335 = fa_light_texel(param_22);\n            float _1345 = _1335.w;\n            int param_23 = _1068 + 3;\n            vec4 _1350 = fa_light_texel(param_23);\n            float _1351 = _1350.x;\n            float cos_inner = _1351;\n            if (_1351 > 1.5)\n            {\n                cos_inner = mix(_1345, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1345, cos_inner, dot(-l, normalize(_1335.xyz)));\n        }\n        if (_1072 && (_1084 < 1.5))\n        {\n            int param_24 = _1068 + 6;\n            vec4 _1375 = fa_light_texel(param_24);\n            if (_1375.z > 0.5)\n            {\n                vec3 _1383 = -to_light;\n                int param_25 = _1068 + 4;\n                int param_26 = _1068 + 5;\n                vec3 _1397 = fa_light_texel(param_25).xyz;\n                vec3 _1401 = fa_light_texel(param_26).xyz;\n                vec3 _1410 = vec3(dot(_1383, _1397), dot(_1383, _1401), dot(_1383, cross(_1397, _1401)));\n                vec3 param_27 = _1410;\n                int _1414 = fa_cube_face(param_27);\n                int param_28 = _1414;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1441 = vec2(dot(_1410, cross(param_29, param_30)), dot(_1410, param_30)) / vec2(max(dot(_1410, param_29), 9.9999997473787516355514526367188e-05));\n                int _1445 = _1414 / 3;\n                vec2 param_31 = _1375.xy + (vec2(float(_1414 - (_1445 * 3)), float(_1445)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1441.x), 0.5 - (0.5 * _1441.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1068 + 7;\n            vec4 _1475 = fa_light_texel(param_33);\n            if (_1475.z > 0.5)\n            {\n                int param_34 = _1068 + 2;\n                int param_35 = _1068 + 4;\n                int param_36 = _1068 + 5;\n                vec2 param_37 = _1475.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1072 && _1327)\n            {\n                int param_42 = _1068 + 6;\n                vec4 _1522 = fa_light_texel(param_42);\n                int param_43 = _1068 + 7;\n                vec4 _1527 = fa_light_texel(param_43);\n                bool _1530 = _1522.z > 0.5;\n                bool _1537;\n                if (!_1530)\n                {\n                    _1537 = _1527.z > 0.5;\n                }\n                else\n                {\n                    _1537 = _1530;\n                }\n                if (_1537)\n                {\n                    int param_44 = _1068 + 2;\n                    vec4 _1544 = fa_light_texel(param_44);\n                    vec3 _1548 = normalize(_1544.xyz);\n                    int param_45 = _1068 + 4;\n                    vec4 _1553 = fa_light_texel(param_45);\n                    int param_46 = _1068 + 5;\n                    vec4 _1558 = fa_light_texel(param_46);\n                    if (_1530)\n                    {\n                        vec3 _1566 = -to_light;\n                        float _1573 = _1544.w;\n                        float _1589 = 0.5 / max(dot(_1566, _1548) * (sqrt(max(1.0 - (_1573 * _1573), 0.0)) / max(_1573, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1522.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1566, _1553.xyz) * _1589), 0.5 - (dot(_1566, _1558.xyz) * _1589));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1527.z > 0.5)\n                    {\n                        vec2 param_49 = _1527.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1548;\n                        vec3 param_52 = _1553.xyz;\n                        vec3 param_53 = _1558.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11440 = _1081.xyz * atten;\n    if (_1072)\n    {\n        _11440 *= fa_light_tint;\n    }\n    int _1658;\n    if (_1098)\n    {\n        _1658 = 0;\n    }\n    else\n    {\n        _1658 = ((_1084 > 1.5) && (_1084 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11440, atten, 1.0, dist, _1658);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2402;\n    if (i == 0)\n    {\n        _2402 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2418;\n        if (i == 1)\n        {\n            _2418 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2426;\n            if (i == 2)\n            {\n                _2426 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2426 = fa_shadows[24].w;\n            }\n            _2418 = _2426;\n        }\n        _2402 = _2418;\n    }\n    return _2402;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2459 = fa_shadow_depth(param, param_1);\n    float _2463;\n    if (conv.x < 0.5)\n    {\n        _2463 = _2459;\n    }\n    else\n    {\n        _2463 = (conv.y * conv.z) / (conv.z - (_2459 * (conv.z - conv.y)));\n    }\n    return _2463;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2363;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2363 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2363 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2363, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2509 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2515 = vec2(cos(_2509), sin(_2509));\n    vec2 dir = _2515;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2524;\n        if (k < 0.0)\n        {\n            _2524 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2524 = k;\n        }\n        float _2543 = clamp((_2524 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2562 = sqrt((float(i) + 0.5) * 0.0625) * _2543;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2562));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2576 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2576 < (zr - (_2562 * plane)))\n            {\n                sum += _2576;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2604 = sum / cnt;\n        float _2614;\n        if (k < 0.0)\n        {\n            _2614 = (-k) / max(_2604, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2614 = k;\n        }\n        radius = clamp(((max(zr - _2604, 0.0) * unit) * _2614) / texel_m, 1.5, 16.0);\n        dir = _2515;\n    }\n    float lit = 0.0;\n    int _2640 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2640; i_1++)\n    {\n        float _2659 = sqrt((float(i_1) + 0.5) / float(_2640)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2659));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2659 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2640);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2705 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2710 = clamp(dot(n, l), 0.0, 1.0);\n    float _2716 = sqrt(1.0 - (_2710 * _2710));\n    float _2724 = min(_2716 / max(_2710, 0.20000000298023223876953125), 4.0);\n    float _2729;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2729 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2729 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2754 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2729 * _2716)), 1.0);\n    float _2761 = _2754.x;\n    bool _2764 = _2761 < fa_shadows[ci * 1 + 16].x;\n    bool _2773;\n    if (!_2764)\n    {\n        _2773 = _2761 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2773 = _2764;\n    }\n    bool _2782;\n    if (!_2773)\n    {\n        _2782 = _2754.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2782 = _2773;\n    }\n    bool _2791;\n    if (!_2782)\n    {\n        _2791 = _2754.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2791 = _2782;\n    }\n    bool _2798;\n    if (!_2791)\n    {\n        _2798 = _2754.z > 1.0;\n    }\n    else\n    {\n        _2798 = _2791;\n    }\n    if (_2798)\n    {\n        return -1.0;\n    }\n    float _2806;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2806 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2806 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2754.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2754.z - ((_2806 * (1.0 + (0.5 * _2724))) / _2705);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2705;\n    float param_5 = _2705 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2724, 3.0)) * 0.5) / _2705;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3184 = int(fa_shadows[25].x + 0.5);\n    if (_3184 < 1)\n    {\n        return 1.0;\n    }\n    float _3199 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3184 - 1;\n    if (_3199 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3211 = _3184 > 1;\n    bool _3218;\n    if (_3211)\n    {\n        _3218 = _3199 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3218 = _3211;\n    }\n    if (_3218)\n    {\n        ci = 1;\n    }\n    bool _3222 = _3184 > 2;\n    bool _3229;\n    if (_3222)\n    {\n        _3229 = _3199 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3229 = _3222;\n    }\n    if (_3229)\n    {\n        ci = 2;\n    }\n    bool _3233 = _3184 > 3;\n    bool _3240;\n    if (_3233)\n    {\n        _3240 = _3199 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3240 = _3233;\n    }\n    if (_3240)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3251 = min(_3184, 4);\n    float _3292;\n    for (int c = ci; c < _3251; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3271 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3271;\n            break;\n        }\n        if (_3271 < 0.0)\n        {\n            continue;\n        }\n        s = _3271;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3292 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3292 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3311 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3292, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3199 - (fa_shadow_split_at(param_7) - _3311)) / _3311, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3343;\n        if ((ci + 1) < _3184)\n        {\n            _3343 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3343 = 1.0;\n        }\n        s = mix(s, _3343, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3451 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3457;\n    if (_3451)\n    {\n        _3457 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3457 = _3451;\n    }\n    if (_3457)\n    {\n        float _3471 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3479 = vec4(fa_world_pos, 1.0);\n        float _3485 = dot(fa_mesh_fs_params[28], _3479);\n        if (_3485 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3504 = vec2(dot(fa_mesh_fs_params[26], _3479), dot(fa_mesh_fs_params[27], _3479)) / vec2(_3485);\n            float _3509 = (_3504.x * 0.5) + 0.5;\n            float _3513;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3513 = (_3504.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3513 = 0.5 - (_3504.y * 0.5);\n            }\n            bool _3529 = _3509 >= 0.0;\n            bool _3535;\n            if (_3529)\n            {\n                _3535 = _3509 < 1.0;\n            }\n            else\n            {\n                _3535 = _3529;\n            }\n            bool _3541;\n            if (_3535)\n            {\n                _3541 = _3513 >= 0.0;\n            }\n            else\n            {\n                _3541 = _3535;\n            }\n            bool _3547;\n            if (_3541)\n            {\n                _3547 = _3513 < 1.0;\n            }\n            else\n            {\n                _3547 = _3541;\n            }\n            if (_3547)\n            {\n                vec4 _3572 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3509, _3513) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3575 = _3572.w > 0.5;\n                bool _3591;\n                if (_3575)\n                {\n                    _3591 = abs(_3471 - _3572.x) <= (((0.00200000009499490261077880859375 * _3471) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3591 = _3575;\n                }\n                if (_3591)\n                {\n                    rt_hit = true;\n                    rt_vis = _3572.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3598 = !rt_hit;\n    bool _3605;\n    if (!_3598)\n    {\n        _3605 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3605 = _3598;\n    }\n    if (_3605)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3621;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3621 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3621 = rt_vis;\n        }\n        return _3621;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3644 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3647 = _3644.w > 0.5;\n    bool _3657;\n    if (_3647)\n    {\n        _3657 = abs(d - _3644.x) <= tol;\n    }\n    else\n    {\n        _3657 = _3647;\n    }\n    if (_3657)\n    {\n        best = min(best, mod(floor(_3644.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2864 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2871;\n    if (!_2864)\n    {\n        _2871 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2871 = _2864;\n    }\n    if (_2871)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2884 = fa_light_texel(param);\n    float _2885 = _2884.x;\n    if (_2885 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2894 = int(_2885 + 0.5);\n    int param_1 = _2894;\n    vec4 _2898 = fa_light_texel(param_1);\n    int param_2 = _2894 + 1;\n    vec4 _2903 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2906 = _2898.y;\n    if (_2906 > 0.0)\n    {\n        float _2923 = 1.0 - smoothstep(0.75 * _2906, _2906, length(world - fa_shadows[27].xyz));\n        fade = _2923;\n        if (_2923 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2898.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2947 = (_2894 + 2) + (face * 6);\n    int param_4 = _2947;\n    int param_5 = _2947 + 1;\n    int param_6 = _2947 + 3;\n    vec4 _2961 = fa_light_texel(param_6);\n    int param_7 = _2947 + 4;\n    vec4 _2966 = fa_light_texel(param_7);\n    int param_8 = _2947 + 5;\n    vec4 _2971 = fa_light_texel(param_8);\n    float _2983 = _2971.x * max(dot(_2961, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2988 = clamp(dot(n, l), 0.0, 1.0);\n    float _3011 = clamp(dot(n, _2961.xyz), -1.0, 1.0);\n    float _3030 = min(sqrt(1.0 - (_3011 * _3011)) / max(abs(dot(n, world - lpos)) / max(dot(_2961, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3033 = _2903.y;\n    float _3035;\n    if (_3033 > 0.0)\n    {\n        _3035 = _3033;\n    }\n    else\n    {\n        _3035 = 1.5 * _2983;\n    }\n    vec4 _3055 = vec4(world + (n * (_3035 * sqrt(1.0 - (_2988 * _2988)))), 1.0);\n    float _3059 = dot(_2961, _3055);\n    float _3062 = _2971.y;\n    if (_3059 < _3062)\n    {\n        return 1.0;\n    }\n    vec2 _3077 = vec2(dot(fa_light_texel(param_4), _3055), dot(fa_light_texel(param_5), _3055)) / vec2(_3059);\n    float _3079 = _3077.x;\n    bool _3082 = _3079 < _2966.x;\n    bool _3091;\n    if (!_3082)\n    {\n        _3091 = _3079 > _2966.z;\n    }\n    else\n    {\n        _3091 = _3082;\n    }\n    bool _3100;\n    if (!_3091)\n    {\n        _3100 = _3077.y < _2966.y;\n    }\n    else\n    {\n        _3100 = _3091;\n    }\n    bool _3109;\n    if (!_3100)\n    {\n        _3109 = _3077.y > _2966.w;\n    }\n    else\n    {\n        _3109 = _3100;\n    }\n    if (_3109)\n    {\n        return 1.0;\n    }\n    float _3115 = _2903.x;\n    float _3117;\n    if (_3115 > 0.0)\n    {\n        _3117 = _3115;\n    }\n    else\n    {\n        _3117 = 1.5 * _2983;\n    }\n    vec2 param_9 = _3077;\n    vec4 param_10 = _2966;\n    float param_11 = _3059 - (_3117 * (1.0 + (0.5 * _3030)));\n    float param_12 = _2983;\n    float param_13 = 1.0;\n    float param_14 = _2971.z * 0.25;\n    float param_15 = (_2983 * min(_3030, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3062, _2971.z);\n    int param_17 = int(_2898.z + 0.5);\n    float param_18 = _2898.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3677 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3683;\n    if (_3677)\n    {\n        _3683 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3683 = _3677;\n    }\n    bool _3689;\n    if (_3683)\n    {\n        _3689 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3689 = _3683;\n    }\n    if (_3689)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3701 = fa_light_texel(param);\n        float _3702 = _3701.z;\n        if (_3702 > 0.5)\n        {\n            traced = true;\n            float _3715 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3721 = ((0.00200000009499490261077880859375 * _3715) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3727 = vec4(world, 1.0);\n            float _3732 = dot(fa_mesh_fs_params[28], _3727);\n            if (_3732 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3749 = vec2(dot(fa_mesh_fs_params[26], _3727), dot(fa_mesh_fs_params[27], _3727)) / vec2(_3732);\n                float _3754 = (_3749.x * 0.5) + 0.5;\n                float _3758;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3758 = (_3749.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3758 = 0.5 - (_3749.y * 0.5);\n                }\n                bool _3774 = _3754 >= 0.0;\n                bool _3780;\n                if (_3774)\n                {\n                    _3780 = _3754 < 1.0;\n                }\n                else\n                {\n                    _3780 = _3774;\n                }\n                bool _3786;\n                if (_3780)\n                {\n                    _3786 = _3758 >= 0.0;\n                }\n                else\n                {\n                    _3786 = _3780;\n                }\n                bool _3792;\n                if (_3786)\n                {\n                    _3792 = _3758 < 1.0;\n                }\n                else\n                {\n                    _3792 = _3786;\n                }\n                if (_3792)\n                {\n                    ivec2 _3799 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3810 = clamp(ivec2(vec2(_3754, _3758) * fa_mesh_fs_params[24].zw), ivec2(0), _3799 - ivec2(1));\n                    float _3814;\n                    if (_3702 < 1.5)\n                    {\n                        _3814 = 1.0;\n                    }\n                    else\n                    {\n                        _3814 = (_3702 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3829 = texelFetch(fa_screen_tex_fa_shadow_smp, _3810, 0);\n                    bool _3832 = _3829.w > 0.5;\n                    bool _3842;\n                    if (_3832)\n                    {\n                        _3842 = abs(_3715 - _3829.x) <= _3721;\n                    }\n                    else\n                    {\n                        _3842 = _3832;\n                    }\n                    if (_3842)\n                    {\n                        best = mod(floor(_3829.z / _3814), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3810 + ivec2(-1);\n                        ivec2 param_2 = _3799;\n                        float param_3 = _3715;\n                        float param_4 = _3721;\n                        float param_5 = _3814;\n                        float param_6 = best;\n                        float _3868 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3868;\n                        ivec2 param_7 = _3810 + ivec2(0, -1);\n                        ivec2 param_8 = _3799;\n                        float param_9 = _3715;\n                        float param_10 = _3721;\n                        float param_11 = _3814;\n                        float param_12 = _3868;\n                        float _3883 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3883;\n                        ivec2 param_13 = _3810 + ivec2(1, -1);\n                        ivec2 param_14 = _3799;\n                        float param_15 = _3715;\n                        float param_16 = _3721;\n                        float param_17 = _3814;\n                        float param_18 = _3883;\n                        float _3898 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3898;\n                        ivec2 param_19 = _3810 + ivec2(-1, 0);\n                        ivec2 param_20 = _3799;\n                        float param_21 = _3715;\n                        float param_22 = _3721;\n                        float param_23 = _3814;\n                        float param_24 = _3898;\n                        float _3913 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3913;\n                        ivec2 param_25 = _3810 + ivec2(1, 0);\n                        ivec2 param_26 = _3799;\n                        float param_27 = _3715;\n                        float param_28 = _3721;\n                        float param_29 = _3814;\n                        float param_30 = _3913;\n                        float _3928 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3928;\n                        ivec2 param_31 = _3810 + ivec2(-1, 1);\n                        ivec2 param_32 = _3799;\n                        float param_33 = _3715;\n                        float param_34 = _3721;\n                        float param_35 = _3814;\n                        float param_36 = _3928;\n                        float _3943 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3943;\n                        ivec2 param_37 = _3810 + ivec2(0, 1);\n                        ivec2 param_38 = _3799;\n                        float param_39 = _3715;\n                        float param_40 = _3721;\n                        float param_41 = _3814;\n                        float param_42 = _3943;\n                        float _3958 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3958;\n                        ivec2 param_43 = _3810 + ivec2(1);\n                        ivec2 param_44 = _3799;\n                        float param_45 = _3715;\n                        float param_46 = _3721;\n                        float param_47 = _3814;\n                        float param_48 = _3958;\n                        float _3973 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3973;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3976 = !traced;\n    bool _3983;\n    if (!_3976)\n    {\n        _3983 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3983 = _3976;\n    }\n    if (_3983)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6135 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6142;\n    if (!_6135)\n    {\n        _6142 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6142 = _6135;\n    }\n    if (_6142)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6155 = fa_light_texel(param);\n    float _6156 = _6155.y;\n    float len = _6156;\n    if (_6156 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6166 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6174;\n    if (_6166)\n    {\n        _6174 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6174 = _6166;\n    }\n    vec4 _6175;\n    if (_6174)\n    {\n        _6175 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6175 = fa_mesh_fs_params[0];\n    }\n    float _6186 = length(world - _6175.xyz);\n    float _6195 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6186);\n    if (_6195 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6201 = len;\n    float _6204 = min(_6201, 0.89999997615814208984375 * dist);\n    len = _6204;\n    float _6209 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6186);\n    float _6214 = _6209 + (0.5 * _6204);\n    vec3 _6220 = world + (gn * _6209);\n    float _6222 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6283;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6237 = (float(k) + _6222) * 0.083333335816860198974609375;\n        vec3 _6245 = _6220 + (l * (_6237 * len));\n        vec4 _6251 = vec4(_6245, 1.0);\n        float _6256 = dot(fa_mesh_fs_params[28], _6251);\n        if (_6256 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6274 = vec2(dot(fa_mesh_fs_params[26], _6251), dot(fa_mesh_fs_params[27], _6251)) / vec2(_6256);\n        float _6278 = _6274.x * 0.5;\n        float _6279 = _6278 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6283 = (_6274.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6283 = 0.5 - (_6274.y * 0.5);\n        }\n        bool _6299 = _6279 < 0.0;\n        bool _6306;\n        if (!_6299)\n        {\n            _6306 = _6279 >= 1.0;\n        }\n        else\n        {\n            _6306 = _6299;\n        }\n        bool _6313;\n        if (!_6306)\n        {\n            _6313 = _6283 < 0.0;\n        }\n        else\n        {\n            _6313 = _6306;\n        }\n        bool _6320;\n        if (!_6313)\n        {\n            _6320 = _6283 >= 1.0;\n        }\n        else\n        {\n            _6320 = _6313;\n        }\n        if (_6320)\n        {\n            break;\n        }\n        vec4 _6344 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6279, _6283) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6344.w < 0.5)\n        {\n            continue;\n        }\n        float _6362 = (dot(fa_mesh_fs_params[29].xyz, _6245) + fa_mesh_fs_params[29].w) - _6344.x;\n        if ((_6362 > _6209) && (_6362 < _6214))\n        {\n            occ = max(occ, (1.0 - (_6237 * _6237)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6279, 0.5 - _6278), min(_6283, 1.0 - _6283))));\n        }\n    }\n    return 1.0 - (occ * _6195);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7045 = fa_baked_keep(param);\n    if (_7045 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7071 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11523 = _7071.color;\n    float _11524 = _7071.attenuation;\n    float _11525 = _7071.shadow;\n    bool _7074 = _7071.type == 0;\n    if (_7074 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7071.direction;\n        float _7085 = fa_shadow_factor(param_5, param_6);\n        _11525 = _7085;\n        _11523 *= _7085;\n    }\n    else\n    {\n        bool _7096 = _7071.type != 0;\n        bool _7102;\n        if (_7096)\n        {\n            _7102 = _11524 > 0.0;\n        }\n        else\n        {\n            _7102 = _7096;\n        }\n        if (_7102)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7071.direction;\n            float _7121 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11525 = _7121;\n            _11523 *= _7121;\n        }\n    }\n    bool _7131 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7137;\n    if (_7131)\n    {\n        _7137 = _11524 > 0.0;\n    }\n    else\n    {\n        _7137 = _7131;\n    }\n    if (_7137)\n    {\n        float _7144;\n        if (_7074)\n        {\n            _7144 = 1000000000.0;\n        }\n        else\n        {\n            _7144 = _7071._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7071.direction;\n        float param_18 = _7144;\n        float _7162 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11525 *= _7162;\n        _11523 *= _7162;\n    }\n    float _7175 = _11524;\n    float _7176 = _7175 * _7045;\n    _11524 = _7176;\n    vec3 _7180 = _11523;\n    vec3 _7181 = _7180 * _7045;\n    _11523 = _7181;\n    return LightSample(_7071.direction, _7181, _7176, _11525, _7071._distance, _7071.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7252 = v - (n * dot(v, n));\n    vec3 t = _7252;\n    float _7256 = dot(_7252, _7252);\n    float l2 = _7256;\n    if (_7256 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7266;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7266 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7266 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7266;\n        l2 = dot(_7266, _7266);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7653;\n    if ((j == 0) || (j == 7))\n    {\n        _7653 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7663;\n        if ((j == 3) || (j == 4))\n        {\n            _7663 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7663 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7653 = _7663;\n    }\n    float _7684;\n    if ((j == 1) || (j == 2))\n    {\n        _7684 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7693;\n        if ((j == 5) || (j == 6))\n        {\n            _7693 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7693 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7684 = _7693;\n    }\n    return (pc + (ex * _7653)) + (ey * _7684);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7301 = dot(a, a);\n    float _7305 = dot(b, b);\n    if ((_7301 < 1.0000000195414813782625560981111e-24) || (_7305 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7319 = a * inversesqrt(_7301);\n    vec3 _7324 = b * inversesqrt(_7305);\n    float _7328 = dot(_7319, _7324);\n    float _7331 = abs(_7328);\n    float g = (((((((((((0.0416471660137176513671875 * _7331) - 0.1924748718738555908203125) * _7331) + 0.4179156124591827392578125) * _7331) - 0.616057217121124267578125) * _7331) + 0.777722418308258056640625) * _7331) - 0.999542415142059326171875) * _7331) + 1.570791721343994140625;\n    if (_7328 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7328 * _7328), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7319, _7324) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7388 = a.z > 0.0;\n    bool _7392 = b.z > 0.0;\n    if (_7388 && _7392)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7388 != _7392)\n        {\n            vec3 _7427 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7427.z = 0.0;\n            if (_7388)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7427;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7427;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7427;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7427;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7476 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7502 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7528 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7554 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7476;\n    vec3 param_1 = _7502;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7502;\n    vec3 param_7 = _7528;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7528;\n    vec3 param_13 = _7554;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7554;\n    vec3 param_19 = _7476;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7722 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7740;\n    for (int k = 0; k < (2 * _7722); k++)\n    {\n        bool _7737 = k >= _7722;\n        if (_7737)\n        {\n            _7740 = k - _7722;\n        }\n        else\n        {\n            _7740 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7722 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7786 = 2 * _7740;\n            int param_4 = _7786 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7786 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7786 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7823 = bvec4(_7737);\n        vec4 param_16 = vec4(_7823.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7823.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7823.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7823.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7834 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7737)\n        {\n            vec2 _11795 = sum;\n            _11795.y = _11795.y + _7834;\n            sum = _11795;\n        }\n        else\n        {\n            vec2 _11798 = sum;\n            _11798.x = _11798.x + _7834;\n            sum = _11798;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7858 = fa_light_base(param);\n    int param_1 = _7858;\n    int param_2 = _7858 + 1;\n    int param_3 = _7858 + 2;\n    int param_4 = _7858 + 4;\n    vec4 _7880 = fa_light_texel(param_4);\n    int param_5 = _7858 + 5;\n    vec4 _7885 = fa_light_texel(param_5);\n    int param_6 = _7858 + 6;\n    vec4 _7890 = fa_light_texel(param_6);\n    float _7891 = _7890.w;\n    vec3 _7896 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7898 = _7891 < 1.5;\n    bool _7905;\n    if (_7898)\n    {\n        _7905 = dot(normalize(fa_light_texel(param_3).xyz), _7896) >= 0.0;\n    }\n    else\n    {\n        _7905 = _7898;\n    }\n    if (_7905)\n    {\n        return vec3(0.0);\n    }\n    bool _7914 = (_7891 > 0.5) && _7898;\n    float _7918 = _7914 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7921 = _7880.xyz;\n    float _7923 = _7880.w;\n    vec3 _7929 = _7885.xyz;\n    float _7931 = _7885.w;\n    vec3 up = _7929 * (_7931 * _7918);\n    float _7937;\n    if (_7914)\n    {\n        _7937 = (3.1415927410125732421875 * _7923) * _7923;\n    }\n    else\n    {\n        _7937 = (4.0 * _7923) * _7931;\n    }\n    if (_7891 > 1.5)\n    {\n        vec3 _7963 = cross(_7921, -_7896);\n        vec3 perp = _7963;\n        float _7967 = dot(_7963, _7963);\n        vec3 _7970;\n        if (_7967 > 1.0000000133514319600180897396058e-10)\n        {\n            _7970 = perp * inversesqrt(_7967);\n        }\n        else\n        {\n            _7970 = _7929;\n        }\n        perp = _7970;\n        up = _7970 * _7931;\n    }\n    float _7991 = max(_7937, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8001 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8001;\n    vec3 param_10 = n;\n    vec3 param_11 = _7896;\n    vec3 param_12 = _8001;\n    vec3 param_13 = n;\n    vec3 param_14 = _7921 * (_7923 * _7918);\n    vec3 param_15 = _8001;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8032 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8032;\n    vec2 param_21 = _8032 + vec2(64.0, 0.0);\n    vec4 _8042 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7891;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8054 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8054.x) + (((f0 * _8042.x) + ((vec3(f90) - f0) * _8042.y)) * _8054.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7896, _7896)) + _7991) / _7991) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5746 = 1.0 / alpha;\n    return ((2.0 + _5746) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5746)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5781 = max(dot(L.nc, l), 0.0);\n    float _5787 = max(dot(L.nc, h), 0.0);\n    float _5796 = ((_5787 * _5787) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5796) * _5796)) * (0.5 / max(mix((2.0 * _5781) * L.coat_ndv, _5781 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5781)) * _5781;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8091;\n    if (L.sheen_on)\n    {\n        _8091 = L.sheen_scale;\n    }\n    else\n    {\n        _8091 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8091);\n    vec3 _8104 = normalize(l + v);\n    int param = li;\n    vec3 _8115 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8124 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8104), 0.0);\n        float param_3 = _8124;\n        float param_4 = ndv;\n        result += ((L.sheen * _8115) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8124)) * _8124) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8104;\n        float param_8 = max(dot(v, _8104), 0.0);\n        result += (_8115 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5649 = tdh / at;\n    float _5653 = bdh / ab;\n    float _5665 = ((_5649 * _5649) + (_5653 * _5653)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5665) * _5665);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5849 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5853 = max(_5849 * 0.25, 1.0);\n    float _5875 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5879 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5875) * pow(sqrt(max(1.0 - (_5875 * _5875), 0.0)), _5849)) * (_5849 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5879) * pow(sqrt(max(1.0 - (_5879 * _5879), 0.0)), _5853)) * (_5853 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5926 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5939 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6005 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6005) * _6005);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5939;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5939 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5926, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5926));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4911 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4914 = _4911.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4914 * _4914, exp2((-9.27999973297119140625) * ndv)) * _4914) + _4911.y)) + _4911.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4342 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4349 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4356 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4362 = dot(bx.xyz, d);\n    float _4366 = dot(by.xyz, d);\n    float _4370 = dot(bz.xyz, d);\n    float _4376;\n    if (_4362 > 9.9999999747524270787835121154785e-07)\n    {\n        _4376 = (1.0 - _4342) / _4362;\n    }\n    else\n    {\n        float _4390;\n        if (_4362 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4390 = ((-1.0) - _4342) / _4362;\n        }\n        else\n        {\n            _4390 = 1000000015047466219876688855040.0;\n        }\n        _4376 = _4390;\n    }\n    float tx = _4376;\n    float _4407;\n    if (_4366 > 9.9999999747524270787835121154785e-07)\n    {\n        _4407 = (1.0 - _4349) / _4366;\n    }\n    else\n    {\n        float _4420;\n        if (_4366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4420 = ((-1.0) - _4349) / _4366;\n        }\n        else\n        {\n            _4420 = 1000000015047466219876688855040.0;\n        }\n        _4407 = _4420;\n    }\n    float ty = _4407;\n    float _4436;\n    if (_4370 > 9.9999999747524270787835121154785e-07)\n    {\n        _4436 = (1.0 - _4356) / _4370;\n    }\n    else\n    {\n        float _4449;\n        if (_4370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4449 = ((-1.0) - _4356) / _4370;\n        }\n        else\n        {\n            _4449 = 1000000015047466219876688855040.0;\n        }\n        _4436 = _4449;\n    }\n    float _4461 = tx;\n    float _4464 = (_4461 > 0.0) ? _4461 : 1000000015047466219876688855040.0;\n    tx = _4464;\n    float _4465 = ty;\n    float _4468 = (_4465 > 0.0) ? _4465 : 1000000015047466219876688855040.0;\n    ty = _4468;\n    float _4478 = min(_4464, min(_4468, (_4436 > 0.0) ? _4436 : 1000000015047466219876688855040.0));\n    if (_4478 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4494 = (fa_world_pos + (d * _4478)) - posw.xyz;\n    vec3 _4499;\n    if (dot(_4494, _4494) > 1.0000000133514319600180897396058e-10)\n    {\n        _4499 = normalize(_4494);\n    }\n    else\n    {\n        _4499 = d;\n    }\n    return _4499;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4174;\n    if (lv == 0)\n    {\n        _4174 = 0.0;\n    }\n    else\n    {\n        _4174 = res + 2.0;\n    }\n    float _4184;\n    if (lv == 0)\n    {\n        _4184 = 0.0;\n    }\n    else\n    {\n        _4184 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4174, _4184)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4230;\n    if (res > 64.5)\n    {\n        _4230 = 5.0;\n    }\n    else\n    {\n        _4230 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4245 = clamp(rough, 0.0, 1.0) * (_4230 - 1.0);\n    int _4252 = int(min(floor(_4245), _4230 - 2.0));\n    float _4257 = _4245 - float(_4252);\n    vec3 param = d;\n    vec2 _4261 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4252;\n    vec2 param_4 = _4261;\n    vec3 _4271 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4257 < 0.00200000009499490261077880859375)\n    {\n        return _4271;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4252 + 1;\n    vec2 param_8 = _4261;\n    return mix(_4271, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4257));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4525 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4529 = _4525 > 0.0005000000237487256526947021484375;\n    bool _4536;\n    if (_4529)\n    {\n        _4536 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4536 = _4529;\n    }\n    if (_4536)\n    {\n        float _4542 = rough * rough;\n        float _4573 = 0.60000002384185791015625 * _4542;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4542)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4573, 0.0500000007450580596923828125 + _4573, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4542 * 0.60000002384185791015625)) * _4525;\n    }\n    vec4 _4637;\n    vec4 _4658;\n    vec4 _4672;\n    vec4 _4686;\n    vec4 _4700;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4525;\n        bool _4627;\n        if (_4529)\n        {\n            _4627 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4627 = _4529;\n        }\n        bool run = _4627;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4637 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4637 = fa_mesh_fs_params[47];\n            }\n            origin = _4637.xy;\n            res = _4637.z;\n            wgt = _4637.w;\n            run = _4637.w > 0.0;\n            if (t == 1)\n            {\n                _4658 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4658 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4672 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4672 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4686 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4686 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4700 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4700 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4658;\n                vec4 param_2 = _4672;\n                vec4 param_3 = _4686;\n                vec4 param_4 = _4700;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5469 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5469, _5469) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5469), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5497;\n            if (L.aniso >= 0.0)\n            {\n                _5497 = L.b;\n            }\n            else\n            {\n                _5497 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5497, v), _5497), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5528 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5528.x) + (vec3(L.f90) * _5528.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5598 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5598.x) + _5598.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec4 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0);\n}\n\nvec4 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6465 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6469 = fa_xm_origin(param_1);\n    vec2 _6475 = (uv * _6465) - vec2(0.5);\n    vec2 _6478 = fract(_6475);\n    vec2 _6481 = floor(_6475);\n    vec2 param_2 = _6465;\n    vec2 param_3 = _6469;\n    vec2 param_4 = _6481;\n    vec2 param_5 = _6465;\n    vec2 param_6 = _6469;\n    vec2 param_7 = _6481 + vec2(1.0, 0.0);\n    vec2 param_8 = _6465;\n    vec2 param_9 = _6469;\n    vec2 param_10 = _6481 + vec2(0.0, 1.0);\n    vec2 param_11 = _6465;\n    vec2 param_12 = _6469;\n    vec2 param_13 = _6481 + vec2(1.0);\n    vec4 _6523 = vec4(_6478.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6523), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6523), vec4(_6478.y));\n}\n\nvec4 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6542 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6546 = clamp(lod, 0.0, _6542);\n    int _6550 = int(floor(_6546));\n    int param = _6550;\n    vec2 param_1 = uv;\n    vec4 c = fa_xm_level(param, param_1);\n    float _6560 = float(_6550);\n    float _6561 = _6546 - _6560;\n    bool _6563 = _6561 > 0.001000000047497451305389404296875;\n    bool _6570;\n    if (_6563)\n    {\n        _6570 = _6560 < _6542;\n    }\n    else\n    {\n        _6570 = _6563;\n    }\n    if (_6570)\n    {\n        int param_2 = _6550 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec4(_6561));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6596 = fa_env_brdf(param, param_1);\n    vec3 _6620 = ((vec3(1.0) - clamp((f0 * _6596.x) + (vec3(f90) * _6596.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6620;\n    float _6626 = max(s.thickness, 0.0);\n    bool _6631 = _6626 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6631)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6626);\n    }\n    bool _6656 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6662;\n    if (_6656)\n    {\n        _6662 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6662 = _6656;\n    }\n    bool _6669;\n    if (!_6662)\n    {\n        _6669 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6669 = _6662;\n    }\n    if (_6669)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6684 = vec4(fa_world_pos, 1.0);\n    float _6689 = dot(fa_mesh_fs_params[28], _6684);\n    vec2 uv0 = vec2(0.5);\n    if (_6689 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6707 = vec2(dot(fa_mesh_fs_params[26], _6684), dot(fa_mesh_fs_params[27], _6684)) / vec2(_6689);\n        float _6715;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6715 = (_6707.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6715 = 0.5 - (_6707.y * 0.5);\n        }\n        uv0 = vec2((_6707.x * 0.5) + 0.5, _6715);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6736 = fa_xm_size(param_2);\n        vec2 _6744 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6736);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6744), 0).w > 0.5)\n        {\n            int _6764 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6787 = abs(dx) > _6764;\n                    bool _6795;\n                    if (!_6787)\n                    {\n                        _6795 = abs(dy) > _6764;\n                    }\n                    else\n                    {\n                        _6795 = _6787;\n                    }\n                    if (_6795)\n                    {\n                        continue;\n                    }\n                    vec4 _6816 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6744 + vec2(float(dx), float(dy)), vec2(0.0), _6736 - vec2(1.0))), 0);\n                    if (_6816.w > 0.5)\n                    {\n                        acc += _6816.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6620 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6631)\n    {\n        vec4 _6864 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6626), 1.0);\n        float _6869 = dot(fa_mesh_fs_params[28], _6864);\n        uv = vec2(0.5);\n        if (_6869 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6886 = vec2(dot(fa_mesh_fs_params[26], _6864), dot(fa_mesh_fs_params[27], _6864)) / vec2(_6869);\n            float _6894;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6894 = (_6886.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6894 = 0.5 - (_6886.y * 0.5);\n            }\n            uv = vec2((_6886.x * 0.5) + 0.5, _6894);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    vec4 _6928 = fa_xm_sample(param_3, param_4);\n    bool _6932 = fa_mesh_fs_params[30].w > 1.10000002384185791015625;\n    bool _6938;\n    if (_6932)\n    {\n        _6938 = fa_mesh_fs_params[30].w < 1.5;\n    }\n    else\n    {\n        _6938 = _6932;\n    }\n    if (_6938)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)) * (1.0 - clamp(_6928.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _6928.xyz;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3371 = int(fa_shadows[25].x + 0.5);\n    float _3381 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3386 = _3371 > 0;\n    bool _3395;\n    if (_3386)\n    {\n        int param = _3371 - 1;\n        _3395 = _3381 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3395 = _3386;\n    }\n    if (_3395)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3401 = _3371 > 1;\n        bool _3408;\n        if (_3401)\n        {\n            _3408 = _3381 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3408 = _3401;\n        }\n        if (_3408)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3414 = _3371 > 2;\n        bool _3421;\n        if (_3414)\n        {\n            _3421 = _3381 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3421 = _3414;\n        }\n        if (_3421)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3427 = _3371 > 3;\n        bool _3434;\n        if (_3427)\n        {\n            _3434 = _3381 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3434 = _3427;\n        }\n        if (_3434)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8262 = ivec2(frag) & ivec2(3);\n    int _8265 = _8262.x;\n    int _8268 = _8262.y;\n    int _8269 = _8268 & 1;\n    int _8282 = _8268 >> 1;\n    return (float((4 * ((2 * ((_8265 & 1) ^ _8269)) + _8269)) + ((2 * ((_8265 >> 1) ^ _8282)) + _8282)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8305 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8305)\n    {\n        vec3 param = c;\n        vec3 _8310 = fa_linear_to_srgb(param);\n        c = _8310;\n    }\n    float _8315 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8320;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8330;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8330 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8330 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8330, 0.0);\n        _8320 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8320 = 0.5;\n    }\n    c = floor((c * _8315) + vec3(_8320)) / vec3(_8315);\n    if (_8305)\n    {\n        vec3 param_2 = c;\n        vec3 _8360 = fa_srgb_to_linear(param_2);\n        c = _8360;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11044 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11044 = -_11044;\n    }\n    vec2 param = fa_uv;\n    vec2 _10177 = fa_retro_uv(param);\n    bool _10184 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10192;\n    if (_10184)\n    {\n        _10192 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10192 = _10184;\n    }\n    vec4 _10193;\n    if (_10192)\n    {\n        _10193 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10193 = fa_mesh_fs_params[0];\n    }\n    vec3 _10205 = normalize(_10193.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing);\n    Surface _10213 = fa_standard_surface(param_2);\n    vec3 _11075 = _10213.albedo;\n    float _11076 = _10213.alpha;\n    vec3 _11077 = _10213.normal;\n    float _11078 = _10213.metallic;\n    float _11079 = _10213.roughness;\n    float _11080 = _10213.occlusion;\n    vec3 _11081 = _10213.emission;\n    float _11082 = _10213.clearcoat;\n    float _11083 = _10213.clearcoat_roughness;\n    vec3 _11084 = _10213.sheen_color;\n    float _11085 = _10213.sheen_roughness;\n    float _11086 = _10213.anisotropy;\n    float _11087 = _10213.anisotropy_rotation;\n    float _11088 = _10213.specular;\n    float _11089 = _10213.ior;\n    vec3 _11090 = _10213.specular_color;\n    float _11091 = _10213.transmission;\n    float _11092 = _10213.thickness;\n    vec3 _11093 = _10213.attenuation_color;\n    float _11094 = _10213.attenuation_distance;\n    float _11095 = _10213.hair;\n    float _11096 = _10213.hair_shift;\n    float _11097 = _10213.hair_secondary_shift;\n    vec3 _11098 = _10213.hair_secondary_color;\n    float _11099 = _10213.hair_wrap;\n    vec2 _11100 = _10213.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing);\n    Surface param_4 = _10213;\n    surface(param_3, param_4);\n    _11075 = param_4.albedo;\n    _11076 = param_4.alpha;\n    _11077 = param_4.normal;\n    _11078 = param_4.metallic;\n    _11079 = param_4.roughness;\n    _11080 = param_4.occlusion;\n    _11081 = param_4.emission;\n    _11082 = param_4.clearcoat;\n    _11083 = param_4.clearcoat_roughness;\n    _11084 = param_4.sheen_color;\n    _11085 = param_4.sheen_roughness;\n    _11086 = param_4.anisotropy;\n    _11087 = param_4.anisotropy_rotation;\n    _11088 = param_4.specular;\n    _11089 = param_4.ior;\n    _11090 = param_4.specular_color;\n    _11091 = param_4.transmission;\n    _11092 = param_4.thickness;\n    _11093 = param_4.attenuation_color;\n    _11094 = param_4.attenuation_distance;\n    _11095 = param_4.hair;\n    _11096 = param_4.hair_shift;\n    _11097 = param_4.hair_secondary_shift;\n    _11098 = param_4.hair_secondary_color;\n    _11099 = param_4.hair_wrap;\n    _11100 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11044;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11075 = param_7;\n    _11077 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100);\n        vec3 param_10 = _11044;\n        fa_apply_weather(param_9, param_10);\n        _11075 = param_9.albedo;\n        _11076 = param_9.alpha;\n        _11077 = param_9.normal;\n        _11078 = param_9.metallic;\n        _11079 = param_9.roughness;\n        _11080 = param_9.occlusion;\n        _11081 = param_9.emission;\n        _11082 = param_9.clearcoat;\n        _11083 = param_9.clearcoat_roughness;\n        _11084 = param_9.sheen_color;\n        _11085 = param_9.sheen_roughness;\n        _11086 = param_9.anisotropy;\n        _11087 = param_9.anisotropy_rotation;\n        _11088 = param_9.specular;\n        _11089 = param_9.ior;\n        _11090 = param_9.specular_color;\n        _11091 = param_9.transmission;\n        _11092 = param_9.thickness;\n        _11093 = param_9.attenuation_color;\n        _11094 = param_9.attenuation_distance;\n        _11095 = param_9.hair;\n        _11096 = param_9.hair_shift;\n        _11097 = param_9.hair_secondary_shift;\n        _11098 = param_9.hair_secondary_color;\n        _11099 = param_9.hair_wrap;\n        _11100 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11075;\n    }\n    else\n    {\n        vec3 _10265 = normalize(_11077);\n        float _10272 = clamp(_11078, 0.0, 1.0);\n        float _10276 = clamp(_11079, 0.0500000007450580596923828125, 1.0);\n        float _10280 = _10276 * _10276;\n        float _10284 = _10280 * _10280;\n        float _10289 = max(dot(_10265, _10205), 9.9999997473787516355514526367188e-05);\n        float _10295 = 1.0 - _10272;\n        float _10296 = clamp(_11091, 0.0, 1.0) * _10295;\n        vec3 _10305 = (_11075 * _10295) * (1.0 - _10296);\n        vec3 _10312 = mix(vec3(0.039999999105930328369140625), _11075, vec3(_10272));\n        vec3 f0 = _10312;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11044, fa_world_tangent, _10177, fa_vertex_color, _10205, gl_FrontFacing);\n        Surface param_12 = Surface(_11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100);\n        vec3 param_13 = _10265;\n        vec3 param_14 = _10205;\n        float param_15 = _10272;\n        float param_16 = _10276;\n        vec3 param_17 = _10312;\n        FaLayers _10328 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10265;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10305) * _11080;\n        if (_10328.on)\n        {\n            lit *= _10328.base_scale;\n        }\n        int _10350 = fa_cl_ndir + fa_cl_local;\n        float _10438;\n        for (int ln = 0; ln < _10350; ln++)\n        {\n            int param_19 = ln;\n            int _10363 = fa_cl_light(param_19);\n            int param_20 = _10363;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11044;\n            bool _10376 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10383;\n            if (_10376)\n            {\n                int param_21 = _10363;\n                _10383 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _10383 = _10376;\n            }\n            if (_10383)\n            {\n                int param_22 = _10363;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11044;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10363;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _10402 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10409 = dot(_10265, _10402.direction);\n            float _10410 = max(_10409, 0.0);\n            float _10416 = _10402.attenuation * _10402.shadow;\n            vec3 _10421 = normalize(_10402.direction + _10205);\n            float _10426 = max(dot(_10265, _10421), 0.0);\n            float _10431 = max(dot(_10205, _10421), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10328.on)\n                {\n                    _10438 = _10328.f90;\n                }\n                else\n                {\n                    _10438 = 1.0;\n                }\n                int param_28 = _10363;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10265;\n                vec3 param_31 = _10205;\n                vec3 param_32 = _10305;\n                vec3 param_33 = f0;\n                float param_34 = _10438;\n                float param_35 = _10276;\n                float param_36 = _10289;\n                float param_37 = _10416;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10328.on)\n                {\n                    FaLayers param_38 = _10328;\n                    vec3 param_39 = area;\n                    int param_40 = _10363;\n                    vec3 param_41 = _10265;\n                    vec3 param_42 = _10205;\n                    vec3 param_43 = _10402.direction;\n                    float param_44 = _10289;\n                    float param_45 = _10416;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10328.on)\n                {\n                    FaLayers param_46 = _10328;\n                    vec3 param_47 = _10305;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10265;\n                    vec3 param_50 = _10205;\n                    vec3 param_51 = _10402.direction;\n                    vec3 param_52 = _10421;\n                    float param_53 = _10410;\n                    float param_54 = _10289;\n                    float param_55 = _10426;\n                    float param_56 = _10431;\n                    float param_57 = _10280;\n                    float param_58 = _10284;\n                    int param_59 = _10363;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10416));\n                }\n                else\n                {\n                    float _10540 = ((_10426 * _10426) * (_10284 - 1.0)) + 1.0;\n                    int param_60 = _10363;\n                    lit += (((_10305 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10431, 5.0))) * (((_10284 / ((3.1415927410125732421875 * _10540) * _10540)) * (0.5 / max(mix((2.0 * _10410) * _10289, _10410 + _10289, _10280), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10410))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10410 * _10416));\n                }\n            }\n            if (_10376 && (!fa_light_is_area))\n            {\n                float _10608 = clamp(-_10409, 0.0, 1.0);\n                if (_10608 > 0.0)\n                {\n                    int param_61 = _10363;\n                    lit += (((_10305 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10416 * _10608) * pow(clamp(dot(_10205, -_10402.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10328;\n        vec3 param_63 = _10265;\n        vec3 param_64 = _10205;\n        vec3 param_65 = f0;\n        float param_66 = _10276;\n        float param_67 = _11080;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10296 > 0.0)\n        {\n            float _10669;\n            if (_10328.on)\n            {\n                _10669 = _10328.f90;\n            }\n            else\n            {\n                _10669 = 1.0;\n            }\n            float _10677;\n            if (_10328.on)\n            {\n                _10677 = _10328.base_scale;\n            }\n            else\n            {\n                _10677 = 1.0;\n            }\n            Surface param_68 = Surface(_11075, _11076, _11077, _11078, _11079, _11080, _11081, _11082, _11083, _11084, _11085, _11086, _11087, _11088, _11089, _11090, _11091, _11092, _11093, _11094, _11095, _11096, _11097, _11098, _11099, _11100);\n            vec3 param_69 = _10265;\n            vec3 param_70 = _10205;\n            float param_71 = _10276;\n            vec3 param_72 = f0;\n            float param_73 = _10669;\n            float param_74 = _10677;\n            float param_75 = _10296;\n            float param_76 = fa_tr_blend;\n            vec3 _10701 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10701;\n        }\n        result = lit;\n    }\n    vec3 _10708 = result;\n    vec3 _10709 = _10708 + _11081;\n    result = _10709;\n    vec3 param_77 = _10709;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10718 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10725;\n    if (!_10718)\n    {\n        _10725 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10725 = _10718;\n    }\n    if (_10725)\n    {\n        bool _10741;\n        if (_10184)\n        {\n            _10741 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10741 = _10184;\n        }\n        vec4 _10742;\n        if (_10741)\n        {\n            _10742 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10742 = fa_mesh_fs_params[0];\n        }\n        vec3 _10752 = fa_world_pos - _10742.xyz;\n        float _10758 = dot(_10752, fa_mesh_fs_params[9].xyz);\n        bool _10762 = fa_mesh_fs_params[9].w > 0.5;\n        float _10763;\n        if (_10762)\n        {\n            _10763 = _10758;\n        }\n        else\n        {\n            _10763 = length(_10752);\n        }\n        float _10775 = _10763 - fa_mesh_fs_params[8].x;\n        if (_10775 > 0.0)\n        {\n            float _10784 = fa_mesh_fs_params[7].w * _10775;\n            float tau = _10784 * _10784;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10800;\n                if (_10762)\n                {\n                    _10800 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10758);\n                }\n                else\n                {\n                    bool _10820;\n                    if (_10184)\n                    {\n                        _10820 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10820 = _10184;\n                    }\n                    vec4 _10821;\n                    if (_10820)\n                    {\n                        _10821 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10821 = fa_mesh_fs_params[0];\n                    }\n                    _10800 = _10821.y;\n                }\n                float _10840 = mix(_10800, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10763, 0.0, 1.0));\n                float _10844 = fa_world_pos.y - _10840;\n                float _10849 = _10840 - fa_mesh_fs_params[8].z;\n                float _10854 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10857 = _10849 <= 0.0;\n                bool _10858 = !_10857;\n                bool _10864;\n                if (_10858)\n                {\n                    _10864 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10864 = _10857;\n                }\n                float _10865;\n                if (_10864)\n                {\n                    _10865 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10865 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10849, 80.0));\n                }\n                bool _10892;\n                if (_10858)\n                {\n                    _10892 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10892 = _10857;\n                }\n                float _10893;\n                if (_10892)\n                {\n                    _10893 = fa_mesh_fs_params[8].y * _10849;\n                }\n                else\n                {\n                    _10893 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10849, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10918 = _10854 <= 0.0;\n                bool _10925;\n                if (!_10918)\n                {\n                    _10925 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10925 = _10918;\n                }\n                float _10926;\n                if (_10925)\n                {\n                    _10926 = fa_mesh_fs_params[8].y * _10854;\n                }\n                else\n                {\n                    _10926 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10854, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10953;\n                if (abs(_10844) < 0.001000000047497451305389404296875)\n                {\n                    _10953 = _10865;\n                }\n                else\n                {\n                    _10953 = (_10926 - _10893) / _10844;\n                }\n                tau += (_10775 * max(_10953, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10763 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _11001 = fa_tr_blend;\n    float _11004 = max(_11001, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _11004;\n    if (_11004 > 0.0)\n    {\n        float _11010 = 1.0 - fa_tr_blend;\n        result /= vec3(_11010);\n        _11076 *= _11010;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11027 = fa_retro_depth(param_79);\n        result = _11027;\n    }\n    fa_frag_color = vec4(result, _11076);\n}\n\n",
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
            "inst_name": "_715",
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
            "inst_name": "_2412",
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
            "inst_name": "_715",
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
            "inst_name": "_2412",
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
            "inst_name": "_715",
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
            "inst_name": "_2412",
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
            "inst_name": "_715",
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
            "inst_name": "_2412",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _223;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _223 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _223 = uv;\n    }\n    return _223;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _201 = fa_linear_to_srgb(param);\n        c = _201;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _210 = fa_srgb_to_linear(param_1);\n            c = _210;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _93 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _121 = normalize(((_93 * m.x) + ((cross(_68, _93) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _124;\n    if (i.front_facing)\n    {\n        _124 = _121;\n    }\n    else\n    {\n        _124 = -_121;\n    }\n    return _124;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _276 = fa_tex_fix(param_2, param_3);\n    vec4 _991 = base_t;\n    _991.x = _276.x;\n    _991.y = _276.y;\n    _991.z = _276.z;\n    base_t = _991;\n    vec4 _291 = (_991 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _934 = i.world_normal;\n    vec2 _957 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _329 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_329 * 2.0) - vec3(1.0);\n        bool _337 = fa_mesh_fs_params[57].w > 0.5;\n        bool _344;\n        if (_337)\n        {\n            _344 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _344 = _337;\n        }\n        if (_344)\n        {\n            _957 = m.xy;\n        }\n        else\n        {\n            vec3 _353 = m;\n            vec2 _355 = _353.xy * fa_mesh_fs_params[6].x;\n            vec3 _999 = _353;\n            _999.x = _355.x;\n            _999.y = _355.y;\n            m = _999;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _999;\n            _934 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _386 = fa_tex_fix(param_12, param_13);\n    vec4 _1002 = mrt;\n    _1002.x = _386.x;\n    _1002.y = _386.y;\n    _1002.z = _386.z;\n    mrt = _1002;\n    vec4 _418 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _418.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _430 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _462 = fa_tex_fix(param_20, param_21);\n    float _939 = fa_mesh_fs_params[20].x;\n    float _940 = fa_mesh_fs_params[20].y;\n    float _943 = fa_mesh_fs_params[20].z;\n    float _942 = fa_mesh_fs_params[21].w;\n    float _945 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _939 *= _430.y;\n            _940 *= _430.z;\n            _942 *= _418.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _943 *= mrt.x;\n            _945 *= mrt.w;\n        }\n    }\n    return Surface(_291.xyz, _291.w, _934, clamp(fa_mesh_fs_params[5].x * _386.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _386.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_430.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _462), _939, _940, fa_mesh_fs_params[21].xyz, _942, _943, fa_mesh_fs_params[20].w, _945, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _957);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _805 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _805 = -_805;\n    }\n    vec2 param = fa_uv;\n    vec2 _632 = fa_retro_uv(param);\n    bool _640 = fa_mesh_fs_params[65].x > 0.0;\n    bool _648;\n    if (_640)\n    {\n        _648 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _648 = _640;\n    }\n    vec4 _649;\n    if (_648)\n    {\n        _649 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _649 = fa_mesh_fs_params[0];\n    }\n    vec3 _662 = normalize(_649.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _805, fa_world_tangent, _632, fa_vertex_color, _662, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _805, fa_world_tangent, _632, fa_vertex_color, _662, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _677 = normalize(param_3.normal);\n    vec3 _692 = normalize(vec3(dot(fa_pre_r0, _677), dot(fa_pre_r1, _677), dot(fa_pre_r2, _677)));\n    float _704 = _692.z;\n    vec2 e = _692.xy / vec2((abs(_692.x) + abs(_692.y)) + abs(_704));\n    if (_704 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _747 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _754;\n    if (_747)\n    {\n        _754 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _754 = _747;\n    }\n    if (_754)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_218",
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
            "inst_name": "_218",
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
            "inst_name": "_218",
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
            "inst_name": "_218",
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
