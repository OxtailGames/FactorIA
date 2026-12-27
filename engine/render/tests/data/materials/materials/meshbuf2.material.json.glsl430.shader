{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ced0b3934f660b261f23c4c8a6bd15a0e58f9f94832ed49a9e60d18c6d0d304e",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6510[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nstruct points_item\n{\n    vec4 pos;\n    vec4 tint;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 3, std430) readonly buffer fa_points_buf\n{\n    points_item data[];\n} points;\n\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9786;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9786 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9786 = uv;\n    }\n    return _9786;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1795 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1802;\n    if (!_1795)\n    {\n        _1802 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1802 = _1795;\n    }\n    bool _1810;\n    if (!_1802)\n    {\n        _1810 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1810 = _1802;\n    }\n    bool _1817;\n    if (!_1810)\n    {\n        _1817 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1817 = _1810;\n    }\n    bool _1824;\n    if (!_1817)\n    {\n        _1824 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1824 = _1817;\n    }\n    if (_1824)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1834 = vec4(world_pos, 1.0);\n    float _1840 = dot(fa_mesh_fs_params[16], _1834);\n    if (!(_1840 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1862 = vec2(dot(fa_mesh_fs_params[14], _1834), dot(fa_mesh_fs_params[15], _1834)) / vec2(_1840);\n    int _1866 = int(fa_mesh_fs_params[18].x);\n    int _1870 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1870) + clamp(int(floor(((_1862.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1870 - 1)) * _1866)) + clamp(int(floor(((_1862.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1866 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1946 = fa_cluster_texel(param);\n    return ivec2(int(_1946.x), int(_1946.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8490 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8493 = fwidth(_8490);\n    bool _8496 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8503;\n    if (!_8496)\n    {\n        _8503 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8503 = _8496;\n    }\n    if (_8503)\n    {\n        fa_rt_slope = min(1.5 * _8493, 0.100000001490116119384765625 * _8490);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8518 = fa_cluster_lookup(param);\n    fa_cl_slot = _8518.x;\n    fa_cl_local = _8518.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9770 = fa_linear_to_srgb(param);\n        c = _9770;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9778 = fa_srgb_to_linear(param_1);\n            c = _9778;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _652;\n    if (i.front_facing)\n    {\n        _652 = i.world_normal;\n    }\n    else\n    {\n        _652 = -i.world_normal;\n    }\n    vec3 _676 = normalize(i.world_tangent.xyz - (_652 * dot(_652, i.world_tangent.xyz)));\n    vec3 _703 = normalize(((_676 * m.x) + ((cross(_652, _676) * i.world_tangent.w) * m.y)) + (_652 * m.z));\n    vec3 _706;\n    if (i.front_facing)\n    {\n        _706 = _703;\n    }\n    else\n    {\n        _706 = -_703;\n    }\n    return _706;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9932 = fa_tex_fix(param_2, param_3);\n    vec4 _13441 = base_t;\n    _13441.x = _9932.x;\n    _13441.y = _9932.y;\n    _13441.z = _9932.z;\n    base_t = _13441;\n    vec4 _9946 = (_13441 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13112 = i.world_normal;\n    vec2 _13135 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9981 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9981 * 2.0) - vec3(1.0);\n        bool _9988 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9995;\n        if (_9988)\n        {\n            _9995 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9995 = _9988;\n        }\n        if (_9995)\n        {\n            _13135 = m.xy;\n        }\n        else\n        {\n            vec3 _10004 = m;\n            vec2 _10006 = _10004.xy * fa_mesh_fs_params[6].x;\n            vec3 _13449 = _10004;\n            _13449.x = _10006.x;\n            _13449.y = _10006.y;\n            m = _13449;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13449;\n            _13112 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10036 = fa_tex_fix(param_12, param_13);\n    vec4 _13452 = mrt;\n    _13452.x = _10036.x;\n    _13452.y = _10036.y;\n    _13452.z = _10036.z;\n    mrt = _13452;\n    vec4 _10066 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10066.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10077 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10109 = fa_tex_fix(param_20, param_21);\n    float _13117 = fa_mesh_fs_params[20].x;\n    float _13118 = fa_mesh_fs_params[20].y;\n    float _13121 = fa_mesh_fs_params[20].z;\n    float _13120 = fa_mesh_fs_params[21].w;\n    float _13123 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13117 *= _10077.y;\n            _13118 *= _10077.z;\n            _13120 *= _10066.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13121 *= mrt.x;\n            _13123 *= mrt.w;\n        }\n    }\n    return Surface(_9946.xyz, _9946.w, _13112, clamp(fa_mesh_fs_params[5].x * _10036.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10036.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10077.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10109), _13117, _13118, fa_mesh_fs_params[21].xyz, _13120, _13121, fa_mesh_fs_params[20].w, _13123, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13135);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * points.data[0].tint.w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2026 = rect.zw - rect.xy;\n    vec2 _2030 = _2026 * atlas;\n    vec2 _2034 = ddx * _2030;\n    vec2 _2038 = ddy * _2030;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2026), clamp(0.5 * log2(max(max(dot(_2034, _2034), dot(_2038, _2038)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2071 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2078;\n    if (!_2071)\n    {\n        _2078 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2078 = _2071;\n    }\n    if (_2078)\n    {\n        return;\n    }\n    vec3 _2084 = dFdx(world_pos);\n    vec3 _2087 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2091 = fa_cluster_texel(param);\n    int _2095 = int(_2091.w);\n    if (_2095 < 1)\n    {\n        return;\n    }\n    int _2105 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2105;\n    vec4 _2109 = fa_light_texel(param_1);\n    vec2 _2112 = _2109.yz;\n    int _2116 = int(_2109.w);\n    int param_2 = _2105 + 1;\n    vec4 _2121 = fa_light_texel(param_2);\n    float _2122 = _2121.x;\n    int _2128 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2132 = int(_2091.z);\n    vec3 _2397;\n    for (int k = 0; k < _2095; k++)\n    {\n        int _2145 = _2132 + k;\n        int param_3 = _2116 + (_2145 >> 2);\n        int _2162 = (_2105 + 2) + (int(fa_light_texel(param_3)[_2145 & 3]) * 7);\n        int param_4 = _2162 + 6;\n        vec4 _2167 = fa_light_texel(param_4);\n        if (((int(_2167.w + 0.5) >> _2128) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2162;\n        vec4 _2182 = fa_light_texel(param_5);\n        int param_6 = _2162 + 1;\n        vec4 _2187 = fa_light_texel(param_6);\n        int param_7 = _2162 + 2;\n        vec4 _2192 = fa_light_texel(param_7);\n        vec3 _2195 = _2182.xyz;\n        float _2200 = dot(_2195, world_pos) + _2182.w;\n        vec3 _2202 = _2187.xyz;\n        float _2207 = dot(_2202, world_pos) + _2187.w;\n        vec3 _2209 = _2192.xyz;\n        float _2214 = dot(_2209, world_pos) + _2192.w;\n        bool _2219 = abs(_2200) > 0.5;\n        bool _2227;\n        if (!_2219)\n        {\n            _2227 = abs(_2207) > 0.5;\n        }\n        else\n        {\n            _2227 = _2219;\n        }\n        bool _2235;\n        if (!_2227)\n        {\n            _2235 = abs(_2214) > 0.5;\n        }\n        else\n        {\n            _2235 = _2227;\n        }\n        if (_2235)\n        {\n            continue;\n        }\n        float _2250 = clamp(dot(geo_normal, normalize(_2209)) * _2167.z, 0.0, 1.0);\n        if (_2250 <= 0.0)\n        {\n            continue;\n        }\n        float _2270 = (clamp((0.5 - abs(_2214)) * 10.0, 0.0, 1.0) * _2250) * _2167.x;\n        vec2 _2278 = vec2(_2200 + 0.5, 0.5 - _2207);\n        vec2 _2288 = vec2(dot(_2195, _2084), dot(_2202, _2084));\n        vec2 _2298 = vec2(dot(_2195, _2087), dot(_2202, _2087));\n        int param_8 = _2162 + 5;\n        vec4 _2303 = fa_light_texel(param_8);\n        int param_9 = _2162 + 3;\n        vec4 _2308 = fa_light_texel(param_9);\n        int param_10 = _2162 + 4;\n        vec4 _2313 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2303.xyz;\n        bool _2323 = _2308.z > _2308.x;\n        if (_2323)\n        {\n            vec4 param_11 = _2308;\n            vec2 param_12 = _2278;\n            vec2 param_13 = _2112;\n            vec2 param_14 = _2288;\n            vec2 param_15 = _2298;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2122 > 0.5) && (_2122 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2349 = fa_dc_to_linear(param_16);\n                vec4 _13213 = tx;\n                _13213.x = _2349.x;\n                _13213.y = _2349.y;\n                _13213.z = _2349.z;\n                tx = _13213;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2270 * tex_a) * _2303.w, 0.0, 1.0)));\n        if (_2313.z > _2313.x)\n        {\n            vec4 param_17 = _2313;\n            vec2 param_18 = _2278;\n            vec2 param_19 = _2112;\n            vec2 param_20 = _2288;\n            vec2 param_21 = _2298;\n            vec4 _2393 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2122 > 1.5)\n            {\n                vec3 param_22 = _2393.xyz;\n                vec3 _2403 = fa_dc_to_srgb(param_22);\n                _2397 = _2403;\n            }\n            else\n            {\n                _2397 = _2393.xyz;\n            }\n            vec3 _2412 = (_2397 * 2.0) - vec3(1.0);\n            vec2 _2417 = _2412.xy * _2167.y;\n            vec3 _2439 = (normalize(_2195) * _2417.x) + (normalize(_2202) * _2417.y);\n            vec3 _2442 = normalize(normal);\n            normal = normalize(mix(_2442, normalize((_2442 * max(_2412.z, 0.0500000007450580596923828125)) + (_2439 - (_2442 * dot(_2442, _2439)))), vec3(clamp(_2270 * (_2323 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10438 = ix < org.x;\n    bool _10447;\n    if (!_10438)\n    {\n        _10447 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10447 = _10438;\n    }\n    bool _10455;\n    if (!_10447)\n    {\n        _10455 = iz < org.y;\n    }\n    else\n    {\n        _10455 = _10447;\n    }\n    bool _10464;\n    if (!_10455)\n    {\n        _10464 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10464 = _10455;\n    }\n    if (_10464)\n    {\n        return 0.0;\n    }\n    int _10474 = ((ix & 31) * 32) + (iz & 31);\n    int _10479 = base + (_10474 >> 2);\n    vec4 _10490 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10479 & 1023, _10479 >> 10), 0);\n    int _10493 = _10474 & 3;\n    float _10497;\n    if (_10493 == 0)\n    {\n        _10497 = _10490.x;\n    }\n    else\n    {\n        float _10505;\n        if (_10493 == 1)\n        {\n            _10505 = _10490.y;\n        }\n        else\n        {\n            float _10513;\n            if (_10493 == 2)\n            {\n                _10513 = _10490.z;\n            }\n            else\n            {\n                _10513 = _10490.w;\n            }\n            _10505 = _10513;\n        }\n        _10497 = _10505;\n    }\n    return float(y < (_10497 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10543 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10548 = _10543.xz - vec2(0.5);\n    vec2 _10551 = floor(_10548);\n    vec2 _10555 = _10548 - _10551;\n    int _10559 = int(_10551.x);\n    int _10563 = int(_10551.y);\n    int _10567 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10575 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10559;\n    int param_1 = _10563;\n    float _10583 = _10543.y;\n    float param_2 = _10583;\n    int param_3 = _10567;\n    ivec2 param_4 = _10575;\n    int _10591 = _10559 + 1;\n    int param_5 = _10591;\n    int param_6 = _10563;\n    float param_7 = _10583;\n    int param_8 = _10567;\n    ivec2 param_9 = _10575;\n    int _10605 = _10563 + 1;\n    int param_10 = _10559;\n    int param_11 = _10605;\n    float param_12 = _10583;\n    int param_13 = _10567;\n    ivec2 param_14 = _10575;\n    int param_15 = _10591;\n    int param_16 = _10605;\n    float param_17 = _10583;\n    int param_18 = _10567;\n    ivec2 param_19 = _10575;\n    float _10635 = _10555.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10635), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10635), _10555.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10225 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10235 = _10225 + vec3(dot(_10225, _10225.yzx + vec3(33.3300018310546875)));\n    return fract((_10235.x + _10235.y) * _10235.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10249 = floor(p);\n    vec2 _10252 = fract(p);\n    vec2 _10260 = (_10252 * _10252) * (vec2(3.0) - (_10252 * 2.0));\n    vec2 _10265 = mod(_10249, vec2(period));\n    vec2 _10272 = mod(_10249 + vec2(1.0), vec2(period));\n    vec2 param = _10265;\n    vec2 param_1 = vec2(_10272.x, _10265.y);\n    float _10284 = _10260.x;\n    vec2 param_2 = vec2(_10265.x, _10272.y);\n    vec2 param_3 = _10272;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10284), mix(fa_hash21(param_2), fa_hash21(param_3), _10284), _10260.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10327 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10327 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10335 = xz * 3.0;\n    vec2 _10341 = mod(floor(_10335), vec2(3840.0));\n    vec2 param = _10341 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10359 = fract(_10335) - vec2(0.5);\n    vec2 param_1 = _10341 + vec2(3.0);\n    vec2 param_2 = _10341 + vec2(29.0);\n    vec2 _10377 = _10359 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10341 + vec2(17.0);\n    float _10389 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10392 = length(_10377);\n    float _10397 = _10392 - (_10389 * 0.3499999940395355224609375);\n    return (_10377 / vec2(max(_10392, 9.9999997473787516355514526367188e-05))) * ((sin(_10397 * 70.0) * (((1.0 - _10389) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10397)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10359.x), abs(_10359.y))))) * _10327);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10651 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10651;\n    float _10655 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10655;\n    float _10659 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10659;\n    if (((_10651 <= 0.0) && (_10655 <= 0.0)) && (_10659 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10677 = 1.0 - fa_shelter(param);\n    float _10679 = wet;\n    float _10680 = _10679 * _10677;\n    wet = _10680;\n    float _10682 = snow;\n    float _10683 = _10682 * _10677;\n    snow = _10683;\n    float _10685 = pud;\n    float _10686 = _10685 * _10677;\n    pud = _10686;\n    if (((_10680 <= 0.0) && (_10683 <= 0.0)) && (_10686 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10701 = s.normal;\n    float _10705 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10701).y);\n    float _10708 = s.metallic;\n    float _10710 = 1.0 - clamp(_10708, 0.0, 1.0);\n    float _10714 = 1.0 - _10705;\n    float _10715 = wet * _10714;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10715) * _10710));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10715);\n    float _10738 = (0.300000011920928955078125 * _10715) * _10710;\n    if (_10738 > s.clearcoat)\n    {\n        s.clearcoat = _10738;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10751;\n    if (pud > 0.0)\n    {\n        _10751 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10751 = 0.0;\n    }\n    if (_10751 > 0.0)\n    {\n        vec2 _10769 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10769 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10769 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10802 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10751) * _10714;\n        if (_10802 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10802));\n            float _10817 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10817 > 0.0)\n            {\n                vec2 param_5 = _10769;\n                float param_6 = _10817;\n                float param_7 = fa_footprint;\n                vec2 _10829 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10829.x, 0.0, _10829.y) * _10802);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10802));\n            s.metallic *= (1.0 - _10802);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10802);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10802);\n            s.clearcoat = max(s.clearcoat, _10802);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10705 * 0.949999988079071044921875));\n    s.metallic *= _10714;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10705);\n    s.clearcoat *= _10714;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6435 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6443 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6446 = int(_6435);\n    int _6449 = int(_6443);\n    float _6459 = _6443 - float(_6449);\n    int _6514 = (_6446 * 9) + _6449;\n    int _6534 = ((_6446 + 1) * 9) + _6449;\n    return mix(mix(_6510[_6514], _6510[_6514 + 1], _6459), mix(_6510[_6534], _6510[_6534 + 1], _6459), _6435 - float(_6446));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13021 = false;\n    float _13022 = 1.0;\n    float _13023 = 1.0;\n    float _13024 = 1.0;\n    float _13025 = 0.0;\n    float _13026 = 0.0;\n    float _13027 = 0.0;\n    float _13028 = 0.0;\n    float _13030 = 1.0;\n    bool _13031 = false;\n    vec3 _13032 = vec3(0.0);\n    float _13033 = 1.0;\n    float _13034 = 1.0;\n    float _13035 = 1.0;\n    float _13036 = 0.0;\n    float _13037 = 0.0;\n    vec3 _13038 = vec3(1.0, 0.0, 0.0);\n    vec3 _13039 = vec3(0.0, 0.0, 1.0);\n    float _13040 = 1.0;\n    float _13041 = 1.0;\n    bool _13042 = false;\n    float _13043 = 0.0;\n    vec3 _13044 = vec3(1.0, 0.0, 0.0);\n    float _13045 = 0.0;\n    float _13046 = 0.0;\n    vec3 _13047 = vec3(1.0);\n    float _13048 = 0.0;\n    float _6593 = clamp(s.specular, 0.0, 1.0);\n    float _6597 = clamp(s.ior, 1.0, 3.0);\n    bool _6602 = (_6593 != 1.0) || (_6597 != 1.5);\n    bool _6610;\n    if (!_6602)\n    {\n        _6610 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6610 = _6602;\n    }\n    if (_6610)\n    {\n        float _6618 = (_6597 - 1.0) / (_6597 + 1.0);\n        f0 = mix(min(vec3(_6618 * _6618) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6593, s.albedo, vec3(metallic));\n        _13022 = mix(_6593, 1.0, metallic);\n        _13021 = true;\n    }\n    float _6645 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6645 > 0.0)\n    {\n        float _6653 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13025 = _6645;\n        _13026 = _6653;\n        float _6660 = _6653 * _6653;\n        _13027 = _6660;\n        _13028 = _6660 * _6660;\n        float _6672 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13030 = _6672;\n        _13023 = 1.0 - (_6645 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6672, 0.0, 1.0), 5.0))));\n        _13021 = true;\n    }\n    vec3 _6691 = max(s.sheen_color, vec3(0.0));\n    float _6700 = max(_6691.x, max(_6691.y, _6691.z));\n    if (_6700 > 0.0)\n    {\n        float _6708 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13031 = true;\n        _13032 = _6691;\n        _13033 = _6708;\n        _13034 = _6708 * _6708;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6708;\n        float _6725 = fa_sheen_albedo(param, param_1);\n        _13036 = _6725;\n        _13035 = 1.0 - min(_6700 * _6725, 1.0);\n        _13021 = true;\n    }\n    _13024 = _13023 * _13035;\n    float _6744 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6744 != 0.0)\n    {\n        vec3 _6759 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6759;\n        if (dot(_6759, _6759) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6771 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6771.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6771.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6771.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6775 = t;\n        vec3 _6776 = normalize(_6775);\n        t = _6776;\n        vec3 _6801 = normalize((_6776 * cos(s.anisotropy_rotation)) + ((cross(n, _6776) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13038 = _6801;\n        _13039 = cross(n, _6801);\n        float _6811 = roughness * roughness;\n        float _6817 = mix(_6811, 1.0, _6744 * _6744);\n        bool _6819 = _6744 > 0.0;\n        _13040 = _6819 ? _6817 : _6811;\n        _13041 = _6819 ? _6811 : _6817;\n        _13037 = _6744;\n        _13021 = true;\n    }\n    float _6836 = clamp(s.hair, 0.0, 1.0);\n    if (_6836 > 0.0)\n    {\n        vec3 _6851 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6851;\n        if (dot(_6851, _6851) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6862 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6862.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6862.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6862.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6866 = t_1;\n        vec3 _6867 = normalize(_6866);\n        t_1 = _6867;\n        vec3 _6876 = cross(n, _6867) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13044 = normalize((t_1 * s.hair_flow.x) + (_6876 * s.hair_flow.y));\n        }\n        else\n        {\n            _13044 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6876 * sin(s.anisotropy_rotation)));\n        }\n        _13042 = true;\n        _13043 = _6836;\n        _13045 = clamp(s.hair_shift, -1.0, 1.0);\n        _13046 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13047 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13048 = clamp(s.hair_wrap, 0.0, 1.0) * _6836;\n        _13021 = true;\n    }\n    return FaLayers(_13021, _13022, _13023, _13024, _13025, _13026, _13027, _13028, i.world_normal, _13030, _13031, _13032, _13033, _13034, _13035, _13036, _13037, _13038, _13039, _13040, _13041, _13042, _13043, _13044, _13045, _13046, _13047, _13048);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5595 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5595;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6247 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6252 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6247 > 0.0005000000237487256526947021484375)\n    {\n        if (_6252)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6247;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6247;\n        }\n    }\n    bool _6302 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6302)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6333 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6333)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6252 || _6302) || _6333)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5615 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5618 = _5615.x;\n    float _5620 = _5615.z;\n    vec2 e = vec2(_5618, _5620);\n    if (_5615.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5620)) * ((_5618 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5618)) * ((_5620 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10917 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10922 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10927 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10932 = fa_light_texel(param_3);\n    bool _10935 = _10932.z < 0.5;\n    bool _10943;\n    if (!_10935)\n    {\n        _10943 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10943 = _10935;\n    }\n    if (_10943)\n    {\n        return vec3(0.0);\n    }\n    float _10950 = max(_10917.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10953 = _10922.xyz;\n    vec3 _10957 = _10917.xyz;\n    vec3 _10961 = (fa_world_pos - _10957) / vec3(_10950);\n    vec3 _10970 = min(_10961 + vec3(0.5), (_10953 - vec3(0.5)) - _10961);\n    float _10979 = min(_10970.x, min(_10970.y, _10970.z));\n    if (!(_10979 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10994 = _10953 - vec3(1.0);\n    vec3 _10995 = clamp(_10961, vec3(0.0), _10994);\n    vec3 _11003 = min(floor(_10995), max(_10953 - vec3(2.0), vec3(0.0)));\n    vec3 _11007 = _10995 - _11003;\n    vec3 _11018 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10950));\n    int _11023 = int(_10927.y + 0.5);\n    float _11028 = 0.3257350027561187744140625 * n.y;\n    float _11032 = 0.3257350027561187744140625 * n.z;\n    float _11036 = 0.3257350027561187744140625 * n.x;\n    float _11043 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11050 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11059 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11066 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11079 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11086 = 8 + int(_10932.w);\n    float _11113;\n    float _11126;\n    float _11140;\n    for (int k = 0; k < _11086; k++)\n    {\n        float _11099 = float(k & 1);\n        float _11103 = float((k >> 1) & 1);\n        float _11107 = float((k >> 2) & 1);\n        if (_11099 > 0.5)\n        {\n            _11113 = _11007.x;\n        }\n        else\n        {\n            _11113 = 1.0 - _11007.x;\n        }\n        if (_11103 > 0.5)\n        {\n            _11126 = _11007.y;\n        }\n        else\n        {\n            _11126 = 1.0 - _11007.y;\n        }\n        if (_11107 > 0.5)\n        {\n            _11140 = _11007.z;\n        }\n        else\n        {\n            _11140 = 1.0 - _11007.z;\n        }\n        float _11150 = (_11113 * _11126) * _11140;\n        if (!(_11150 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11163 = min(_11003 + vec3(_11099, _11103, _11107), _10994);\n        int _11183 = int(((_10927.x + _11163.x) + (_10922.x * (_11163.y + (_10922.y * _11163.z)))) + 0.5);\n        vec2 _11197 = vec2(float(_11183 % _11023) * 10.0, 1024.0 + (float(_11183 / _11023) * 11.0));\n        vec2 param_4 = _11197 + vec2(9.5, 10.5);\n        vec4 _11205 = fa_gi_fetch(param_4);\n        bool _11208 = _11205.y < 0.5;\n        bool _11217;\n        if (!_11208)\n        {\n            _11217 = _11205.x > _10932.y;\n        }\n        else\n        {\n            _11217 = _11208;\n        }\n        if (_11217)\n        {\n            continue;\n        }\n        vec3 _11229 = _11018 - (_10957 + (_11163 * _10950));\n        float _11232 = length(_11229);\n        vec3 _11238 = _11229 / vec3(max(_11232, 9.9999997473787516355514526367188e-05));\n        float _11248 = max(9.9999997473787516355514526367188e-05, (dot(-_11238, n) + 1.0) * 0.5);\n        float w = _11150 * (_11248 * _11248);\n        vec3 param_5 = _11238;\n        vec2 param_6 = (_11197 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11267 = fa_gi_fetch(param_6);\n        float _11274 = _11232 / max(_10927.z, 9.9999997473787516355514526367188e-05);\n        float _11277 = _11267.x;\n        if (_11274 > _11277)\n        {\n            float _11290 = max(_11267.y - (_11277 * _11277), 0.0);\n            float _11295 = _11274 - _11277;\n            float _11304 = _11290 / max(_11290 + (_11295 * _11295), 9.9999999600419720025001879548654e-13);\n            w *= ((_11304 * _11304) * _11304);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11197 + vec2(0.5, 10.5);\n        vec2 param_8 = _11197 + vec2(1.5, 10.5);\n        vec2 param_9 = _11197 + vec2(2.5, 10.5);\n        vec2 param_10 = _11197 + vec2(3.5, 10.5);\n        vec2 param_11 = _11197 + vec2(4.5, 10.5);\n        vec2 param_12 = _11197 + vec2(5.5, 10.5);\n        vec2 param_13 = _11197 + vec2(6.5, 10.5);\n        vec2 param_14 = _11197 + vec2(7.5, 10.5);\n        vec2 param_15 = _11197 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11028)) + (fa_gi_fetch(param_9).xyz * _11032)) + (fa_gi_fetch(param_10).xyz * _11036)) + (fa_gi_fetch(param_11).xyz * _11043)) + (fa_gi_fetch(param_12).xyz * _11050)) + (fa_gi_fetch(param_13).xyz * _11059)) + (fa_gi_fetch(param_14).xyz * _11066)) + (fa_gi_fetch(param_15).xyz * _11079)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10979 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11428;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11428 = _10932.x;\n    }\n    else\n    {\n        _11428 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10927.w * _11428);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11449 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11457;\n    if (_11449)\n    {\n        _11457 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11457 = _11449;\n    }\n    vec4 _11458;\n    if (_11457)\n    {\n        _11458 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11458 = fa_mesh_fs_params[0];\n    }\n    vec3 _11470 = normalize(_11458.xyz - fa_world_pos);\n    int _11475 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11480 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11480) && (k < 8); k++)\n    {\n        int param = _11475 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11470;\n        vec3 _11505 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11510 = param_3 * left;\n        acc += (_11505 * _11510);\n        left -= _11510;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11539 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11539;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11580 = vec4(fa_world_pos, 1.0);\n        vec2 _11599 = vec2(dot(fa_mesh_fs_params[26], _11580), dot(fa_mesh_fs_params[27], _11580)) / vec2(max(dot(fa_mesh_fs_params[28], _11580), 9.9999997473787516355514526367188e-05));\n        float _11608;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11608 = (_11599.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11608 = 0.5 - (_11599.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11599.x * 0.5) + 0.5, _11608) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8423;\n    if (fa_lm.z > 0.5)\n    {\n        _8423 = 0.0;\n    }\n    else\n    {\n        _8423 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8436 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8423 >= 1.0) && (!_8436))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8451 = fa_light_texel(param_1);\n    bool _8466;\n    if (_8436)\n    {\n        _8466 = (int(_8451.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8466 = _8436;\n    }\n    if (_8466)\n    {\n        return 0.0;\n    }\n    bool _8471 = _8423 < 1.0;\n    bool _8477;\n    if (_8471)\n    {\n        _8477 = _8451.w > 0.5;\n    }\n    else\n    {\n        _8477 = _8471;\n    }\n    return _8477 ? _8423 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8732 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8738;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8738 = normalize(_8732);\n    }\n    else\n    {\n        _8738 = normalize(_8732 - world_pos);\n    }\n    vec3 _8753;\n    if (dot(gn, _8738) < 0.0)\n    {\n        _8753 = -gn;\n    }\n    else\n    {\n        _8753 = gn;\n    }\n    return _8753;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1021 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1034 = (c - (ru * hx)) - p;\n        vec3 _1040 = ru * (2.0 * hx);\n        float _1046 = max(dot(_1040, _1040), 9.9999999392252902907785028219223e-09);\n        float _1050 = dot(_1034, _1040);\n        float t = clamp((-_1050) / _1046, 0.0, 1.0);\n        if (_1021)\n        {\n            float _1065 = dot(r, _1040);\n            float _1071 = _1046 - (_1065 * _1065);\n            if (abs(_1071) > (9.9999997473787516355514526367188e-06 * _1046))\n            {\n                t = clamp(((dot(r, _1034) * _1065) - _1050) / _1071, 0.0, 1.0);\n            }\n        }\n        return (p + _1034) + (_1040 * t);\n    }\n    vec3 q = p;\n    float _1103 = dot(r, axis);\n    bool _1111;\n    if (_1021)\n    {\n        _1111 = abs(_1103) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1111 = _1021;\n    }\n    if (_1111)\n    {\n        float _1121 = dot(c - p, axis) / _1103;\n        if (_1121 > 0.0)\n        {\n            q = p + (r * _1121);\n        }\n    }\n    vec3 _1134 = q - c;\n    vec2 xy = vec2(dot(_1134, ru), dot(_1134, uu));\n    if (shape > 0.5)\n    {\n        float _1149 = length(xy);\n        if (_1149 > hx)\n        {\n            xy *= (hx / _1149);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _718 = abs(d);\n    float _720 = _718.x;\n    float _722 = _718.y;\n    bool _723 = _720 >= _722;\n    bool _731;\n    if (_723)\n    {\n        _731 = _720 >= _718.z;\n    }\n    else\n    {\n        _731 = _723;\n    }\n    int _732;\n    if (_731)\n    {\n        _732 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _746;\n        if (_722 >= _718.z)\n        {\n            _746 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _746 = (d.z > 0.0) ? 4 : 5;\n        }\n        _732 = _746;\n    }\n    return _732;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _940 = dot(d, right);\n    float _944 = dot(d, up);\n    float _955;\n    if (((_940 * _940) + (_944 * _944)) > 1.0000000133514319600180897396058e-10)\n    {\n        _955 = atan(_944, _940) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _955 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_955 - floor(_955)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1187 = fa_light_base(param);\n    bool _1191 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1187;\n    vec4 _1195 = fa_light_texel(param_1);\n    int param_2 = _1187 + 1;\n    vec4 _1200 = fa_light_texel(param_2);\n    float _1203 = _1200.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1215 = _1191 && (_1203 > 2.5);\n    fa_light_is_area = _1215;\n    bool _1217 = _1203 < 0.5;\n    vec3 l;\n    if (_1217)\n    {\n        l = normalize(_1195.xyz);\n        if (_1191)\n        {\n            int param_3 = _1187 + 6;\n            vec4 _1231 = fa_light_texel(param_3);\n            if (_1231.z > 0.5)\n            {\n                int param_4 = _1187 + 4;\n                vec4 _1241 = fa_light_texel(param_4);\n                int param_5 = _1187 + 5;\n                vec4 _1246 = fa_light_texel(param_5);\n                vec2 param_6 = _1231.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1241.xyz) * _1241.w, (-dot(world_pos, _1246.xyz)) * _1246.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1276 = _1195.xyz;\n        vec3 _1278 = _1276 - world_pos;\n        vec3 to_light = _1278;\n        float _1281 = length(_1278);\n        float reach = _1281;\n        bool front = true;\n        if (_1215)\n        {\n            int param_8 = _1187 + 7;\n            reach = max(_1281 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1187 + 4;\n            vec4 _1305 = fa_light_texel(param_9);\n            int param_10 = _1187 + 5;\n            vec4 _1310 = fa_light_texel(param_10);\n            int param_11 = _1187 + 6;\n            vec4 _1315 = fa_light_texel(param_11);\n            float _1316 = _1315.w;\n            int param_12 = _1187 + 2;\n            vec3 _1323 = normalize(fa_light_texel(param_12).xyz);\n            bool _1325 = _1316 > 1.5;\n            bool _1333;\n            if (!_1325)\n            {\n                _1333 = dot(_1323, to_light) < 0.0;\n            }\n            else\n            {\n                _1333 = _1325;\n            }\n            front = _1333;\n            vec3 r = vec3(0.0);\n            bool _1340 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1351;\n            if (_1340)\n            {\n                _1351 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1351 = _1340;\n            }\n            vec4 _1352;\n            if (_1351)\n            {\n                _1352 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1352 = fa_mesh_fs_params[0];\n            }\n            vec3 _1365 = _1352.xyz - world_pos;\n            bool _1369 = dot(n, n) > 0.5;\n            bool _1377;\n            if (_1369)\n            {\n                _1377 = dot(_1365, _1365) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1377 = _1369;\n            }\n            if (_1377)\n            {\n                r = reflect(-normalize(_1365), normalize(n));\n            }\n            vec3 param_13 = _1276;\n            vec3 param_14 = _1323;\n            vec3 param_15 = _1305.xyz;\n            vec3 param_16 = _1310.xyz;\n            float param_17 = _1305.w;\n            float param_18 = _1310.w;\n            float param_19 = _1316;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1413 = length(to_light);\n        dist = _1413;\n        l = to_light / vec3(max(_1413, 9.9999997473787516355514526367188e-05));\n        float _1427 = reach / max(_1195.w, 0.001000000047497451305389404296875);\n        float _1433 = clamp(1.0 - (_1427 * _1427), 0.0, 1.0);\n        float _1435;\n        if (front)\n        {\n            _1435 = _1433 * _1433;\n        }\n        else\n        {\n            _1435 = 0.0;\n        }\n        atten = _1435;\n        bool _1446 = _1203 < 2.5;\n        if ((_1203 > 1.5) && _1446)\n        {\n            int param_22 = _1187 + 2;\n            vec4 _1454 = fa_light_texel(param_22);\n            float _1464 = _1454.w;\n            int param_23 = _1187 + 3;\n            vec4 _1469 = fa_light_texel(param_23);\n            float _1470 = _1469.x;\n            float cos_inner = _1470;\n            if (_1470 > 1.5)\n            {\n                cos_inner = mix(_1464, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1464, cos_inner, dot(-l, normalize(_1454.xyz)));\n        }\n        if (_1191 && (_1203 < 1.5))\n        {\n            int param_24 = _1187 + 6;\n            vec4 _1494 = fa_light_texel(param_24);\n            if (_1494.z > 0.5)\n            {\n                vec3 _1502 = -to_light;\n                int param_25 = _1187 + 4;\n                int param_26 = _1187 + 5;\n                vec3 _1516 = fa_light_texel(param_25).xyz;\n                vec3 _1520 = fa_light_texel(param_26).xyz;\n                vec3 _1529 = vec3(dot(_1502, _1516), dot(_1502, _1520), dot(_1502, cross(_1516, _1520)));\n                vec3 param_27 = _1529;\n                int _1533 = fa_cube_face(param_27);\n                int param_28 = _1533;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1560 = vec2(dot(_1529, cross(param_29, param_30)), dot(_1529, param_30)) / vec2(max(dot(_1529, param_29), 9.9999997473787516355514526367188e-05));\n                int _1564 = _1533 / 3;\n                vec2 param_31 = _1494.xy + (vec2(float(_1533 - (_1564 * 3)), float(_1564)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1560.x), 0.5 - (0.5 * _1560.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1187 + 7;\n            vec4 _1594 = fa_light_texel(param_33);\n            if (_1594.z > 0.5)\n            {\n                int param_34 = _1187 + 2;\n                int param_35 = _1187 + 4;\n                int param_36 = _1187 + 5;\n                vec2 param_37 = _1594.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1191 && _1446)\n            {\n                int param_42 = _1187 + 6;\n                vec4 _1641 = fa_light_texel(param_42);\n                int param_43 = _1187 + 7;\n                vec4 _1646 = fa_light_texel(param_43);\n                bool _1649 = _1641.z > 0.5;\n                bool _1656;\n                if (!_1649)\n                {\n                    _1656 = _1646.z > 0.5;\n                }\n                else\n                {\n                    _1656 = _1649;\n                }\n                if (_1656)\n                {\n                    int param_44 = _1187 + 2;\n                    vec4 _1663 = fa_light_texel(param_44);\n                    vec3 _1667 = normalize(_1663.xyz);\n                    int param_45 = _1187 + 4;\n                    vec4 _1672 = fa_light_texel(param_45);\n                    int param_46 = _1187 + 5;\n                    vec4 _1677 = fa_light_texel(param_46);\n                    if (_1649)\n                    {\n                        vec3 _1685 = -to_light;\n                        float _1692 = _1663.w;\n                        float _1708 = 0.5 / max(dot(_1685, _1667) * (sqrt(max(1.0 - (_1692 * _1692), 0.0)) / max(_1692, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1641.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1685, _1672.xyz) * _1708), 0.5 - (dot(_1685, _1677.xyz) * _1708));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1646.z > 0.5)\n                    {\n                        vec2 param_49 = _1646.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1667;\n                        vec3 param_52 = _1672.xyz;\n                        vec3 param_53 = _1677.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13009 = _1200.xyz * atten;\n    if (_1191)\n    {\n        _13009 *= fa_light_tint;\n    }\n    int _1777;\n    if (_1217)\n    {\n        _1777 = 0;\n    }\n    else\n    {\n        _1777 = ((_1203 > 1.5) && (_1203 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13009, atten, 1.0, dist, _1777);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2521;\n    if (i == 0)\n    {\n        _2521 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2539;\n        if (i == 1)\n        {\n            _2539 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2547;\n            if (i == 2)\n            {\n                _2547 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2547 = fa_shadows[24].w;\n            }\n            _2539 = _2547;\n        }\n        _2521 = _2539;\n    }\n    return _2521;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2990 = fa_vsm_texel(param);\n    int _2993 = entry & 3;\n    float _2996;\n    if (_2993 == 0)\n    {\n        _2996 = _2990.x;\n    }\n    else\n    {\n        float _3004;\n        if (_2993 == 1)\n        {\n            _3004 = _2990.y;\n        }\n        else\n        {\n            float _3012;\n            if (_2993 == 2)\n            {\n                _3012 = _2990.z;\n            }\n            else\n            {\n                _3012 = _2990.w;\n            }\n            _3004 = _3012;\n        }\n        _2996 = _3004;\n    }\n    return _2996;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3039 = 0.125 * exp2(float(level));\n    float _3045 = exp2(float(got - level));\n    float _3068 = _3039 * _3045;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3039)) + vec2(0.5))) / vec2(_3045)) * _3068), _3068, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3087 = 0.125 * exp2(float(level));\n    vec2 _3096 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3087));\n    float _3098 = _3096.x;\n    bool _3099 = _3098 < 0.0;\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3096.y < 0.0;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    bool _3113;\n    if (!_3106)\n    {\n        _3113 = _3098 >= 64.0;\n    }\n    else\n    {\n        _3113 = _3106;\n    }\n    bool _3120;\n    if (!_3113)\n    {\n        _3120 = _3096.y >= 64.0;\n    }\n    else\n    {\n        _3120 = _3113;\n    }\n    if (_3120)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3136 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3096)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3136.y * 64) + _3136.x;\n    float _3148 = fa_vsm_entry(param, param_1);\n    if (_3148 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3160 = (int(_3148 + 0.5) >> 14) & 15;\n    if (_3160 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3160;\n        vec2 param_4 = _3096;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3148);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3096 * _3087), _3087, _3148);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3197 = int(found.w + 0.5);\n    int _3205 = (_3197 & 16383) - 1;\n    int _3211 = int(fa_shadows[44].w + 0.5);\n    float _3215 = found.z * 0.0078125;\n    float _3220;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3220 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3220 = found.z * 0.01171875;\n    }\n    float _3233 = _3220 * b.z;\n    int _3259 = _3205 / _3211;\n    vec2 _3270 = vec2(float(_3205 - (_3259 * _3211)), float(_3259)) * 136.0;\n    uv = ((_3270 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3233)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3270 + vec2(0.5)) / fa_shadows[46].xy, (_3270 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3304 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3309;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3309 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3309 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3233)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3309 * (1.0 + (0.5 * b.w))) / _3304), _3215, _3304, ((_3215 * min(b.w, 3.0)) * 0.5) / _3304);\n    fa_vsm_fresh = float(_3197 >> 18);\n    return (_3197 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2837 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2842 = clamp(dot(n, l), 0.0, 1.0);\n    float _2848 = sqrt(1.0 - (_2842 * _2842));\n    float _2856 = min(_2848 / max(_2842, 0.20000000298023223876953125), 4.0);\n    float _2861;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2861 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2861 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2886 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2861 * _2848)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2886.xy;\n    z = vec4(0.0);\n    float _2894 = _2886.x;\n    bool _2897 = _2894 < rect.x;\n    bool _2906;\n    if (!_2897)\n    {\n        _2906 = _2894 > rect.z;\n    }\n    else\n    {\n        _2906 = _2897;\n    }\n    bool _2915;\n    if (!_2906)\n    {\n        _2915 = _2886.y < rect.y;\n    }\n    else\n    {\n        _2915 = _2906;\n    }\n    bool _2924;\n    if (!_2915)\n    {\n        _2924 = _2886.y > rect.w;\n    }\n    else\n    {\n        _2924 = _2915;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2886.z > 1.0;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    if (_2931)\n    {\n        return false;\n    }\n    float _2940;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2940 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2940 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2886.z - ((_2940 * (1.0 + (0.5 * _2856))) / _2837), fa_shadows[ci * 1 + 20].x, _2837, ((fa_shadows[ci * 1 + 20].x * min(_2856, 3.0)) * 0.5) / _2837);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2580 = fa_shadow_depth(param, param_1);\n    float _2584;\n    if (conv.x < 0.5)\n    {\n        _2584 = _2580;\n    }\n    else\n    {\n        _2584 = (conv.y * conv.z) / (conv.z - (_2580 * (conv.z - conv.y)));\n    }\n    return _2584;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2482;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2482 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2482 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2482, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2630 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2636 = vec2(cos(_2630), sin(_2630));\n    vec2 dir = _2636;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2645;\n        if (k < 0.0)\n        {\n            _2645 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2645 = k;\n        }\n        float _2668 = clamp((_2645 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2686 = sqrt((float(i) + 0.5) * 0.0625) * _2668;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2686));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2700 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2700 < (zr - (_2686 * plane)))\n            {\n                sum += _2700;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2728 = sum / cnt;\n        float _2738;\n        if (k < 0.0)\n        {\n            _2738 = (-k) / max(_2728, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2738 = k;\n        }\n        fa_shadow_want = ((max(zr - _2728, 0.0) * unit) * _2738) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2636;\n    }\n    float lit = 0.0;\n    int _2772 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2772; i_1++)\n    {\n        float _2791 = sqrt((float(i_1) + 0.5) / float(_2772)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2791));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2791 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2772);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4293 = int(fa_shadows[25].x + 0.5);\n    if (_4293 < 1)\n    {\n        return 1.0;\n    }\n    bool _4302 = fa_shadows[29].y > 0.5;\n    float _4312 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4315;\n    if (_4302)\n    {\n        _4315 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4293 - 1;\n        _4315 = fa_shadow_split_at(param);\n    }\n    if (_4312 > _4315)\n    {\n        return 1.0;\n    }\n    int _4337 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4302)\n    {\n        int _4354 = int(fa_shadows[45].w + 0.5);\n        float _4369 = log2(max(((fa_shadows[45].x * _4312) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4374 = clamp(int(floor(_4369)), 0, _4354);\n        own = _4374;\n        if (((fa_shadows[25].y > 0.0) && (_4369 > 0.0)) && (_4374 < _4354))\n        {\n            t = clamp((fract(_4369) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4399 = (_4337 == 2) && (own < _4354);\n        wide = _4399;\n        int _4401;\n        if (_4399)\n        {\n            _4401 = min((own + 2), _4354);\n        }\n        else\n        {\n            _4401 = own;\n        }\n        m = _4401;\n        end = _4354 + 1;\n        tries = _4354 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4417 = _4293 > 1;\n        bool _4424;\n        if (_4417)\n        {\n            _4424 = _4312 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4424 = _4417;\n        }\n        if (_4424)\n        {\n            m = 1;\n        }\n        bool _4428 = _4293 > 2;\n        bool _4435;\n        if (_4428)\n        {\n            _4435 = _4312 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4435 = _4428;\n        }\n        if (_4435)\n        {\n            m = 2;\n        }\n        bool _4439 = _4293 > 3;\n        bool _4446;\n        if (_4439)\n        {\n            _4446 = _4312 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4446 = _4439;\n        }\n        if (_4446)\n        {\n            m = 3;\n        }\n        int _4450 = min(_4293, 4);\n        end = _4450;\n        tries = _4450;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4302)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4486 = clamp(dot(n, l), 0.0, 1.0);\n        float _4492 = sqrt(1.0 - (_4486 * _4486));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4492, min(_4492 / max(_4486, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4585;\n    int _4656;\n    float _4684;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4302)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4539 = fa_vsm_page_at(param_1, param_2);\n            float _4541 = _4539.w;\n            bool _4542 = _4541 >= 0.0;\n            has = _4542;\n            none = (_4541 > (-1.5)) && (!_4542);\n            if (_4542)\n            {\n                vec4 param_3 = _4539;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4562 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4562;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4578 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4578;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4585 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4585 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4337;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4585;\n            float _4627 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4627;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4656 = end;\n            }\n            else\n            {\n                _4656 = m + 1;\n            }\n            m = _4656;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4302)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4684 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4684 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4703 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4684, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4312 - (fa_shadow_split_at(param_29) - _4703)) / _4703, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4302)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4302)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4752 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4312 - (fa_shadows[24].x - _4752)) / _4752, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4773;\n        if ((found + 1) < _4293)\n        {\n            _4773 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4773 = 1.0;\n        }\n        s = mix(s, _4773, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4945 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4951;\n    if (_4945)\n    {\n        _4951 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4951 = _4945;\n    }\n    if (_4951)\n    {\n        float _4965 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4973 = vec4(fa_world_pos, 1.0);\n        float _4979 = dot(fa_mesh_fs_params[28], _4973);\n        if (_4979 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4998 = vec2(dot(fa_mesh_fs_params[26], _4973), dot(fa_mesh_fs_params[27], _4973)) / vec2(_4979);\n            float _5003 = (_4998.x * 0.5) + 0.5;\n            float _5007;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5007 = (_4998.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5007 = 0.5 - (_4998.y * 0.5);\n            }\n            bool _5023 = _5003 >= 0.0;\n            bool _5029;\n            if (_5023)\n            {\n                _5029 = _5003 < 1.0;\n            }\n            else\n            {\n                _5029 = _5023;\n            }\n            bool _5035;\n            if (_5029)\n            {\n                _5035 = _5007 >= 0.0;\n            }\n            else\n            {\n                _5035 = _5029;\n            }\n            bool _5041;\n            if (_5035)\n            {\n                _5041 = _5007 < 1.0;\n            }\n            else\n            {\n                _5041 = _5035;\n            }\n            if (_5041)\n            {\n                vec4 _5066 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5003, _5007) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5069 = _5066.w > 0.5;\n                bool _5085;\n                if (_5069)\n                {\n                    _5085 = abs(_4965 - _5066.x) <= (((0.00200000009499490261077880859375 * _4965) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5085 = _5069;\n                }\n                if (_5085)\n                {\n                    rt_hit = true;\n                    rt_vis = _5066.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5092 = !rt_hit;\n    bool _5099;\n    if (!_5092)\n    {\n        _5099 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5099 = _5092;\n    }\n    if (_5099)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5108 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5108;\n    }\n    if (rt_hit)\n    {\n        float _5115;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5115 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5115 = rt_vis;\n        }\n        return _5115;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5138 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5141 = _5138.w > 0.5;\n    bool _5151;\n    if (_5141)\n    {\n        _5151 = abs(d - _5138.x) <= tol;\n    }\n    else\n    {\n        _5151 = _5141;\n    }\n    if (_5151)\n    {\n        best = min(best, mod(floor(_5138.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3368 = int(face.y + 0.5);\n    int _3379 = 32 >> _3368;\n    int _3382 = 32 >> ((want < _3368) ? _3368 : want);\n    int n = _3382;\n    vec2 _3394 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3406 = ivec2(clamp(floor(_3394 * float(_3382)), vec2(0.0), vec2(float(_3382 - 1))));\n    ivec2 page = _3406;\n    int _3424 = (((((_3379 * _3379) - (_3382 * _3382)) * 4) / 3) + (_3406.y * _3382)) + _3406.x;\n    int param = int(face.x + 0.5) + (_3424 >> 2);\n    vec4 _3434 = fa_light_texel(param);\n    int _3437 = _3424 & 3;\n    float _3441;\n    if (_3437 == 0)\n    {\n        _3441 = _3434.x;\n    }\n    else\n    {\n        float _3449;\n        if (_3437 == 1)\n        {\n            _3449 = _3434.y;\n        }\n        else\n        {\n            float _3457;\n            if (_3437 == 2)\n            {\n                _3457 = _3434.z;\n            }\n            else\n            {\n                _3457 = _3434.w;\n            }\n            _3449 = _3457;\n        }\n        _3441 = _3449;\n    }\n    if (_3441 < 0.5)\n    {\n        return -1;\n    }\n    int _3476 = int(_3441 + 0.5);\n    int _3480 = (_3476 >> 14) & 15;\n    int _3482 = 32 >> _3480;\n    n = _3482;\n    float _3485 = float(_3482);\n    page = ivec2(clamp(floor(_3394 * _3485), vec2(0.0), vec2(float(_3482 - 1))));\n    int _3497 = (_3476 & 16383) - 1;\n    int _3502 = int(fa_shadows[44].w + 0.5);\n    float _3513 = ((2.0 * face.z) * q.z) / (_3485 * 128.0);\n    float _3518;\n    if (biases.y > 0.0)\n    {\n        _3518 = biases.y;\n    }\n    else\n    {\n        _3518 = 1.5 * _3513;\n    }\n    vec3 _3532 = q + (dq * _3518);\n    float _3540 = _3532.z;\n    int _3560 = _3497 / _3502;\n    vec2 _3570 = vec2(float(_3497 - (_3560 * _3502)), float(_3560)) * 136.0;\n    uv = ((_3570 + vec2(4.0)) + clamp(((((_3532.xy / vec2((2.0 * face.z) * max(_3540, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3570 + vec2(0.5)) / fa_shadows[46].xy, (_3570 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3600;\n    if (biases.x > 0.0)\n    {\n        _3600 = biases.x;\n    }\n    else\n    {\n        _3600 = 1.5 * _3513;\n    }\n    z = vec4(_3540 - (_3600 * (1.0 + (0.5 * biases.z))), _3513, (_3513 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3476 >> 18);\n    return _3480;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3634 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3641;\n    if (!_3634)\n    {\n        _3641 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3641 = _3634;\n    }\n    if (_3641)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3654 = fa_light_texel(param);\n    float _3655 = _3654.x;\n    if (_3655 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3664 = int(_3655 + 0.5);\n    int param_1 = _3664;\n    vec4 _3668 = fa_light_texel(param_1);\n    int param_2 = _3664 + 1;\n    vec4 _3673 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3676 = _3668.y;\n    if (_3676 > 0.0)\n    {\n        float _3693 = 1.0 - smoothstep(0.75 * _3676, _3676, length(world - fa_shadows[27].xyz));\n        fade = _3693;\n        if (_3693 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3701 = _3668.x;\n    bool _3702 = _3701 > 2.5;\n    int face = 0;\n    bool _3706 = _3701 > 3.5;\n    bool _3718;\n    if (!_3706)\n    {\n        bool _3711 = !_3702;\n        bool _3717;\n        if (_3711)\n        {\n            _3717 = _3701 > 1.5;\n        }\n        else\n        {\n            _3717 = _3711;\n        }\n        _3718 = _3717;\n    }\n    else\n    {\n        _3718 = _3706;\n    }\n    if (_3718)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3732 = clamp(dot(n, l), 0.0, 1.0);\n    float _3738 = sqrt(1.0 - (_3732 * _3732));\n    int _3743 = int(_3668.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3702)\n    {\n        int param_4 = _3664 + 2;\n        vec4 _3762 = fa_light_texel(param_4);\n        int param_5 = (_3664 + 3) + face;\n        vec4 _3769 = fa_light_texel(param_5);\n        if (_3769.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3780 = world - lpos;\n        vec3 axis;\n        if (_3706)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3780;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3738;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3664 + 4;\n            vec3 _3810 = fa_light_texel(param_12).xyz;\n            int param_13 = _3664 + 5;\n            vec3 _3816 = fa_light_texel(param_13).xyz;\n            int param_14 = _3664 + 6;\n            vec3 _3822 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3780, _3810), dot(_3780, _3816), dot(_3780, _3822));\n            vec3 _3842 = vec3(dot(n, _3810), dot(n, _3816), dot(n, _3822));\n            axis = _3842;\n            dq = _3842 * _3738;\n        }\n        planes = _3762.xy;\n        bool _3852 = q.z < _3762.x;\n        bool _3861;\n        if (!_3852)\n        {\n            _3861 = q.z > planes.y;\n        }\n        else\n        {\n            _3861 = _3852;\n        }\n        bool _3874;\n        if (!_3861)\n        {\n            _3874 = abs(q.x) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3874 = _3861;\n        }\n        bool _3887;\n        if (!_3874)\n        {\n            _3887 = abs(q.y) > (_3762.w * q.z);\n        }\n        else\n        {\n            _3887 = _3874;\n        }\n        if (_3887)\n        {\n            return 1.0;\n        }\n        float _3894 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3673.xy, min(sqrt(1.0 - (_3894 * _3894)) / max(abs(dot(n, _3780)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3769.xy, _3762.w, 0.0);\n        int _3967 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3762.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3673.z)), int(_3769.z + 0.5), 5);\n        own = _3967;\n        bool _3972 = (_3743 == 2) && (_3967 < 5);\n        wide = _3972;\n        tries = _3972 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3981 = (_3664 + 2) + (face * 6);\n        int param_15 = _3981;\n        int param_16 = _3981 + 1;\n        int param_17 = _3981 + 3;\n        vec4 _3995 = fa_light_texel(param_17);\n        int param_18 = _3981 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3981 + 5;\n        vec4 _4004 = fa_light_texel(param_19);\n        float _4016 = _4004.x * max(dot(_3995, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4033 = clamp(dot(n, _3995.xyz), -1.0, 1.0);\n        float _4052 = min(sqrt(1.0 - (_4033 * _4033)) / max(abs(dot(n, world - lpos)) / max(dot(_3995, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4055 = _3673.y;\n        float _4057;\n        if (_4055 > 0.0)\n        {\n            _4057 = _4055;\n        }\n        else\n        {\n            _4057 = 1.5 * _4016;\n        }\n        vec4 _4077 = vec4(world + (n * (_4057 * _3738)), 1.0);\n        float _4081 = dot(_3995, _4077);\n        if (_4081 < _4004.y)\n        {\n            return 1.0;\n        }\n        vec2 _4098 = vec2(dot(fa_light_texel(param_15), _4077), dot(fa_light_texel(param_16), _4077)) / vec2(_4081);\n        uv = _4098;\n        bool _4103 = _4098.x < rect.x;\n        bool _4112;\n        if (!_4103)\n        {\n            _4112 = uv.x > rect.z;\n        }\n        else\n        {\n            _4112 = _4103;\n        }\n        bool _4121;\n        if (!_4112)\n        {\n            _4121 = uv.y < rect.y;\n        }\n        else\n        {\n            _4121 = _4112;\n        }\n        bool _4130;\n        if (!_4121)\n        {\n            _4130 = uv.y > rect.w;\n        }\n        else\n        {\n            _4130 = _4121;\n        }\n        if (_4130)\n        {\n            return 1.0;\n        }\n        float _4136 = _3673.x;\n        float _4138;\n        if (_4136 > 0.0)\n        {\n            _4138 = _4136;\n        }\n        else\n        {\n            _4138 = 1.5 * _4016;\n        }\n        z = vec4(_4081 - (_4138 * (1.0 + (0.5 * _4052))), _4016, (_4016 * min(_4052, 3.0)) * 0.5, 0.0);\n        planes = _4004.yz;\n    }\n    float s = -1.0;\n    int _4178;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4210;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3702)\n        {\n            if (wide)\n            {\n                _4178 = min((own + 2), 5);\n            }\n            else\n            {\n                _4178 = own;\n            }\n            int param_20 = _4178;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4199 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4199;\n            if (_4199 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4210 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4210 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3743;\n        float param_37 = _3668.w;\n        float param_38 = _4210;\n        float _4253 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4253 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4253;\n        if (_3702)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4273;\n    if (s < 0.0)\n    {\n        _4273 = 1.0;\n    }\n    else\n    {\n        _4273 = mix(1.0, s, fade);\n    }\n    return _4273;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5171 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5177;\n    if (_5171)\n    {\n        _5177 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5177 = _5171;\n    }\n    bool _5183;\n    if (_5177)\n    {\n        _5183 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5183 = _5177;\n    }\n    if (_5183)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5195 = fa_light_texel(param);\n        float _5196 = _5195.z;\n        if (_5196 > 0.5)\n        {\n            traced = true;\n            float _5209 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5215 = ((0.00200000009499490261077880859375 * _5209) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5221 = vec4(world, 1.0);\n            float _5226 = dot(fa_mesh_fs_params[28], _5221);\n            if (_5226 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5243 = vec2(dot(fa_mesh_fs_params[26], _5221), dot(fa_mesh_fs_params[27], _5221)) / vec2(_5226);\n                float _5248 = (_5243.x * 0.5) + 0.5;\n                float _5252;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5252 = (_5243.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5252 = 0.5 - (_5243.y * 0.5);\n                }\n                bool _5268 = _5248 >= 0.0;\n                bool _5274;\n                if (_5268)\n                {\n                    _5274 = _5248 < 1.0;\n                }\n                else\n                {\n                    _5274 = _5268;\n                }\n                bool _5280;\n                if (_5274)\n                {\n                    _5280 = _5252 >= 0.0;\n                }\n                else\n                {\n                    _5280 = _5274;\n                }\n                bool _5286;\n                if (_5280)\n                {\n                    _5286 = _5252 < 1.0;\n                }\n                else\n                {\n                    _5286 = _5280;\n                }\n                if (_5286)\n                {\n                    ivec2 _5293 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5304 = clamp(ivec2(vec2(_5248, _5252) * fa_mesh_fs_params[24].zw), ivec2(0), _5293 - ivec2(1));\n                    float _5308;\n                    if (_5196 < 1.5)\n                    {\n                        _5308 = 1.0;\n                    }\n                    else\n                    {\n                        _5308 = (_5196 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5323 = texelFetch(fa_screen_tex_fa_shadow_smp, _5304, 0);\n                    bool _5326 = _5323.w > 0.5;\n                    bool _5336;\n                    if (_5326)\n                    {\n                        _5336 = abs(_5209 - _5323.x) <= _5215;\n                    }\n                    else\n                    {\n                        _5336 = _5326;\n                    }\n                    if (_5336)\n                    {\n                        best = mod(floor(_5323.z / _5308), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5304 + ivec2(-1);\n                        ivec2 param_2 = _5293;\n                        float param_3 = _5209;\n                        float param_4 = _5215;\n                        float param_5 = _5308;\n                        float param_6 = best;\n                        float _5361 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5361;\n                        ivec2 param_7 = _5304 + ivec2(0, -1);\n                        ivec2 param_8 = _5293;\n                        float param_9 = _5209;\n                        float param_10 = _5215;\n                        float param_11 = _5308;\n                        float param_12 = _5361;\n                        float _5376 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5376;\n                        ivec2 param_13 = _5304 + ivec2(1, -1);\n                        ivec2 param_14 = _5293;\n                        float param_15 = _5209;\n                        float param_16 = _5215;\n                        float param_17 = _5308;\n                        float param_18 = _5376;\n                        float _5391 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5391;\n                        ivec2 param_19 = _5304 + ivec2(-1, 0);\n                        ivec2 param_20 = _5293;\n                        float param_21 = _5209;\n                        float param_22 = _5215;\n                        float param_23 = _5308;\n                        float param_24 = _5391;\n                        float _5406 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5406;\n                        ivec2 param_25 = _5304 + ivec2(1, 0);\n                        ivec2 param_26 = _5293;\n                        float param_27 = _5209;\n                        float param_28 = _5215;\n                        float param_29 = _5308;\n                        float param_30 = _5406;\n                        float _5421 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5421;\n                        ivec2 param_31 = _5304 + ivec2(-1, 1);\n                        ivec2 param_32 = _5293;\n                        float param_33 = _5209;\n                        float param_34 = _5215;\n                        float param_35 = _5308;\n                        float param_36 = _5421;\n                        float _5436 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5436;\n                        ivec2 param_37 = _5304 + ivec2(0, 1);\n                        ivec2 param_38 = _5293;\n                        float param_39 = _5209;\n                        float param_40 = _5215;\n                        float param_41 = _5308;\n                        float param_42 = _5436;\n                        float _5451 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5451;\n                        ivec2 param_43 = _5304 + ivec2(1);\n                        ivec2 param_44 = _5293;\n                        float param_45 = _5209;\n                        float param_46 = _5215;\n                        float param_47 = _5308;\n                        float param_48 = _5451;\n                        float _5466 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5466;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5469 = !traced;\n    bool _5476;\n    if (!_5469)\n    {\n        _5476 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5476 = _5469;\n    }\n    if (_5476)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5489 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5489;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7621 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7628;\n    if (!_7621)\n    {\n        _7628 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7628 = _7621;\n    }\n    if (_7628)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7641 = fa_light_texel(param);\n    float _7642 = _7641.y;\n    float len = _7642;\n    if (_7642 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7652 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7660;\n    if (_7652)\n    {\n        _7660 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7660 = _7652;\n    }\n    vec4 _7661;\n    if (_7660)\n    {\n        _7661 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7661 = fa_mesh_fs_params[0];\n    }\n    float _7672 = length(world - _7661.xyz);\n    float _7681 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7672);\n    if (_7681 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7687 = len;\n    float _7690 = min(_7687, 0.89999997615814208984375 * dist);\n    len = _7690;\n    float _7695 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7672);\n    float _7700 = _7695 + (0.5 * _7690);\n    vec3 _7706 = world + (gn * _7695);\n    float _7708 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7769;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7723 = (float(k) + _7708) * 0.083333335816860198974609375;\n        vec3 _7731 = _7706 + (l * (_7723 * len));\n        vec4 _7737 = vec4(_7731, 1.0);\n        float _7742 = dot(fa_mesh_fs_params[28], _7737);\n        if (_7742 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7760 = vec2(dot(fa_mesh_fs_params[26], _7737), dot(fa_mesh_fs_params[27], _7737)) / vec2(_7742);\n        float _7764 = _7760.x * 0.5;\n        float _7765 = _7764 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7769 = (_7760.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7769 = 0.5 - (_7760.y * 0.5);\n        }\n        bool _7785 = _7765 < 0.0;\n        bool _7792;\n        if (!_7785)\n        {\n            _7792 = _7765 >= 1.0;\n        }\n        else\n        {\n            _7792 = _7785;\n        }\n        bool _7799;\n        if (!_7792)\n        {\n            _7799 = _7769 < 0.0;\n        }\n        else\n        {\n            _7799 = _7792;\n        }\n        bool _7806;\n        if (!_7799)\n        {\n            _7806 = _7769 >= 1.0;\n        }\n        else\n        {\n            _7806 = _7799;\n        }\n        if (_7806)\n        {\n            break;\n        }\n        vec4 _7830 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7765, _7769) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7830.w < 0.5)\n        {\n            continue;\n        }\n        float _7848 = (dot(fa_mesh_fs_params[29].xyz, _7731) + fa_mesh_fs_params[29].w) - _7830.x;\n        if ((_7848 > _7695) && (_7848 < _7700))\n        {\n            occ = max(occ, (1.0 - (_7723 * _7723)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7765, 0.5 - _7764), min(_7769, 1.0 - _7769))));\n        }\n    }\n    return 1.0 - (occ * _7681);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8544 = fa_baked_keep(param);\n    if (_8544 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8570 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13092 = _8570.color;\n    float _13093 = _8570.attenuation;\n    float _13094 = _8570.shadow;\n    bool _8574 = shadow_always || fa_light_is_area;\n    bool _8581;\n    if (!_8574)\n    {\n        _8581 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8581 = _8574;\n    }\n    bool _8590;\n    if (!_8581)\n    {\n        _8590 = dot(seen, _8570.direction) > 0.0;\n    }\n    else\n    {\n        _8590 = _8581;\n    }\n    bool _8599;\n    if (!_8590)\n    {\n        _8599 = dot(coat, _8570.direction) > 0.0;\n    }\n    else\n    {\n        _8599 = _8590;\n    }\n    bool _8606;\n    if (_8599)\n    {\n        _8606 = _8570.type == 0;\n    }\n    else\n    {\n        _8606 = _8599;\n    }\n    if (_8606 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8570.direction;\n        float _8617 = fa_shadow_factor(param_5, param_6);\n        _13094 = _8617;\n        _13092 *= _8617;\n    }\n    else\n    {\n        bool _8632;\n        if (_8599)\n        {\n            _8632 = _8570.type != 0;\n        }\n        else\n        {\n            _8632 = _8599;\n        }\n        bool _8638;\n        if (_8632)\n        {\n            _8638 = _13093 > 0.0;\n        }\n        else\n        {\n            _8638 = _8632;\n        }\n        if (_8638)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8570.direction;\n            float _8657 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13094 = _8657;\n            _13092 *= _8657;\n        }\n    }\n    bool _8671;\n    if (_8599)\n    {\n        _8671 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8671 = _8599;\n    }\n    bool _8677;\n    if (_8671)\n    {\n        _8677 = _13093 > 0.0;\n    }\n    else\n    {\n        _8677 = _8671;\n    }\n    if (_8677)\n    {\n        float _8684;\n        if (_8570.type == 0)\n        {\n            _8684 = 1000000000.0;\n        }\n        else\n        {\n            _8684 = _8570._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8570.direction;\n        float param_18 = _8684;\n        float _8702 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13094 *= _8702;\n        _13092 *= _8702;\n    }\n    float _8715 = _13093;\n    float _8716 = _8715 * _8544;\n    _13093 = _8716;\n    vec3 _8720 = _13092;\n    vec3 _8721 = _8720 * _8544;\n    _13092 = _8721;\n    return LightSample(_8570.direction, _8721, _8716, _13094, _8570._distance, _8570.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8792 = v - (n * dot(v, n));\n    vec3 t = _8792;\n    float _8796 = dot(_8792, _8792);\n    float l2 = _8796;\n    if (_8796 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8806;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8806 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8806 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8806;\n        l2 = dot(_8806, _8806);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9193;\n    if ((j == 0) || (j == 7))\n    {\n        _9193 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9203;\n        if ((j == 3) || (j == 4))\n        {\n            _9203 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9203 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9193 = _9203;\n    }\n    float _9224;\n    if ((j == 1) || (j == 2))\n    {\n        _9224 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9233;\n        if ((j == 5) || (j == 6))\n        {\n            _9233 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9233 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9224 = _9233;\n    }\n    return (pc + (ex * _9193)) + (ey * _9224);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8841 = dot(a, a);\n    float _8845 = dot(b, b);\n    if ((_8841 < 1.0000000195414813782625560981111e-24) || (_8845 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8859 = a * inversesqrt(_8841);\n    vec3 _8864 = b * inversesqrt(_8845);\n    float _8868 = dot(_8859, _8864);\n    float _8871 = abs(_8868);\n    float g = (((((((((((0.0416471660137176513671875 * _8871) - 0.1924748718738555908203125) * _8871) + 0.4179156124591827392578125) * _8871) - 0.616057217121124267578125) * _8871) + 0.777722418308258056640625) * _8871) - 0.999542415142059326171875) * _8871) + 1.570791721343994140625;\n    if (_8868 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8868 * _8868), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8859, _8864) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8928 = a.z > 0.0;\n    bool _8932 = b.z > 0.0;\n    if (_8928 && _8932)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8928 != _8932)\n        {\n            vec3 _8967 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8967.z = 0.0;\n            if (_8928)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8967;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8967;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8967;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8967;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9016 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9042 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9068 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9094 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9016;\n    vec3 param_1 = _9042;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9042;\n    vec3 param_7 = _9068;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9068;\n    vec3 param_13 = _9094;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9094;\n    vec3 param_19 = _9016;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9262 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9280;\n    for (int k = 0; k < (2 * _9262); k++)\n    {\n        bool _9277 = k >= _9262;\n        if (_9277)\n        {\n            _9280 = k - _9262;\n        }\n        else\n        {\n            _9280 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9262 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9326 = 2 * _9280;\n            int param_4 = _9326 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9326 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9326 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9363 = bvec4(_9277);\n        vec4 param_16 = vec4(_9363.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9363.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9363.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9363.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9374 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9277)\n        {\n            vec2 _13418 = sum;\n            _13418.y = _13418.y + _9374;\n            sum = _13418;\n        }\n        else\n        {\n            vec2 _13421 = sum;\n            _13421.x = _13421.x + _9374;\n            sum = _13421;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9398 = fa_light_base(param);\n    int param_1 = _9398;\n    int param_2 = _9398 + 1;\n    int param_3 = _9398 + 2;\n    int param_4 = _9398 + 4;\n    vec4 _9420 = fa_light_texel(param_4);\n    int param_5 = _9398 + 5;\n    vec4 _9425 = fa_light_texel(param_5);\n    int param_6 = _9398 + 6;\n    vec4 _9430 = fa_light_texel(param_6);\n    float _9431 = _9430.w;\n    vec3 _9436 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9438 = _9431 < 1.5;\n    bool _9445;\n    if (_9438)\n    {\n        _9445 = dot(normalize(fa_light_texel(param_3).xyz), _9436) >= 0.0;\n    }\n    else\n    {\n        _9445 = _9438;\n    }\n    if (_9445)\n    {\n        return vec3(0.0);\n    }\n    bool _9454 = (_9431 > 0.5) && _9438;\n    float _9458 = _9454 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9461 = _9420.xyz;\n    float _9463 = _9420.w;\n    vec3 _9469 = _9425.xyz;\n    float _9471 = _9425.w;\n    vec3 up = _9469 * (_9471 * _9458);\n    float _9477;\n    if (_9454)\n    {\n        _9477 = (3.1415927410125732421875 * _9463) * _9463;\n    }\n    else\n    {\n        _9477 = (4.0 * _9463) * _9471;\n    }\n    if (_9431 > 1.5)\n    {\n        vec3 _9503 = cross(_9461, -_9436);\n        vec3 perp = _9503;\n        float _9507 = dot(_9503, _9503);\n        vec3 _9510;\n        if (_9507 > 1.0000000133514319600180897396058e-10)\n        {\n            _9510 = perp * inversesqrt(_9507);\n        }\n        else\n        {\n            _9510 = _9469;\n        }\n        perp = _9510;\n        up = _9510 * _9471;\n    }\n    float _9531 = max(_9477, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9541 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9541;\n    vec3 param_10 = n;\n    vec3 param_11 = _9436;\n    vec3 param_12 = _9541;\n    vec3 param_13 = n;\n    vec3 param_14 = _9461 * (_9463 * _9458);\n    vec3 param_15 = _9541;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9572 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9572;\n    vec2 param_21 = _9572 + vec2(64.0, 0.0);\n    vec4 _9582 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9431;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9594 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9594.x) + (((f0 * _9582.x) + ((vec3(f90) - f0) * _9582.y)) * _9594.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9436, _9436)) + _9531) / _9531) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7232 = 1.0 / alpha;\n    return ((2.0 + _7232) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7232)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7267 = max(dot(L.nc, l), 0.0);\n    float _7273 = max(dot(L.nc, h), 0.0);\n    float _7282 = ((_7273 * _7273) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7282) * _7282)) * (0.5 / max(mix((2.0 * _7267) * L.coat_ndv, _7267 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7267)) * _7267;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9631;\n    if (L.sheen_on)\n    {\n        _9631 = L.sheen_scale;\n    }\n    else\n    {\n        _9631 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9631);\n    vec3 _9644 = normalize(l + v);\n    int param = li;\n    vec3 _9655 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9664 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9644), 0.0);\n        float param_3 = _9664;\n        float param_4 = ndv;\n        result += ((L.sheen * _9655) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9664)) * _9664) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9644;\n        float param_8 = max(dot(v, _9644), 0.0);\n        result += (_9655 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7135 = tdh / at;\n    float _7139 = bdh / ab;\n    float _7151 = ((_7135 * _7135) + (_7139 * _7139)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7151) * _7151);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7335 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7339 = max(_7335 * 0.25, 1.0);\n    float _7361 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7365 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7361) * pow(sqrt(max(1.0 - (_7361 * _7361), 0.0)), _7335)) * (_7335 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7365) * pow(sqrt(max(1.0 - (_7365 * _7365), 0.0)), _7339)) * (_7339 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7412 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7425 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7491 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7491) * _7491);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7425 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7412);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7425;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7425 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7412, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7412));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6399 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6402 = _6399.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6402 * _6402, exp2((-9.27999973297119140625) * ndv)) * _6402) + _6399.y)) + _6399.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5834 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5841 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5848 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5854 = dot(bx.xyz, d);\n    float _5858 = dot(by.xyz, d);\n    float _5862 = dot(bz.xyz, d);\n    float _5868;\n    if (_5854 > 9.9999999747524270787835121154785e-07)\n    {\n        _5868 = (1.0 - _5834) / _5854;\n    }\n    else\n    {\n        float _5882;\n        if (_5854 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5882 = ((-1.0) - _5834) / _5854;\n        }\n        else\n        {\n            _5882 = 1000000015047466219876688855040.0;\n        }\n        _5868 = _5882;\n    }\n    float tx = _5868;\n    float _5899;\n    if (_5858 > 9.9999999747524270787835121154785e-07)\n    {\n        _5899 = (1.0 - _5841) / _5858;\n    }\n    else\n    {\n        float _5912;\n        if (_5858 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5912 = ((-1.0) - _5841) / _5858;\n        }\n        else\n        {\n            _5912 = 1000000015047466219876688855040.0;\n        }\n        _5899 = _5912;\n    }\n    float ty = _5899;\n    float _5928;\n    if (_5862 > 9.9999999747524270787835121154785e-07)\n    {\n        _5928 = (1.0 - _5848) / _5862;\n    }\n    else\n    {\n        float _5941;\n        if (_5862 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5941 = ((-1.0) - _5848) / _5862;\n        }\n        else\n        {\n            _5941 = 1000000015047466219876688855040.0;\n        }\n        _5928 = _5941;\n    }\n    float _5953 = tx;\n    float _5956 = (_5953 > 0.0) ? _5953 : 1000000015047466219876688855040.0;\n    tx = _5956;\n    float _5957 = ty;\n    float _5960 = (_5957 > 0.0) ? _5957 : 1000000015047466219876688855040.0;\n    ty = _5960;\n    float _5970 = min(_5956, min(_5960, (_5928 > 0.0) ? _5928 : 1000000015047466219876688855040.0));\n    if (_5970 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5986 = (fa_world_pos + (d * _5970)) - posw.xyz;\n    vec3 _5991;\n    if (dot(_5986, _5986) > 1.0000000133514319600180897396058e-10)\n    {\n        _5991 = normalize(_5986);\n    }\n    else\n    {\n        _5991 = d;\n    }\n    return _5991;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5667;\n    if (lv == 0)\n    {\n        _5667 = 0.0;\n    }\n    else\n    {\n        _5667 = res + 2.0;\n    }\n    float _5677;\n    if (lv == 0)\n    {\n        _5677 = 0.0;\n    }\n    else\n    {\n        _5677 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5667, _5677)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5723;\n    if (res > 64.5)\n    {\n        _5723 = 5.0;\n    }\n    else\n    {\n        _5723 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5738 = clamp(rough, 0.0, 1.0) * (_5723 - 1.0);\n    int _5745 = int(min(floor(_5738), _5723 - 2.0));\n    float _5750 = _5738 - float(_5745);\n    vec3 param = d;\n    vec2 _5754 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5745;\n    vec2 param_4 = _5754;\n    vec3 _5764 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5750 < 0.00200000009499490261077880859375)\n    {\n        return _5764;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5745 + 1;\n    vec2 param_8 = _5754;\n    return mix(_5764, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5750));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6017 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6021 = _6017 > 0.0005000000237487256526947021484375;\n    bool _6027;\n    if (_6021)\n    {\n        _6027 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6027 = _6021;\n    }\n    if (_6027)\n    {\n        float _6033 = rough * rough;\n        float _6062 = 0.60000002384185791015625 * _6033;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6033)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6062, 0.0500000007450580596923828125 + _6062, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6033 * 0.60000002384185791015625)) * _6017;\n    }\n    vec4 _6126;\n    vec4 _6147;\n    vec4 _6161;\n    vec4 _6175;\n    vec4 _6189;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6017;\n        bool _6116;\n        if (_6021)\n        {\n            _6116 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6116 = _6021;\n        }\n        bool run = _6116;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6126 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6126 = fa_mesh_fs_params[47];\n            }\n            origin = _6126.xy;\n            res = _6126.z;\n            wgt = _6126.w;\n            run = _6126.w > 0.0;\n            if (t == 1)\n            {\n                _6147 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6147 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6161 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6161 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6175 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6175 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6189 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6189 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6147;\n                vec4 param_2 = _6161;\n                vec4 param_3 = _6175;\n                vec4 param_4 = _6189;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6955 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6955, _6955) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6955), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6983;\n            if (L.aniso >= 0.0)\n            {\n                _6983 = L.b;\n            }\n            else\n            {\n                _6983 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6983, v), _6983), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7014 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7014.x) + (vec3(L.f90) * _7014.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7084 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7084.x) + _7084.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7951 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7955 = fa_xm_origin(param_1);\n    vec2 _7961 = (uv * _7951) - vec2(0.5);\n    vec2 _7964 = fract(_7961);\n    vec2 _7967 = floor(_7961);\n    vec2 param_2 = _7951;\n    vec2 param_3 = _7955;\n    vec2 param_4 = _7967;\n    vec2 param_5 = _7951;\n    vec2 param_6 = _7955;\n    vec2 param_7 = _7967 + vec2(1.0, 0.0);\n    vec2 param_8 = _7951;\n    vec2 param_9 = _7955;\n    vec2 param_10 = _7967 + vec2(0.0, 1.0);\n    vec2 param_11 = _7951;\n    vec2 param_12 = _7955;\n    vec2 param_13 = _7967 + vec2(1.0);\n    vec3 _8009 = vec3(_7964.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8009), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8009), vec3(_7964.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8028 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8032 = clamp(lod, 0.0, _8028);\n    int _8036 = int(floor(_8032));\n    int param = _8036;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8046 = float(_8036);\n    float _8047 = _8032 - _8046;\n    bool _8049 = _8047 > 0.001000000047497451305389404296875;\n    bool _8056;\n    if (_8049)\n    {\n        _8056 = _8046 < _8028;\n    }\n    else\n    {\n        _8056 = _8049;\n    }\n    if (_8056)\n    {\n        int param_2 = _8036 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8047));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8082 = fa_env_brdf(param, param_1);\n    vec3 _8106 = ((vec3(1.0) - clamp((f0 * _8082.x) + (vec3(f90) * _8082.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8106;\n    float _8112 = max(s.thickness, 0.0);\n    bool _8117 = _8112 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8117)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8112);\n    }\n    bool _8142 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8148;\n    if (_8142)\n    {\n        _8148 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8148 = _8142;\n    }\n    bool _8155;\n    if (!_8148)\n    {\n        _8155 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8155 = _8148;\n    }\n    if (_8155)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8170 = vec4(fa_world_pos, 1.0);\n    float _8175 = dot(fa_mesh_fs_params[28], _8170);\n    vec2 uv0 = vec2(0.5);\n    if (_8175 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8193 = vec2(dot(fa_mesh_fs_params[26], _8170), dot(fa_mesh_fs_params[27], _8170)) / vec2(_8175);\n        float _8201;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8201 = (_8193.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8201 = 0.5 - (_8193.y * 0.5);\n        }\n        uv0 = vec2((_8193.x * 0.5) + 0.5, _8201);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8222 = fa_xm_size(param_2);\n        vec2 _8230 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8222);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8230), 0).w > 0.5)\n        {\n            int _8250 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8273 = abs(dx) > _8250;\n                    bool _8281;\n                    if (!_8273)\n                    {\n                        _8281 = abs(dy) > _8250;\n                    }\n                    else\n                    {\n                        _8281 = _8273;\n                    }\n                    if (_8281)\n                    {\n                        continue;\n                    }\n                    vec4 _8302 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8230 + vec2(float(dx), float(dy)), vec2(0.0), _8222 - vec2(1.0))), 0);\n                    if (_8302.w > 0.5)\n                    {\n                        acc += _8302.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8106 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8117)\n    {\n        vec4 _8350 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8112), 1.0);\n        float _8355 = dot(fa_mesh_fs_params[28], _8350);\n        uv = vec2(0.5);\n        if (_8355 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8372 = vec2(dot(fa_mesh_fs_params[26], _8350), dot(fa_mesh_fs_params[27], _8350)) / vec2(_8355);\n            float _8380;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8380 = (_8372.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8380 = 0.5 - (_8372.y * 0.5);\n            }\n            uv = vec2((_8372.x * 0.5) + 0.5, _8380);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4817 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4820;\n            if (_4817 == 0)\n            {\n                _4820 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4828;\n                if (_4817 == 1)\n                {\n                    _4828 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4836;\n                    if (_4817 == 2)\n                    {\n                        _4836 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4844;\n                        if (_4817 == 3)\n                        {\n                            _4844 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4854 = bvec3(_4817 == 4);\n                            _4844 = vec3(_4854.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4854.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4854.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4836 = _4844;\n                    }\n                    _4828 = _4836;\n                }\n                _4820 = _4828;\n            }\n            paint = mix(_4820, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4876 = int(fa_shadows[25].x + 0.5);\n    float _4886 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4889 = _4876 > 0;\n    bool _4898;\n    if (_4889)\n    {\n        int param = _4876 - 1;\n        _4898 = _4886 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4898 = _4889;\n    }\n    if (_4898)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4902 = _4876 > 1;\n        bool _4909;\n        if (_4902)\n        {\n            _4909 = _4886 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4909 = _4902;\n        }\n        if (_4909)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4913 = _4876 > 2;\n        bool _4920;\n        if (_4913)\n        {\n            _4920 = _4886 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4920 = _4913;\n        }\n        if (_4920)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4924 = _4876 > 3;\n        bool _4931;\n        if (_4924)\n        {\n            _4931 = _4886 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4931 = _4924;\n        }\n        if (_4931)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9802 = ivec2(frag) & ivec2(3);\n    int _9805 = _9802.x;\n    int _9808 = _9802.y;\n    int _9809 = _9808 & 1;\n    int _9822 = _9808 >> 1;\n    return (float((4 * ((2 * ((_9805 & 1) ^ _9809)) + _9809)) + ((2 * ((_9805 >> 1) ^ _9822)) + _9822)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9845 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9845)\n    {\n        vec3 param = c;\n        vec3 _9850 = fa_linear_to_srgb(param);\n        c = _9850;\n    }\n    float _9855 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9860;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9870;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9870 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9870 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9870, 0.0);\n        _9860 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9860 = 0.5;\n    }\n    c = floor((c * _9855) + vec3(_9860)) / vec3(_9855);\n    if (_9845)\n    {\n        vec3 param_2 = c;\n        vec3 _9900 = fa_srgb_to_linear(param_2);\n        c = _9900;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12613 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12613 = -_12613;\n    }\n    vec2 param = fa_uv;\n    vec2 _11714 = fa_retro_uv(param);\n    bool _11721 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11729;\n    if (_11721)\n    {\n        _11729 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11729 = _11721;\n    }\n    vec4 _11730;\n    if (_11729)\n    {\n        _11730 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11730 = fa_mesh_fs_params[0];\n    }\n    vec3 _11742 = normalize(_11730.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12613, fa_world_tangent, _11714, fa_vertex_color, _11742, gl_FrontFacing);\n    Surface _11750 = fa_standard_surface(param_2);\n    vec3 _12644 = _11750.albedo;\n    float _12645 = _11750.alpha;\n    vec3 _12646 = _11750.normal;\n    float _12647 = _11750.metallic;\n    float _12648 = _11750.roughness;\n    float _12649 = _11750.occlusion;\n    vec3 _12650 = _11750.emission;\n    float _12651 = _11750.clearcoat;\n    float _12652 = _11750.clearcoat_roughness;\n    vec3 _12653 = _11750.sheen_color;\n    float _12654 = _11750.sheen_roughness;\n    float _12655 = _11750.anisotropy;\n    float _12656 = _11750.anisotropy_rotation;\n    float _12657 = _11750.specular;\n    float _12658 = _11750.ior;\n    vec3 _12659 = _11750.specular_color;\n    float _12660 = _11750.transmission;\n    float _12661 = _11750.thickness;\n    vec3 _12662 = _11750.attenuation_color;\n    float _12663 = _11750.attenuation_distance;\n    float _12664 = _11750.hair;\n    float _12665 = _11750.hair_shift;\n    float _12666 = _11750.hair_secondary_shift;\n    vec3 _12667 = _11750.hair_secondary_color;\n    float _12668 = _11750.hair_wrap;\n    vec2 _12669 = _11750.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12613, fa_world_tangent, _11714, fa_vertex_color, _11742, gl_FrontFacing);\n    Surface param_4 = _11750;\n    surface(param_3, param_4);\n    _12644 = param_4.albedo;\n    _12645 = param_4.alpha;\n    _12646 = param_4.normal;\n    _12647 = param_4.metallic;\n    _12648 = param_4.roughness;\n    _12649 = param_4.occlusion;\n    _12650 = param_4.emission;\n    _12651 = param_4.clearcoat;\n    _12652 = param_4.clearcoat_roughness;\n    _12653 = param_4.sheen_color;\n    _12654 = param_4.sheen_roughness;\n    _12655 = param_4.anisotropy;\n    _12656 = param_4.anisotropy_rotation;\n    _12657 = param_4.specular;\n    _12658 = param_4.ior;\n    _12659 = param_4.specular_color;\n    _12660 = param_4.transmission;\n    _12661 = param_4.thickness;\n    _12662 = param_4.attenuation_color;\n    _12663 = param_4.attenuation_distance;\n    _12664 = param_4.hair;\n    _12665 = param_4.hair_shift;\n    _12666 = param_4.hair_secondary_shift;\n    _12667 = param_4.hair_secondary_color;\n    _12668 = param_4.hair_wrap;\n    _12669 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12613;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12644 = param_7;\n    _12646 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669);\n        vec3 param_10 = _12613;\n        fa_apply_weather(param_9, param_10);\n        _12644 = param_9.albedo;\n        _12645 = param_9.alpha;\n        _12646 = param_9.normal;\n        _12647 = param_9.metallic;\n        _12648 = param_9.roughness;\n        _12649 = param_9.occlusion;\n        _12650 = param_9.emission;\n        _12651 = param_9.clearcoat;\n        _12652 = param_9.clearcoat_roughness;\n        _12653 = param_9.sheen_color;\n        _12654 = param_9.sheen_roughness;\n        _12655 = param_9.anisotropy;\n        _12656 = param_9.anisotropy_rotation;\n        _12657 = param_9.specular;\n        _12658 = param_9.ior;\n        _12659 = param_9.specular_color;\n        _12660 = param_9.transmission;\n        _12661 = param_9.thickness;\n        _12662 = param_9.attenuation_color;\n        _12663 = param_9.attenuation_distance;\n        _12664 = param_9.hair;\n        _12665 = param_9.hair_shift;\n        _12666 = param_9.hair_secondary_shift;\n        _12667 = param_9.hair_secondary_color;\n        _12668 = param_9.hair_wrap;\n        _12669 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _12644;\n    }\n    else\n    {\n        vec3 _11802 = normalize(_12646);\n        float _11809 = clamp(_12647, 0.0, 1.0);\n        float _11813 = clamp(_12648, 0.0500000007450580596923828125, 1.0);\n        float _11817 = _11813 * _11813;\n        float _11821 = _11817 * _11817;\n        float _11826 = max(dot(_11802, _11742), 9.9999997473787516355514526367188e-05);\n        float _11832 = 1.0 - _11809;\n        float _11833 = clamp(_12660, 0.0, 1.0) * _11832;\n        vec3 _11842 = (_12644 * _11832) * (1.0 - _11833);\n        vec3 _11849 = mix(vec3(0.039999999105930328369140625), _12644, vec3(_11809));\n        vec3 f0 = _11849;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _12613, fa_world_tangent, _11714, fa_vertex_color, _11742, gl_FrontFacing);\n        Surface param_12 = Surface(_12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669);\n        vec3 param_13 = _11802;\n        vec3 param_14 = _11742;\n        float param_15 = _11809;\n        float param_16 = _11813;\n        vec3 param_17 = _11849;\n        FaLayers _11865 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11802;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11842) * _12649;\n        if (_11865.on)\n        {\n            lit *= _11865.base_scale;\n        }\n        int _11887 = fa_cl_ndir + fa_cl_local;\n        vec3 _11940;\n        float _12011;\n        for (int ln = 0; ln < _11887; ln++)\n        {\n            int param_19 = ln;\n            int _11900 = fa_cl_light(param_19);\n            int param_20 = _11900;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _12613;\n            bool _11913 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11920;\n            if (_11913)\n            {\n                int param_21 = _11900;\n                _11920 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11920 = _11913;\n            }\n            if (_11920)\n            {\n                int param_22 = _11900;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _12613;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            bool _11939;\n            if (_11865.on)\n            {\n                _11939 = _11865.coat > 0.0;\n            }\n            else\n            {\n                _11939 = _11865.on;\n            }\n            if (_11939)\n            {\n                _11940 = _11865.nc;\n            }\n            else\n            {\n                _11940 = _11802;\n            }\n            bool _11960;\n            if (!_11913)\n            {\n                _11960 = _11865.on && _11865.hair_on;\n            }\n            else\n            {\n                _11960 = _11913;\n            }\n            int param_25 = _11900;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            vec3 param_28 = _11802;\n            vec3 param_29 = _11940;\n            bool param_30 = _11960;\n            LightSample _11975 = fa_light_shadowed(param_25, param_26, param_27, param_28, param_29, param_30);\n            float _11982 = dot(_11802, _11975.direction);\n            float _11983 = max(_11982, 0.0);\n            float _11989 = _11975.attenuation * _11975.shadow;\n            vec3 _11994 = normalize(_11975.direction + _11742);\n            float _11999 = max(dot(_11802, _11994), 0.0);\n            float _12004 = max(dot(_11742, _11994), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11865.on)\n                {\n                    _12011 = _11865.f90;\n                }\n                else\n                {\n                    _12011 = 1.0;\n                }\n                int param_31 = _11900;\n                vec3 param_32 = fa_world_pos;\n                vec3 param_33 = _11802;\n                vec3 param_34 = _11742;\n                vec3 param_35 = _11842;\n                vec3 param_36 = f0;\n                float param_37 = _12011;\n                float param_38 = _11813;\n                float param_39 = _11826;\n                float param_40 = _11989;\n                vec3 area = fa_area_shade(param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40);\n                if (_11865.on)\n                {\n                    FaLayers param_41 = _11865;\n                    vec3 param_42 = area;\n                    int param_43 = _11900;\n                    vec3 param_44 = _11802;\n                    vec3 param_45 = _11742;\n                    vec3 param_46 = _11975.direction;\n                    float param_47 = _11826;\n                    float param_48 = _11989;\n                    area = fa_area_layers(param_41, param_42, param_43, param_44, param_45, param_46, param_47, param_48);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11865.on)\n                {\n                    FaLayers param_49 = _11865;\n                    vec3 param_50 = _11842;\n                    vec3 param_51 = f0;\n                    vec3 param_52 = _11802;\n                    vec3 param_53 = _11742;\n                    vec3 param_54 = _11975.direction;\n                    vec3 param_55 = _11994;\n                    float param_56 = _11983;\n                    float param_57 = _11826;\n                    float param_58 = _11999;\n                    float param_59 = _12004;\n                    float param_60 = _11817;\n                    float param_61 = _11821;\n                    int param_62 = _11900;\n                    lit += (fa_layers_light(param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61) * ((fa_light_rgb(param_62) * fa_light_tint) * _11989));\n                }\n                else\n                {\n                    float _12113 = ((_11999 * _11999) * (_11821 - 1.0)) + 1.0;\n                    int param_63 = _11900;\n                    lit += (((_11842 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12004, 5.0))) * (((_11821 / ((3.1415927410125732421875 * _12113) * _12113)) * (0.5 / max(mix((2.0 * _11983) * _11826, _11983 + _11826, _11817), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11983))) * (fa_light_rgb(param_63) * fa_light_tint)) * (_11983 * _11989));\n                }\n            }\n            if (_11913 && (!fa_light_is_area))\n            {\n                float _12181 = clamp(-_11982, 0.0, 1.0);\n                if (_12181 > 0.0)\n                {\n                    int param_64 = _11900;\n                    lit += (((_11842 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_64) * fa_light_tint)) * (((_11989 * _12181) * pow(clamp(dot(_11742, -_11975.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_65 = _11865;\n        vec3 param_66 = _11802;\n        vec3 param_67 = _11742;\n        vec3 param_68 = f0;\n        float param_69 = _11813;\n        float param_70 = _12649;\n        lit += fa_layers_ibl(param_65, param_66, param_67, param_68, param_69, param_70);\n        if (_11833 > 0.0)\n        {\n            float _12242;\n            if (_11865.on)\n            {\n                _12242 = _11865.f90;\n            }\n            else\n            {\n                _12242 = 1.0;\n            }\n            float _12250;\n            if (_11865.on)\n            {\n                _12250 = _11865.base_scale;\n            }\n            else\n            {\n                _12250 = 1.0;\n            }\n            Surface param_71 = Surface(_12644, _12645, _12646, _12647, _12648, _12649, _12650, _12651, _12652, _12653, _12654, _12655, _12656, _12657, _12658, _12659, _12660, _12661, _12662, _12663, _12664, _12665, _12666, _12667, _12668, _12669);\n            vec3 param_72 = _11802;\n            vec3 param_73 = _11742;\n            float param_74 = _11813;\n            vec3 param_75 = f0;\n            float param_76 = _12242;\n            float param_77 = _12250;\n            float param_78 = _11833;\n            float param_79 = fa_tr_blend;\n            vec3 _12274 = fa_transmitted(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79);\n            fa_tr_blend = param_79;\n            lit += _12274;\n        }\n        result = lit;\n    }\n    vec3 _12281 = result;\n    vec3 _12282 = _12281 + _12650;\n    result = _12282;\n    vec3 param_80 = _12282;\n    vec3 param_81 = fa_world_pos;\n    result = fa_shadow_debug(param_80, param_81);\n    bool _12291 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12298;\n    if (!_12291)\n    {\n        _12298 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12298 = _12291;\n    }\n    if (_12298)\n    {\n        bool _12314;\n        if (_11721)\n        {\n            _12314 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12314 = _11721;\n        }\n        vec4 _12315;\n        if (_12314)\n        {\n            _12315 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12315 = fa_mesh_fs_params[0];\n        }\n        vec3 _12325 = fa_world_pos - _12315.xyz;\n        float _12331 = dot(_12325, fa_mesh_fs_params[9].xyz);\n        bool _12335 = fa_mesh_fs_params[9].w > 0.5;\n        float _12336;\n        if (_12335)\n        {\n            _12336 = _12331;\n        }\n        else\n        {\n            _12336 = length(_12325);\n        }\n        float _12348 = _12336 - fa_mesh_fs_params[8].x;\n        if (_12348 > 0.0)\n        {\n            float _12357 = fa_mesh_fs_params[7].w * _12348;\n            float tau = _12357 * _12357;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12373;\n                if (_12335)\n                {\n                    _12373 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12331);\n                }\n                else\n                {\n                    bool _12393;\n                    if (_11721)\n                    {\n                        _12393 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12393 = _11721;\n                    }\n                    vec4 _12394;\n                    if (_12393)\n                    {\n                        _12394 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12394 = fa_mesh_fs_params[0];\n                    }\n                    _12373 = _12394.y;\n                }\n                float _12413 = mix(_12373, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12336, 0.0, 1.0));\n                float _12417 = fa_world_pos.y - _12413;\n                float _12422 = _12413 - fa_mesh_fs_params[8].z;\n                float _12427 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12430 = _12422 <= 0.0;\n                bool _12431 = !_12430;\n                bool _12437;\n                if (_12431)\n                {\n                    _12437 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12437 = _12430;\n                }\n                float _12438;\n                if (_12437)\n                {\n                    _12438 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12438 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12422, 80.0));\n                }\n                bool _12465;\n                if (_12431)\n                {\n                    _12465 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12465 = _12430;\n                }\n                float _12466;\n                if (_12465)\n                {\n                    _12466 = fa_mesh_fs_params[8].y * _12422;\n                }\n                else\n                {\n                    _12466 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12422, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12491 = _12427 <= 0.0;\n                bool _12498;\n                if (!_12491)\n                {\n                    _12498 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12498 = _12491;\n                }\n                float _12499;\n                if (_12498)\n                {\n                    _12499 = fa_mesh_fs_params[8].y * _12427;\n                }\n                else\n                {\n                    _12499 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12427, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12526;\n                if (abs(_12417) < 0.001000000047497451305389404296875)\n                {\n                    _12526 = _12438;\n                }\n                else\n                {\n                    _12526 = (_12499 - _12466) / _12417;\n                }\n                tau += (_12348 * max(_12526, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12336 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12579 = 1.0 - fa_tr_blend;\n        result /= vec3(_12579);\n        _12645 *= _12579;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_82 = result;\n        vec3 _12596 = fa_retro_depth(param_82);\n        result = _12596;\n    }\n    fa_frag_color = vec4(result, _12645);\n}\n\n",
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
            "inst_name": "_844",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_844",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_844",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_844",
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
            "size": 752,
            "struct_name": "fa_shadows",
            "inst_name": "_2533",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
