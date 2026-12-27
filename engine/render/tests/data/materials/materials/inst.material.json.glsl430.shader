{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "bcf8e0ca691b9adb0d65e639fa81296d419a30806062d63e3cd6297aebef1f6d",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _458 = _300.uv;\n    VertexData param_6 = _300;\n    vertex(param_6);\n    _458 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _331 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _331;\n    vec4 param_7 = _331;\n    vec4 _334 = fa_retro_snap(param_7);\n    clip = _334;\n    vec2 param_8 = _458;\n    vec4 param_9 = _334;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6564[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9819;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9819 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9819 = uv;\n    }\n    return _9819;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1849 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1856;\n    if (!_1849)\n    {\n        _1856 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1856 = _1849;\n    }\n    bool _1864;\n    if (!_1856)\n    {\n        _1864 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1864 = _1856;\n    }\n    bool _1871;\n    if (!_1864)\n    {\n        _1871 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1871 = _1864;\n    }\n    bool _1878;\n    if (!_1871)\n    {\n        _1878 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1878 = _1871;\n    }\n    if (_1878)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1888 = vec4(world_pos, 1.0);\n    float _1894 = dot(fa_mesh_fs_params[16], _1888);\n    if (!(_1894 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1916 = vec2(dot(fa_mesh_fs_params[14], _1888), dot(fa_mesh_fs_params[15], _1888)) / vec2(_1894);\n    int _1920 = int(fa_mesh_fs_params[18].x);\n    int _1924 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1924) + clamp(int(floor(((_1916.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1924 - 1)) * _1920)) + clamp(int(floor(((_1916.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1920 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2000 = fa_cluster_texel(param);\n    return ivec2(int(_2000.x), int(_2000.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8509 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8512 = fwidth(_8509);\n    bool _8515 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8522;\n    if (!_8515)\n    {\n        _8522 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8522 = _8515;\n    }\n    if (_8522)\n    {\n        fa_rt_slope = min(1.5 * _8512, 0.100000001490116119384765625 * _8509);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8537 = fa_cluster_lookup(param);\n    fa_cl_slot = _8537.x;\n    fa_cl_local = _8537.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9803 = fa_linear_to_srgb(param);\n        c = _9803;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9811 = fa_srgb_to_linear(param_1);\n            c = _9811;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _698;\n    if (i.front_facing)\n    {\n        _698 = i.world_normal;\n    }\n    else\n    {\n        _698 = -i.world_normal;\n    }\n    vec3 _722 = normalize(i.world_tangent.xyz - (_698 * dot(_698, i.world_tangent.xyz)));\n    vec3 _749 = normalize(((_722 * m.x) + ((cross(_698, _722) * i.world_tangent.w) * m.y)) + (_698 * m.z));\n    vec3 _752;\n    if (i.front_facing)\n    {\n        _752 = _749;\n    }\n    else\n    {\n        _752 = -_749;\n    }\n    return _752;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9965 = fa_tex_fix(param_2, param_3);\n    vec4 _14561 = base_t;\n    _14561.x = _9965.x;\n    _14561.y = _9965.y;\n    _14561.z = _9965.z;\n    base_t = _14561;\n    vec4 _9979 = (_14561 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14234 = i.world_normal;\n    vec2 _14257 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10014 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10014 * 2.0) - vec3(1.0);\n        bool _10021 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10028;\n        if (_10021)\n        {\n            _10028 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10028 = _10021;\n        }\n        if (_10028)\n        {\n            _14257 = m.xy;\n        }\n        else\n        {\n            vec3 _10037 = m;\n            vec2 _10039 = _10037.xy * fa_mesh_fs_params[6].x;\n            vec3 _14569 = _10037;\n            _14569.x = _10039.x;\n            _14569.y = _10039.y;\n            m = _14569;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _14569;\n            _14234 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10069 = fa_tex_fix(param_12, param_13);\n    vec4 _14572 = mrt;\n    _14572.x = _10069.x;\n    _14572.y = _10069.y;\n    _14572.z = _10069.z;\n    mrt = _14572;\n    vec4 _10099 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10099.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10110 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10142 = fa_tex_fix(param_20, param_21);\n    float _14239 = fa_mesh_fs_params[20].x;\n    float _14240 = fa_mesh_fs_params[20].y;\n    float _14243 = fa_mesh_fs_params[20].z;\n    float _14242 = fa_mesh_fs_params[21].w;\n    float _14245 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14239 *= _10110.y;\n            _14240 *= _10110.z;\n            _14242 *= _10099.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14243 *= mrt.x;\n            _14245 *= mrt.w;\n        }\n    }\n    return Surface(_9979.xyz, _9979.w, _14234, clamp(fa_mesh_fs_params[5].x * _10069.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10069.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10110.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10142), _14239, _14240, fa_mesh_fs_params[21].xyz, _14242, _14243, fa_mesh_fs_params[20].w, _14245, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14257);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2080 = rect.zw - rect.xy;\n    vec2 _2084 = _2080 * atlas;\n    vec2 _2088 = ddx * _2084;\n    vec2 _2092 = ddy * _2084;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2080), clamp(0.5 * log2(max(max(dot(_2088, _2088), dot(_2092, _2092)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2125 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2132;\n    if (!_2125)\n    {\n        _2132 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2132 = _2125;\n    }\n    if (_2132)\n    {\n        return;\n    }\n    vec3 _2138 = dFdx(world_pos);\n    vec3 _2141 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2145 = fa_cluster_texel(param);\n    int _2149 = int(_2145.w);\n    if (_2149 < 1)\n    {\n        return;\n    }\n    int _2159 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2159;\n    vec4 _2163 = fa_light_texel(param_1);\n    vec2 _2166 = _2163.yz;\n    int _2170 = int(_2163.w);\n    int param_2 = _2159 + 1;\n    vec4 _2175 = fa_light_texel(param_2);\n    float _2176 = _2175.x;\n    int _2182 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2186 = int(_2145.z);\n    vec3 _2451;\n    for (int k = 0; k < _2149; k++)\n    {\n        int _2199 = _2186 + k;\n        int param_3 = _2170 + (_2199 >> 2);\n        int _2216 = (_2159 + 2) + (int(fa_light_texel(param_3)[_2199 & 3]) * 7);\n        int param_4 = _2216 + 6;\n        vec4 _2221 = fa_light_texel(param_4);\n        if (((int(_2221.w + 0.5) >> _2182) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2216;\n        vec4 _2236 = fa_light_texel(param_5);\n        int param_6 = _2216 + 1;\n        vec4 _2241 = fa_light_texel(param_6);\n        int param_7 = _2216 + 2;\n        vec4 _2246 = fa_light_texel(param_7);\n        vec3 _2249 = _2236.xyz;\n        float _2254 = dot(_2249, world_pos) + _2236.w;\n        vec3 _2256 = _2241.xyz;\n        float _2261 = dot(_2256, world_pos) + _2241.w;\n        vec3 _2263 = _2246.xyz;\n        float _2268 = dot(_2263, world_pos) + _2246.w;\n        bool _2273 = abs(_2254) > 0.5;\n        bool _2281;\n        if (!_2273)\n        {\n            _2281 = abs(_2261) > 0.5;\n        }\n        else\n        {\n            _2281 = _2273;\n        }\n        bool _2289;\n        if (!_2281)\n        {\n            _2289 = abs(_2268) > 0.5;\n        }\n        else\n        {\n            _2289 = _2281;\n        }\n        if (_2289)\n        {\n            continue;\n        }\n        float _2304 = clamp(dot(geo_normal, normalize(_2263)) * _2221.z, 0.0, 1.0);\n        if (_2304 <= 0.0)\n        {\n            continue;\n        }\n        float _2324 = (clamp((0.5 - abs(_2268)) * 10.0, 0.0, 1.0) * _2304) * _2221.x;\n        vec2 _2332 = vec2(_2254 + 0.5, 0.5 - _2261);\n        vec2 _2342 = vec2(dot(_2249, _2138), dot(_2256, _2138));\n        vec2 _2352 = vec2(dot(_2249, _2141), dot(_2256, _2141));\n        int param_8 = _2216 + 5;\n        vec4 _2357 = fa_light_texel(param_8);\n        int param_9 = _2216 + 3;\n        vec4 _2362 = fa_light_texel(param_9);\n        int param_10 = _2216 + 4;\n        vec4 _2367 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2357.xyz;\n        bool _2377 = _2362.z > _2362.x;\n        if (_2377)\n        {\n            vec4 param_11 = _2362;\n            vec2 param_12 = _2332;\n            vec2 param_13 = _2166;\n            vec2 param_14 = _2342;\n            vec2 param_15 = _2352;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2176 > 0.5) && (_2176 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2403 = fa_dc_to_linear(param_16);\n                vec4 _14335 = tx;\n                _14335.x = _2403.x;\n                _14335.y = _2403.y;\n                _14335.z = _2403.z;\n                tx = _14335;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2324 * tex_a) * _2357.w, 0.0, 1.0)));\n        if (_2367.z > _2367.x)\n        {\n            vec4 param_17 = _2367;\n            vec2 param_18 = _2332;\n            vec2 param_19 = _2166;\n            vec2 param_20 = _2342;\n            vec2 param_21 = _2352;\n            vec4 _2447 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2176 > 1.5)\n            {\n                vec3 param_22 = _2447.xyz;\n                vec3 _2457 = fa_dc_to_srgb(param_22);\n                _2451 = _2457;\n            }\n            else\n            {\n                _2451 = _2447.xyz;\n            }\n            vec3 _2466 = (_2451 * 2.0) - vec3(1.0);\n            vec2 _2471 = _2466.xy * _2221.y;\n            vec3 _2493 = (normalize(_2249) * _2471.x) + (normalize(_2256) * _2471.y);\n            vec3 _2496 = normalize(normal);\n            normal = normalize(mix(_2496, normalize((_2496 * max(_2466.z, 0.0500000007450580596923828125)) + (_2493 - (_2496 * dot(_2496, _2493)))), vec3(clamp(_2324 * (_2377 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10471 = ix < org.x;\n    bool _10480;\n    if (!_10471)\n    {\n        _10480 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10480 = _10471;\n    }\n    bool _10488;\n    if (!_10480)\n    {\n        _10488 = iz < org.y;\n    }\n    else\n    {\n        _10488 = _10480;\n    }\n    bool _10497;\n    if (!_10488)\n    {\n        _10497 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10497 = _10488;\n    }\n    if (_10497)\n    {\n        return 0.0;\n    }\n    int _10507 = ((ix & 31) * 32) + (iz & 31);\n    int _10512 = base + (_10507 >> 2);\n    vec4 _10523 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10512 & 1023, _10512 >> 10), 0);\n    int _10526 = _10507 & 3;\n    float _10530;\n    if (_10526 == 0)\n    {\n        _10530 = _10523.x;\n    }\n    else\n    {\n        float _10538;\n        if (_10526 == 1)\n        {\n            _10538 = _10523.y;\n        }\n        else\n        {\n            float _10546;\n            if (_10526 == 2)\n            {\n                _10546 = _10523.z;\n            }\n            else\n            {\n                _10546 = _10523.w;\n            }\n            _10538 = _10546;\n        }\n        _10530 = _10538;\n    }\n    return float(y < (_10530 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10576 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10581 = _10576.xz - vec2(0.5);\n    vec2 _10584 = floor(_10581);\n    vec2 _10588 = _10581 - _10584;\n    int _10592 = int(_10584.x);\n    int _10596 = int(_10584.y);\n    int _10600 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10608 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10592;\n    int param_1 = _10596;\n    float _10616 = _10576.y;\n    float param_2 = _10616;\n    int param_3 = _10600;\n    ivec2 param_4 = _10608;\n    int _10624 = _10592 + 1;\n    int param_5 = _10624;\n    int param_6 = _10596;\n    float param_7 = _10616;\n    int param_8 = _10600;\n    ivec2 param_9 = _10608;\n    int _10638 = _10596 + 1;\n    int param_10 = _10592;\n    int param_11 = _10638;\n    float param_12 = _10616;\n    int param_13 = _10600;\n    ivec2 param_14 = _10608;\n    int param_15 = _10624;\n    int param_16 = _10638;\n    float param_17 = _10616;\n    int param_18 = _10600;\n    ivec2 param_19 = _10608;\n    float _10668 = _10588.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10668), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10668), _10588.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10258 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10268 = _10258 + vec3(dot(_10258, _10258.yzx + vec3(33.3300018310546875)));\n    return fract((_10268.x + _10268.y) * _10268.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10282 = floor(p);\n    vec2 _10285 = fract(p);\n    vec2 _10293 = (_10285 * _10285) * (vec2(3.0) - (_10285 * 2.0));\n    vec2 _10298 = mod(_10282, vec2(period));\n    vec2 _10305 = mod(_10282 + vec2(1.0), vec2(period));\n    vec2 param = _10298;\n    vec2 param_1 = vec2(_10305.x, _10298.y);\n    float _10317 = _10293.x;\n    vec2 param_2 = vec2(_10298.x, _10305.y);\n    vec2 param_3 = _10305;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10317), mix(fa_hash21(param_2), fa_hash21(param_3), _10317), _10293.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10360 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10360 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10368 = xz * 3.0;\n    vec2 _10374 = mod(floor(_10368), vec2(3840.0));\n    vec2 param = _10374 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10392 = fract(_10368) - vec2(0.5);\n    vec2 param_1 = _10374 + vec2(3.0);\n    vec2 param_2 = _10374 + vec2(29.0);\n    vec2 _10410 = _10392 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10374 + vec2(17.0);\n    float _10422 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10425 = length(_10410);\n    float _10430 = _10425 - (_10422 * 0.3499999940395355224609375);\n    return (_10410 / vec2(max(_10425, 9.9999997473787516355514526367188e-05))) * ((sin(_10430 * 70.0) * (((1.0 - _10422) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10430)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10392.x), abs(_10392.y))))) * _10360);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10684 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10684;\n    float _10688 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10688;\n    float _10692 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10692;\n    if (((_10684 <= 0.0) && (_10688 <= 0.0)) && (_10692 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10710 = 1.0 - fa_shelter(param);\n    float _10712 = wet;\n    float _10713 = _10712 * _10710;\n    wet = _10713;\n    float _10715 = snow;\n    float _10716 = _10715 * _10710;\n    snow = _10716;\n    float _10718 = pud;\n    float _10719 = _10718 * _10710;\n    pud = _10719;\n    if (((_10713 <= 0.0) && (_10716 <= 0.0)) && (_10719 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10734 = s.normal;\n    float _10738 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10734).y);\n    float _10741 = s.metallic;\n    float _10743 = 1.0 - clamp(_10741, 0.0, 1.0);\n    float _10747 = 1.0 - _10738;\n    float _10748 = wet * _10747;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10748) * _10743));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10748);\n    float _10771 = (0.300000011920928955078125 * _10748) * _10743;\n    if (_10771 > s.clearcoat)\n    {\n        s.clearcoat = _10771;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10784;\n    if (pud > 0.0)\n    {\n        _10784 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10784 = 0.0;\n    }\n    if (_10784 > 0.0)\n    {\n        vec2 _10802 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10802 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10802 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10835 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10784) * _10747;\n        if (_10835 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10835));\n            float _10850 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10850 > 0.0)\n            {\n                vec2 param_5 = _10802;\n                float param_6 = _10850;\n                float param_7 = fa_footprint;\n                vec2 _10862 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10862.x, 0.0, _10862.y) * _10835);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10835));\n            s.metallic *= (1.0 - _10835);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10835);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10835);\n            s.clearcoat = max(s.clearcoat, _10835);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10738 * 0.949999988079071044921875));\n    s.metallic *= _10747;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10738);\n    s.clearcoat *= _10747;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _11564 = float(3 << rootLevel);\n    float span = _11564;\n    vec3 _11570 = floor(rel / vec3(_11564));\n    bool _11573 = any(lessThan(_11570, vec3(0.0)));\n    bool _11581;\n    if (!_11573)\n    {\n        _11581 = any(greaterThanEqual(_11570, dims));\n    }\n    else\n    {\n        _11581 = _11573;\n    }\n    if (_11581)\n    {\n        return 0;\n    }\n    int _11601 = int((_11570.x + (dims.x * (_11570.y + (dims.y * _11570.z)))) + 0.5);\n    int param = base + (_11601 / 4);\n    int code = int(fa_light_texel(param)[_11601 & 3]);\n    vec3 org = _11570 * span;\n    int _11619 = rootLevel + 2;\n    for (int k = 0; (k < _11619) && (code > 0); k++)\n    {\n        float _11632 = span;\n        float _11633 = _11632 * 0.5;\n        span = _11633;\n        vec3 _11635 = org;\n        vec3 _11640 = step(_11635 + vec3(_11633), rel);\n        org = _11635 + (_11640 * _11633);\n        int _11658 = int(((_11640.x + (2.0 * _11640.y)) + (4.0 * _11640.z)) + 0.5);\n        int param_1 = (base + code) + (_11658 / 4);\n        code = int(fa_light_texel(param_1)[_11658 & 3]);\n    }\n    int _11675;\n    if (code < 0)\n    {\n        _11675 = -code;\n    }\n    else\n    {\n        _11675 = 0;\n    }\n    return _11675;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5669 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5672 = _5669.x;\n    float _5674 = _5669.z;\n    vec2 e = vec2(_5672, _5674);\n    if (_5669.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5674)) * ((_5672 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5672)) * ((_5674 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _11690 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _11698 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _11706 = fa_light_texel(param_2);\n    float _11710 = max(_11690.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11718 = (fa_world_pos - _11690.xyz) / vec3(_11710);\n    int _11725 = region + int(_11706.x + 0.5);\n    int param_3 = _11725;\n    vec3 param_4 = _11718;\n    vec3 param_5 = _11698.xyz;\n    int param_6 = int(_11698.w + 0.5);\n    int _11739 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11739 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _11753 = _11718 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11757 = _11725 + _11739;\n    int param_7 = _11757;\n    vec4 _11759 = fa_light_texel(param_7);\n    bool _11763 = _11759.x < 0.0;\n    int _11766;\n    if (_11763)\n    {\n        _11766 = min(int(_11759.y + 0.5), 8);\n    }\n    else\n    {\n        _11766 = 1;\n    }\n    float _11780 = 0.3257350027561187744140625 * n.y;\n    float _11784 = 0.3257350027561187744140625 * n.z;\n    float _11788 = 0.3257350027561187744140625 * n.x;\n    float _11795 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11802 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11811 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11818 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11831 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11841 = 8 + int(_11706.w);\n    int _11853;\n    float _11987;\n    float _12000;\n    float _12014;\n    for (int i = 0; i < _11766; i++)\n    {\n        if (_11763)\n        {\n            int param_8 = (_11757 + 1) + (i / 4);\n            _11853 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11853 = _11739;\n        }\n        int _11875 = _11725 + _11853;\n        int param_9 = _11875;\n        vec4 _11877 = fa_light_texel(param_9);\n        int _11882 = int(_11877.x + 0.5);\n        float _11886 = float(1 << _11882);\n        vec3 spot = _11718;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11763)\n        {\n            vec3 _11895 = spot;\n            vec3 _11897 = _11877.yzw;\n            vec3 _11904 = clamp(_11895, _11897, _11897 + vec3(3.0 * _11886));\n            float _11911 = 1.0 - (length(_11895 - _11904) / _11886);\n            within = _11911;\n            spot = _11904;\n            if (!(_11911 > 0.0))\n            {\n                continue;\n            }\n            float _11921 = 1.0 - within;\n            pull = within / max(_11921 * _11921, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11710 * _11886;\n            info.x = float(_11882);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _11944 = _11877.yzw;\n        vec3 _11948 = (spot - _11944) / vec3(_11886);\n        vec3 _11951 = floor(_11948);\n        vec3 _11952 = clamp(_11951, vec3(0.0), vec3(2.0));\n        vec3 _11957 = clamp(_11948 - _11952, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        for (int k = 0; k < _11841; k++)\n        {\n            float _11973 = float(k & 1);\n            float _11977 = float((k >> 1) & 1);\n            float _11981 = float((k >> 2) & 1);\n            if (_11973 > 0.5)\n            {\n                _11987 = _11957.x;\n            }\n            else\n            {\n                _11987 = 1.0 - _11957.x;\n            }\n            if (_11977 > 0.5)\n            {\n                _12000 = _11957.y;\n            }\n            else\n            {\n                _12000 = 1.0 - _11957.y;\n            }\n            if (_11981 > 0.5)\n            {\n                _12014 = _11957.z;\n            }\n            else\n            {\n                _12014 = 1.0 - _11957.z;\n            }\n            float w = (_11987 * _12000) * _12014;\n            vec3 _12028 = _11952 + vec3(_11973, _11977, _11981);\n            int _12041 = int(((_12028.x + (4.0 * _12028.y)) + (16.0 * _12028.z)) + 0.5);\n            int param_10 = (_11875 + 1) + (_12041 / 4);\n            int _12055 = int(fa_light_texel(param_10)[_12041 & 3]);\n            if (_12055 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12055 < 0))\n            {\n                continue;\n            }\n            vec2 _12082 = vec2(float(_12055 % 102) * 10.0, 1024.0 + (float(_12055 / 102) * 11.0));\n            vec2 param_11 = _12082 + vec2(9.5, 10.5);\n            vec3 _12101 = ((_11753 - (_11944 + (_12028 * _11886))) * _11710) - fa_gi_fetch(param_11).xyz;\n            float _12104 = length(_12101);\n            if (_12104 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12113 = _12101 / vec3(_12104);\n                float _12120 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12113, n)) * 0.5);\n                w *= (_12120 * _12120);\n                vec3 param_12 = _12113;\n                vec2 param_13 = (_12082 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                vec4 _12137 = fa_gi_fetch(param_13);\n                float _12144 = min(_12104 / _11706.y, 1.0);\n                float _12147 = _12137.x;\n                if (_12144 > _12147)\n                {\n                    float _12160 = max(_12137.y - (_12147 * _12147), 0.0);\n                    float _12165 = _12144 - _12147;\n                    float _12174 = _12160 / max(_12160 + (_12165 * _12165), 9.9999999600419720025001879548654e-13);\n                    w *= ((_12174 * _12174) * _12174);\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12082 + vec2(0.5, 10.5);\n            vec2 param_15 = _12082 + vec2(1.5, 10.5);\n            vec2 param_16 = _12082 + vec2(2.5, 10.5);\n            vec2 param_17 = _12082 + vec2(3.5, 10.5);\n            vec2 param_18 = _12082 + vec2(4.5, 10.5);\n            vec2 param_19 = _12082 + vec2(5.5, 10.5);\n            vec2 param_20 = _12082 + vec2(6.5, 10.5);\n            vec2 param_21 = _12082 + vec2(7.5, 10.5);\n            vec2 param_22 = _12082 + vec2(8.5, 10.5);\n            here += ((((((((((fa_gi_fetch(param_14).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_15).xyz * _11780)) + (fa_gi_fetch(param_16).xyz * _11784)) + (fa_gi_fetch(param_17).xyz * _11788)) + (fa_gi_fetch(param_18).xyz * _11795)) + (fa_gi_fetch(param_19).xyz * _11802)) + (fa_gi_fetch(param_20).xyz * _11811)) + (fa_gi_fetch(param_21).xyz * _11818)) + (fa_gi_fetch(param_22).xyz * _11831)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12282 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12282 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12282 / total));\n        weights += _12282;\n        if ((!_11763) || (_12282 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11951, vec3(1.0)), 2.0);\n        }\n        if (_11763 && (_12282 > strongest))\n        {\n            strongest = _12282;\n            spacing = _11710 * _11886;\n            info.x = float(_11882);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _11706.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12360 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _12365 = int(fa_mesh_fs_params[53].z + 0.5);\n    int used = 0;\n    float param_4;\n    vec3 param_5;\n    float spacings[8];\n    vec4 found[8];\n    for (int i = 0; (i < _12365) && (i < 8); i++)\n    {\n        int param = _12360;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12392 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        if (!(_12392.w > 0.0))\n        {\n            continue;\n        }\n        int at = used;\n        for (int j = used; j > 0; j--)\n        {\n            if (!(spacings[j - 1] > param_4))\n            {\n                break;\n            }\n            int _12432 = j - 1;\n            found[j] = found[_12432];\n            spacings[j] = spacings[_12432];\n            at = _12432;\n        }\n        found[at] = _12392;\n        spacings[at] = param_4;\n        if (at == 0)\n        {\n            fa_pv_info = param_5;\n        }\n        used++;\n    }\n    float left = 1.0;\n    vec3 acc = vec3(0.0);\n    for (int k = 0; k < used; k++)\n    {\n        float _12477 = left * found[k].w;\n        bool _12480 = !(left > 0.001000000047497451305389404296875);\n        bool _12487;\n        if (!_12480)\n        {\n            _12487 = !(_12477 > 0.0);\n        }\n        else\n        {\n            _12487 = _12480;\n        }\n        if (_12487)\n        {\n            continue;\n        }\n        acc += (found[k].xyz * _12477);\n        left -= _12477;\n    }\n    fa_pv_light = acc;\n    fa_pv_cover = 1.0 - left;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6489 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6497 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6500 = int(_6489);\n    int _6503 = int(_6497);\n    float _6513 = _6497 - float(_6503);\n    int _6568 = (_6500 * 9) + _6503;\n    int _6588 = ((_6500 + 1) * 9) + _6503;\n    return mix(mix(_6564[_6568], _6564[_6568 + 1], _6513), mix(_6564[_6588], _6564[_6588 + 1], _6513), _6489 - float(_6500));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14143 = false;\n    float _14144 = 1.0;\n    float _14145 = 1.0;\n    float _14146 = 1.0;\n    float _14147 = 0.0;\n    float _14148 = 0.0;\n    float _14149 = 0.0;\n    float _14150 = 0.0;\n    float _14152 = 1.0;\n    bool _14153 = false;\n    vec3 _14154 = vec3(0.0);\n    float _14155 = 1.0;\n    float _14156 = 1.0;\n    float _14157 = 1.0;\n    float _14158 = 0.0;\n    float _14159 = 0.0;\n    vec3 _14160 = vec3(1.0, 0.0, 0.0);\n    vec3 _14161 = vec3(0.0, 0.0, 1.0);\n    float _14162 = 1.0;\n    float _14163 = 1.0;\n    bool _14164 = false;\n    float _14165 = 0.0;\n    vec3 _14166 = vec3(1.0, 0.0, 0.0);\n    float _14167 = 0.0;\n    float _14168 = 0.0;\n    vec3 _14169 = vec3(1.0);\n    float _14170 = 0.0;\n    float _6647 = clamp(s.specular, 0.0, 1.0);\n    float _6651 = clamp(s.ior, 1.0, 3.0);\n    bool _6656 = (_6647 != 1.0) || (_6651 != 1.5);\n    bool _6664;\n    if (!_6656)\n    {\n        _6664 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6664 = _6656;\n    }\n    if (_6664)\n    {\n        float _6672 = (_6651 - 1.0) / (_6651 + 1.0);\n        f0 = mix(min(vec3(_6672 * _6672) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6647, s.albedo, vec3(metallic));\n        _14144 = mix(_6647, 1.0, metallic);\n        _14143 = true;\n    }\n    float _6699 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6699 > 0.0)\n    {\n        float _6707 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14147 = _6699;\n        _14148 = _6707;\n        float _6714 = _6707 * _6707;\n        _14149 = _6714;\n        _14150 = _6714 * _6714;\n        float _6726 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14152 = _6726;\n        _14145 = 1.0 - (_6699 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6726, 0.0, 1.0), 5.0))));\n        _14143 = true;\n    }\n    vec3 _6745 = max(s.sheen_color, vec3(0.0));\n    float _6754 = max(_6745.x, max(_6745.y, _6745.z));\n    if (_6754 > 0.0)\n    {\n        float _6762 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14153 = true;\n        _14154 = _6745;\n        _14155 = _6762;\n        _14156 = _6762 * _6762;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6762;\n        float _6779 = fa_sheen_albedo(param, param_1);\n        _14158 = _6779;\n        _14157 = 1.0 - min(_6754 * _6779, 1.0);\n        _14143 = true;\n    }\n    _14146 = _14145 * _14157;\n    float _6798 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6798 != 0.0)\n    {\n        vec3 _6813 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6813;\n        if (dot(_6813, _6813) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6825 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6825.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6825.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6825.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6829 = t;\n        vec3 _6830 = normalize(_6829);\n        t = _6830;\n        vec3 _6855 = normalize((_6830 * cos(s.anisotropy_rotation)) + ((cross(n, _6830) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14160 = _6855;\n        _14161 = cross(n, _6855);\n        float _6865 = roughness * roughness;\n        float _6871 = mix(_6865, 1.0, _6798 * _6798);\n        bool _6873 = _6798 > 0.0;\n        _14162 = _6873 ? _6871 : _6865;\n        _14163 = _6873 ? _6865 : _6871;\n        _14159 = _6798;\n        _14143 = true;\n    }\n    float _6890 = clamp(s.hair, 0.0, 1.0);\n    if (_6890 > 0.0)\n    {\n        vec3 _6905 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6905;\n        if (dot(_6905, _6905) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6916 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6916.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6916.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6916.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6920 = t_1;\n        vec3 _6921 = normalize(_6920);\n        t_1 = _6921;\n        vec3 _6930 = cross(n, _6921) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14166 = normalize((t_1 * s.hair_flow.x) + (_6930 * s.hair_flow.y));\n        }\n        else\n        {\n            _14166 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6930 * sin(s.anisotropy_rotation)));\n        }\n        _14164 = true;\n        _14165 = _6890;\n        _14167 = clamp(s.hair_shift, -1.0, 1.0);\n        _14168 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14169 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14170 = clamp(s.hair_wrap, 0.0, 1.0) * _6890;\n        _14143 = true;\n    }\n    return FaLayers(_14143, _14144, _14145, _14146, _14147, _14148, _14149, _14150, i.world_normal, _14152, _14153, _14154, _14155, _14156, _14157, _14158, _14159, _14160, _14161, _14162, _14163, _14164, _14165, _14166, _14167, _14168, _14169, _14170);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5649 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5649;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6301 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6306 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6301 > 0.0005000000237487256526947021484375)\n    {\n        if (_6306)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6301;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6301;\n        }\n    }\n    bool _6356 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6356)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6387 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6387)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6306 || _6356) || _6387)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10950 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10955 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10960 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10965 = fa_light_texel(param_3);\n    bool _10968 = _10965.z < 0.5;\n    bool _10976;\n    if (!_10968)\n    {\n        _10976 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10976 = _10968;\n    }\n    if (_10976)\n    {\n        return vec3(0.0);\n    }\n    float _10983 = max(_10950.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10986 = _10955.xyz;\n    vec3 _10990 = _10950.xyz;\n    vec3 _10994 = (fa_world_pos - _10990) / vec3(_10983);\n    vec3 _11003 = min(_10994 + vec3(0.5), (_10986 - vec3(0.5)) - _10994);\n    float _11012 = min(_11003.x, min(_11003.y, _11003.z));\n    if (!(_11012 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11027 = _10986 - vec3(1.0);\n    vec3 _11028 = clamp(_10994, vec3(0.0), _11027);\n    vec3 _11036 = min(floor(_11028), max(_10986 - vec3(2.0), vec3(0.0)));\n    vec3 _11040 = _11028 - _11036;\n    vec3 _11051 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10983));\n    int _11056 = int(_10960.y + 0.5);\n    float _11061 = 0.3257350027561187744140625 * n.y;\n    float _11065 = 0.3257350027561187744140625 * n.z;\n    float _11069 = 0.3257350027561187744140625 * n.x;\n    float _11076 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11083 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11092 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11099 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11112 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11119 = 8 + int(_10965.w);\n    float _11146;\n    float _11159;\n    float _11173;\n    for (int k = 0; k < _11119; k++)\n    {\n        float _11132 = float(k & 1);\n        float _11136 = float((k >> 1) & 1);\n        float _11140 = float((k >> 2) & 1);\n        if (_11132 > 0.5)\n        {\n            _11146 = _11040.x;\n        }\n        else\n        {\n            _11146 = 1.0 - _11040.x;\n        }\n        if (_11136 > 0.5)\n        {\n            _11159 = _11040.y;\n        }\n        else\n        {\n            _11159 = 1.0 - _11040.y;\n        }\n        if (_11140 > 0.5)\n        {\n            _11173 = _11040.z;\n        }\n        else\n        {\n            _11173 = 1.0 - _11040.z;\n        }\n        float _11183 = (_11146 * _11159) * _11173;\n        if (!(_11183 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11196 = min(_11036 + vec3(_11132, _11136, _11140), _11027);\n        int _11216 = int(((_10960.x + _11196.x) + (_10955.x * (_11196.y + (_10955.y * _11196.z)))) + 0.5);\n        vec2 _11230 = vec2(float(_11216 % _11056) * 10.0, 1024.0 + (float(_11216 / _11056) * 11.0));\n        vec2 param_4 = _11230 + vec2(9.5, 10.5);\n        vec4 _11238 = fa_gi_fetch(param_4);\n        bool _11241 = _11238.y < 0.5;\n        bool _11250;\n        if (!_11241)\n        {\n            _11250 = _11238.x > _10965.y;\n        }\n        else\n        {\n            _11250 = _11241;\n        }\n        if (_11250)\n        {\n            continue;\n        }\n        vec3 _11262 = _11051 - (_10990 + (_11196 * _10983));\n        float _11265 = length(_11262);\n        vec3 _11271 = _11262 / vec3(max(_11265, 9.9999997473787516355514526367188e-05));\n        float _11281 = max(9.9999997473787516355514526367188e-05, (dot(-_11271, n) + 1.0) * 0.5);\n        float w = _11183 * (_11281 * _11281);\n        vec3 param_5 = _11271;\n        vec2 param_6 = (_11230 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11300 = fa_gi_fetch(param_6);\n        float _11307 = _11265 / max(_10960.z, 9.9999997473787516355514526367188e-05);\n        float _11310 = _11300.x;\n        if (_11307 > _11310)\n        {\n            float _11323 = max(_11300.y - (_11310 * _11310), 0.0);\n            float _11328 = _11307 - _11310;\n            float _11337 = _11323 / max(_11323 + (_11328 * _11328), 9.9999999600419720025001879548654e-13);\n            w *= ((_11337 * _11337) * _11337);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11230 + vec2(0.5, 10.5);\n        vec2 param_8 = _11230 + vec2(1.5, 10.5);\n        vec2 param_9 = _11230 + vec2(2.5, 10.5);\n        vec2 param_10 = _11230 + vec2(3.5, 10.5);\n        vec2 param_11 = _11230 + vec2(4.5, 10.5);\n        vec2 param_12 = _11230 + vec2(5.5, 10.5);\n        vec2 param_13 = _11230 + vec2(6.5, 10.5);\n        vec2 param_14 = _11230 + vec2(7.5, 10.5);\n        vec2 param_15 = _11230 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11061)) + (fa_gi_fetch(param_9).xyz * _11065)) + (fa_gi_fetch(param_10).xyz * _11069)) + (fa_gi_fetch(param_11).xyz * _11076)) + (fa_gi_fetch(param_12).xyz * _11083)) + (fa_gi_fetch(param_13).xyz * _11092)) + (fa_gi_fetch(param_14).xyz * _11099)) + (fa_gi_fetch(param_15).xyz * _11112)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11012 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11461;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11461 = _10965.x;\n    }\n    else\n    {\n        _11461 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10960.w * _11461);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11481 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11489;\n    if (_11481)\n    {\n        _11489 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11489 = _11481;\n    }\n    vec4 _11490;\n    if (_11489)\n    {\n        _11490 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11490 = fa_mesh_fs_params[0];\n    }\n    vec3 _11502 = normalize(_11490.xyz - fa_world_pos);\n    int _11507 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11512 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11512) && (k < 8); k++)\n    {\n        int param = _11507 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11502;\n        vec3 _11537 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11542 = param_3 * left;\n        acc += (_11537 * _11542);\n        left -= _11542;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _12614 = 1.0 - fa_pv_cover;\n    float left = _12614;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_12614 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _12629 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12629;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12670 = vec4(fa_world_pos, 1.0);\n        vec2 _12689 = vec2(dot(fa_mesh_fs_params[26], _12670), dot(fa_mesh_fs_params[27], _12670)) / vec2(max(dot(fa_mesh_fs_params[28], _12670), 9.9999997473787516355514526367188e-05));\n        float _12698;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12698 = (_12689.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12698 = 0.5 - (_12689.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12689.x * 0.5) + 0.5, _12698) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8477;\n    if (fa_lm.z > 0.5)\n    {\n        _8477 = 0.0;\n    }\n    else\n    {\n        _8477 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8490 = _8477 < 1.0;\n    bool _8496;\n    if (_8490)\n    {\n        int param = li;\n        _8496 = fa_light_baked(param);\n    }\n    else\n    {\n        _8496 = _8490;\n    }\n    return _8496 ? _8477 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8751 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8757;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8757 = normalize(_8751);\n    }\n    else\n    {\n        _8757 = normalize(_8751 - world_pos);\n    }\n    vec3 _8772;\n    if (dot(gn, _8757) < 0.0)\n    {\n        _8772 = -gn;\n    }\n    else\n    {\n        _8772 = gn;\n    }\n    return _8772;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1077 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1090 = (c - (ru * hx)) - p;\n        vec3 _1096 = ru * (2.0 * hx);\n        float _1102 = max(dot(_1096, _1096), 9.9999999392252902907785028219223e-09);\n        float _1106 = dot(_1090, _1096);\n        float t = clamp((-_1106) / _1102, 0.0, 1.0);\n        if (_1077)\n        {\n            float _1121 = dot(r, _1096);\n            float _1127 = _1102 - (_1121 * _1121);\n            if (abs(_1127) > (9.9999997473787516355514526367188e-06 * _1102))\n            {\n                t = clamp(((dot(r, _1090) * _1121) - _1106) / _1127, 0.0, 1.0);\n            }\n        }\n        return (p + _1090) + (_1096 * t);\n    }\n    vec3 q = p;\n    float _1159 = dot(r, axis);\n    bool _1167;\n    if (_1077)\n    {\n        _1167 = abs(_1159) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1167 = _1077;\n    }\n    if (_1167)\n    {\n        float _1177 = dot(c - p, axis) / _1159;\n        if (_1177 > 0.0)\n        {\n            q = p + (r * _1177);\n        }\n    }\n    vec3 _1190 = q - c;\n    vec2 xy = vec2(dot(_1190, ru), dot(_1190, uu));\n    if (shape > 0.5)\n    {\n        float _1205 = length(xy);\n        if (_1205 > hx)\n        {\n            xy *= (hx / _1205);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _764 = abs(d);\n    float _766 = _764.x;\n    float _768 = _764.y;\n    bool _769 = _766 >= _768;\n    bool _777;\n    if (_769)\n    {\n        _777 = _766 >= _764.z;\n    }\n    else\n    {\n        _777 = _769;\n    }\n    int _778;\n    if (_777)\n    {\n        _778 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _792;\n        if (_768 >= _764.z)\n        {\n            _792 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _792 = (d.z > 0.0) ? 4 : 5;\n        }\n        _778 = _792;\n    }\n    return _778;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _997 = dot(d, right);\n    float _1001 = dot(d, up);\n    float _1012;\n    if (((_997 * _997) + (_1001 * _1001)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1012 = atan(_1001, _997) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1012 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1012 - floor(_1012)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1243 = fa_light_base(param);\n    bool _1247 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1243;\n    vec4 _1251 = fa_light_texel(param_1);\n    int param_2 = _1243 + 1;\n    vec4 _1256 = fa_light_texel(param_2);\n    float _1259 = _1256.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1270 = _1247 && (_1259 > 2.5);\n    fa_light_is_area = _1270;\n    bool _1272 = _1259 < 0.5;\n    vec3 l;\n    if (_1272)\n    {\n        l = normalize(_1251.xyz);\n        if (_1247)\n        {\n            int param_3 = _1243 + 6;\n            vec4 _1286 = fa_light_texel(param_3);\n            if (_1286.z > 0.5)\n            {\n                int param_4 = _1243 + 4;\n                vec4 _1296 = fa_light_texel(param_4);\n                int param_5 = _1243 + 5;\n                vec4 _1301 = fa_light_texel(param_5);\n                vec2 param_6 = _1286.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1296.xyz) * _1296.w, (-dot(world_pos, _1301.xyz)) * _1301.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1331 = _1251.xyz;\n        vec3 _1333 = _1331 - world_pos;\n        vec3 to_light = _1333;\n        float _1336 = length(_1333);\n        float reach = _1336;\n        bool front = true;\n        if (_1270)\n        {\n            int param_8 = _1243 + 7;\n            reach = max(_1336 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1243 + 4;\n            vec4 _1360 = fa_light_texel(param_9);\n            int param_10 = _1243 + 5;\n            vec4 _1365 = fa_light_texel(param_10);\n            int param_11 = _1243 + 6;\n            vec4 _1370 = fa_light_texel(param_11);\n            float _1371 = _1370.w;\n            int param_12 = _1243 + 2;\n            vec3 _1378 = normalize(fa_light_texel(param_12).xyz);\n            bool _1380 = _1371 > 1.5;\n            bool _1388;\n            if (!_1380)\n            {\n                _1388 = dot(_1378, to_light) < 0.0;\n            }\n            else\n            {\n                _1388 = _1380;\n            }\n            front = _1388;\n            vec3 r = vec3(0.0);\n            bool _1394 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1405;\n            if (_1394)\n            {\n                _1405 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1405 = _1394;\n            }\n            vec4 _1406;\n            if (_1405)\n            {\n                _1406 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1406 = fa_mesh_fs_params[0];\n            }\n            vec3 _1419 = _1406.xyz - world_pos;\n            bool _1423 = dot(n, n) > 0.5;\n            bool _1431;\n            if (_1423)\n            {\n                _1431 = dot(_1419, _1419) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1431 = _1423;\n            }\n            if (_1431)\n            {\n                r = reflect(-normalize(_1419), normalize(n));\n            }\n            vec3 param_13 = _1331;\n            vec3 param_14 = _1378;\n            vec3 param_15 = _1360.xyz;\n            vec3 param_16 = _1365.xyz;\n            float param_17 = _1360.w;\n            float param_18 = _1365.w;\n            float param_19 = _1371;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1467 = length(to_light);\n        dist = _1467;\n        l = to_light / vec3(max(_1467, 9.9999997473787516355514526367188e-05));\n        float _1481 = reach / max(_1251.w, 0.001000000047497451305389404296875);\n        float _1487 = clamp(1.0 - (_1481 * _1481), 0.0, 1.0);\n        float _1489;\n        if (front)\n        {\n            _1489 = _1487 * _1487;\n        }\n        else\n        {\n            _1489 = 0.0;\n        }\n        atten = _1489;\n        bool _1500 = _1259 < 2.5;\n        if ((_1259 > 1.5) && _1500)\n        {\n            int param_22 = _1243 + 2;\n            vec4 _1508 = fa_light_texel(param_22);\n            float _1518 = _1508.w;\n            int param_23 = _1243 + 3;\n            vec4 _1523 = fa_light_texel(param_23);\n            float _1524 = _1523.x;\n            float cos_inner = _1524;\n            if (_1524 > 1.5)\n            {\n                cos_inner = mix(_1518, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1518, cos_inner, dot(-l, normalize(_1508.xyz)));\n        }\n        if (_1247 && (_1259 < 1.5))\n        {\n            int param_24 = _1243 + 6;\n            vec4 _1548 = fa_light_texel(param_24);\n            if (_1548.z > 0.5)\n            {\n                vec3 _1556 = -to_light;\n                int param_25 = _1243 + 4;\n                int param_26 = _1243 + 5;\n                vec3 _1570 = fa_light_texel(param_25).xyz;\n                vec3 _1574 = fa_light_texel(param_26).xyz;\n                vec3 _1583 = vec3(dot(_1556, _1570), dot(_1556, _1574), dot(_1556, cross(_1570, _1574)));\n                vec3 param_27 = _1583;\n                int _1587 = fa_cube_face(param_27);\n                int param_28 = _1587;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1614 = vec2(dot(_1583, cross(param_29, param_30)), dot(_1583, param_30)) / vec2(max(dot(_1583, param_29), 9.9999997473787516355514526367188e-05));\n                int _1618 = _1587 / 3;\n                vec2 param_31 = _1548.xy + (vec2(float(_1587 - (_1618 * 3)), float(_1618)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1614.x), 0.5 - (0.5 * _1614.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1243 + 7;\n            vec4 _1648 = fa_light_texel(param_33);\n            if (_1648.z > 0.5)\n            {\n                int param_34 = _1243 + 2;\n                int param_35 = _1243 + 4;\n                int param_36 = _1243 + 5;\n                vec2 param_37 = _1648.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1247 && _1500)\n            {\n                int param_42 = _1243 + 6;\n                vec4 _1695 = fa_light_texel(param_42);\n                int param_43 = _1243 + 7;\n                vec4 _1700 = fa_light_texel(param_43);\n                bool _1703 = _1695.z > 0.5;\n                bool _1710;\n                if (!_1703)\n                {\n                    _1710 = _1700.z > 0.5;\n                }\n                else\n                {\n                    _1710 = _1703;\n                }\n                if (_1710)\n                {\n                    int param_44 = _1243 + 2;\n                    vec4 _1717 = fa_light_texel(param_44);\n                    vec3 _1721 = normalize(_1717.xyz);\n                    int param_45 = _1243 + 4;\n                    vec4 _1726 = fa_light_texel(param_45);\n                    int param_46 = _1243 + 5;\n                    vec4 _1731 = fa_light_texel(param_46);\n                    if (_1703)\n                    {\n                        vec3 _1739 = -to_light;\n                        float _1746 = _1717.w;\n                        float _1762 = 0.5 / max(dot(_1739, _1721) * (sqrt(max(1.0 - (_1746 * _1746), 0.0)) / max(_1746, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1695.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1739, _1726.xyz) * _1762), 0.5 - (dot(_1739, _1731.xyz) * _1762));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1700.z > 0.5)\n                    {\n                        vec2 param_49 = _1700.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1721;\n                        vec3 param_52 = _1726.xyz;\n                        vec3 param_53 = _1731.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14131 = _1256.xyz * atten;\n    if (_1247)\n    {\n        _14131 *= fa_light_tint;\n    }\n    int _1831;\n    if (_1272)\n    {\n        _1831 = 0;\n    }\n    else\n    {\n        _1831 = ((_1259 > 1.5) && (_1259 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14131, atten, 1.0, dist, _1831);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2575;\n    if (i == 0)\n    {\n        _2575 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2593;\n        if (i == 1)\n        {\n            _2593 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2601;\n            if (i == 2)\n            {\n                _2601 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2601 = fa_shadows[24].w;\n            }\n            _2593 = _2601;\n        }\n        _2575 = _2593;\n    }\n    return _2575;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3044 = fa_vsm_texel(param);\n    int _3047 = entry & 3;\n    float _3050;\n    if (_3047 == 0)\n    {\n        _3050 = _3044.x;\n    }\n    else\n    {\n        float _3058;\n        if (_3047 == 1)\n        {\n            _3058 = _3044.y;\n        }\n        else\n        {\n            float _3066;\n            if (_3047 == 2)\n            {\n                _3066 = _3044.z;\n            }\n            else\n            {\n                _3066 = _3044.w;\n            }\n            _3058 = _3066;\n        }\n        _3050 = _3058;\n    }\n    return _3050;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3093 = 0.125 * exp2(float(level));\n    float _3099 = exp2(float(got - level));\n    float _3122 = _3093 * _3099;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3093)) + vec2(0.5))) / vec2(_3099)) * _3122), _3122, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3141 = 0.125 * exp2(float(level));\n    vec2 _3150 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3141));\n    float _3152 = _3150.x;\n    bool _3153 = _3152 < 0.0;\n    bool _3160;\n    if (!_3153)\n    {\n        _3160 = _3150.y < 0.0;\n    }\n    else\n    {\n        _3160 = _3153;\n    }\n    bool _3167;\n    if (!_3160)\n    {\n        _3167 = _3152 >= 64.0;\n    }\n    else\n    {\n        _3167 = _3160;\n    }\n    bool _3174;\n    if (!_3167)\n    {\n        _3174 = _3150.y >= 64.0;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    if (_3174)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3190 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3150)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3190.y * 64) + _3190.x;\n    float _3202 = fa_vsm_entry(param, param_1);\n    if (_3202 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3214 = (int(_3202 + 0.5) >> 14) & 15;\n    if (_3214 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3214;\n        vec2 param_4 = _3150;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3202);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3150 * _3141), _3141, _3202);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3251 = int(found.w + 0.5);\n    int _3259 = (_3251 & 16383) - 1;\n    int _3265 = int(fa_shadows[44].w + 0.5);\n    float _3269 = found.z * 0.0078125;\n    float _3274;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3274 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3274 = found.z * 0.01171875;\n    }\n    float _3287 = _3274 * b.z;\n    int _3313 = _3259 / _3265;\n    vec2 _3324 = vec2(float(_3259 - (_3313 * _3265)), float(_3313)) * 136.0;\n    uv = ((_3324 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3287)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3324 + vec2(0.5)) / fa_shadows[46].xy, (_3324 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3358 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3363;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3363 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3363 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3287)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3363 * (1.0 + (0.5 * b.w))) / _3358), _3269, _3358, ((_3269 * min(b.w, 3.0)) * 0.5) / _3358);\n    fa_vsm_fresh = float(_3251 >> 18);\n    return (_3251 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2891 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2896 = clamp(dot(n, l), 0.0, 1.0);\n    float _2902 = sqrt(1.0 - (_2896 * _2896));\n    float _2910 = min(_2902 / max(_2896, 0.20000000298023223876953125), 4.0);\n    float _2915;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2915 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2915 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2940 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2915 * _2902)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2940.xy;\n    z = vec4(0.0);\n    float _2948 = _2940.x;\n    bool _2951 = _2948 < rect.x;\n    bool _2960;\n    if (!_2951)\n    {\n        _2960 = _2948 > rect.z;\n    }\n    else\n    {\n        _2960 = _2951;\n    }\n    bool _2969;\n    if (!_2960)\n    {\n        _2969 = _2940.y < rect.y;\n    }\n    else\n    {\n        _2969 = _2960;\n    }\n    bool _2978;\n    if (!_2969)\n    {\n        _2978 = _2940.y > rect.w;\n    }\n    else\n    {\n        _2978 = _2969;\n    }\n    bool _2985;\n    if (!_2978)\n    {\n        _2985 = _2940.z > 1.0;\n    }\n    else\n    {\n        _2985 = _2978;\n    }\n    if (_2985)\n    {\n        return false;\n    }\n    float _2994;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2994 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2994 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2940.z - ((_2994 * (1.0 + (0.5 * _2910))) / _2891), fa_shadows[ci * 1 + 20].x, _2891, ((fa_shadows[ci * 1 + 20].x * min(_2910, 3.0)) * 0.5) / _2891);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2634 = fa_shadow_depth(param, param_1);\n    float _2638;\n    if (conv.x < 0.5)\n    {\n        _2638 = _2634;\n    }\n    else\n    {\n        _2638 = (conv.y * conv.z) / (conv.z - (_2634 * (conv.z - conv.y)));\n    }\n    return _2638;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2536;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2536 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2536 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2536, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2684 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2690 = vec2(cos(_2684), sin(_2684));\n    vec2 dir = _2690;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2699;\n        if (k < 0.0)\n        {\n            _2699 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2699 = k;\n        }\n        float _2722 = clamp((_2699 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2740 = sqrt((float(i) + 0.5) * 0.0625) * _2722;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2740));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2754 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2754 < (zr - (_2740 * plane)))\n            {\n                sum += _2754;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2782 = sum / cnt;\n        float _2792;\n        if (k < 0.0)\n        {\n            _2792 = (-k) / max(_2782, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2792 = k;\n        }\n        fa_shadow_want = ((max(zr - _2782, 0.0) * unit) * _2792) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2690;\n    }\n    float lit = 0.0;\n    int _2826 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2826; i_1++)\n    {\n        float _2845 = sqrt((float(i_1) + 0.5) / float(_2826)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2845));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2845 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2826);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4347 = int(fa_shadows[25].x + 0.5);\n    if (_4347 < 1)\n    {\n        return 1.0;\n    }\n    bool _4356 = fa_shadows[29].y > 0.5;\n    float _4366 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4369;\n    if (_4356)\n    {\n        _4369 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4347 - 1;\n        _4369 = fa_shadow_split_at(param);\n    }\n    if (_4366 > _4369)\n    {\n        return 1.0;\n    }\n    int _4391 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4356)\n    {\n        int _4408 = int(fa_shadows[45].w + 0.5);\n        float _4423 = log2(max(((fa_shadows[45].x * _4366) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4428 = clamp(int(floor(_4423)), 0, _4408);\n        own = _4428;\n        if (((fa_shadows[25].y > 0.0) && (_4423 > 0.0)) && (_4428 < _4408))\n        {\n            t = clamp((fract(_4423) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4453 = (_4391 == 2) && (own < _4408);\n        wide = _4453;\n        int _4455;\n        if (_4453)\n        {\n            _4455 = min((own + 2), _4408);\n        }\n        else\n        {\n            _4455 = own;\n        }\n        m = _4455;\n        end = _4408 + 1;\n        tries = _4408 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4471 = _4347 > 1;\n        bool _4478;\n        if (_4471)\n        {\n            _4478 = _4366 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4478 = _4471;\n        }\n        if (_4478)\n        {\n            m = 1;\n        }\n        bool _4482 = _4347 > 2;\n        bool _4489;\n        if (_4482)\n        {\n            _4489 = _4366 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4489 = _4482;\n        }\n        if (_4489)\n        {\n            m = 2;\n        }\n        bool _4493 = _4347 > 3;\n        bool _4500;\n        if (_4493)\n        {\n            _4500 = _4366 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4500 = _4493;\n        }\n        if (_4500)\n        {\n            m = 3;\n        }\n        int _4504 = min(_4347, 4);\n        end = _4504;\n        tries = _4504;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4356)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4540 = clamp(dot(n, l), 0.0, 1.0);\n        float _4546 = sqrt(1.0 - (_4540 * _4540));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4546, min(_4546 / max(_4540, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4639;\n    int _4710;\n    float _4738;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4356)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4593 = fa_vsm_page_at(param_1, param_2);\n            float _4595 = _4593.w;\n            bool _4596 = _4595 >= 0.0;\n            has = _4596;\n            none = (_4595 > (-1.5)) && (!_4596);\n            if (_4596)\n            {\n                vec4 param_3 = _4593;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4616 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4616;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4632 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4632;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4639 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4639 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4391;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4639;\n            float _4681 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4681;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4710 = end;\n            }\n            else\n            {\n                _4710 = m + 1;\n            }\n            m = _4710;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4356)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4738 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4738 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4757 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4738, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4366 - (fa_shadow_split_at(param_29) - _4757)) / _4757, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4356)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4356)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4806 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4366 - (fa_shadows[24].x - _4806)) / _4806, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4827;\n        if ((found + 1) < _4347)\n        {\n            _4827 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4827 = 1.0;\n        }\n        s = mix(s, _4827, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4999 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5005;\n    if (_4999)\n    {\n        _5005 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5005 = _4999;\n    }\n    if (_5005)\n    {\n        float _5019 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5027 = vec4(fa_world_pos, 1.0);\n        float _5033 = dot(fa_mesh_fs_params[28], _5027);\n        if (_5033 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5052 = vec2(dot(fa_mesh_fs_params[26], _5027), dot(fa_mesh_fs_params[27], _5027)) / vec2(_5033);\n            float _5057 = (_5052.x * 0.5) + 0.5;\n            float _5061;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5061 = (_5052.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5061 = 0.5 - (_5052.y * 0.5);\n            }\n            bool _5077 = _5057 >= 0.0;\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5057 < 1.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            bool _5089;\n            if (_5083)\n            {\n                _5089 = _5061 >= 0.0;\n            }\n            else\n            {\n                _5089 = _5083;\n            }\n            bool _5095;\n            if (_5089)\n            {\n                _5095 = _5061 < 1.0;\n            }\n            else\n            {\n                _5095 = _5089;\n            }\n            if (_5095)\n            {\n                vec4 _5120 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5057, _5061) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5123 = _5120.w > 0.5;\n                bool _5139;\n                if (_5123)\n                {\n                    _5139 = abs(_5019 - _5120.x) <= (((0.00200000009499490261077880859375 * _5019) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5139 = _5123;\n                }\n                if (_5139)\n                {\n                    rt_hit = true;\n                    rt_vis = _5120.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5146 = !rt_hit;\n    bool _5153;\n    if (!_5146)\n    {\n        _5153 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5153 = _5146;\n    }\n    if (_5153)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5162 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5162;\n    }\n    if (rt_hit)\n    {\n        float _5169;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5169 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5169 = rt_vis;\n        }\n        return _5169;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5192 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5195 = _5192.w > 0.5;\n    bool _5205;\n    if (_5195)\n    {\n        _5205 = abs(d - _5192.x) <= tol;\n    }\n    else\n    {\n        _5205 = _5195;\n    }\n    if (_5205)\n    {\n        best = min(best, mod(floor(_5192.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3422 = int(face.y + 0.5);\n    int _3433 = 32 >> _3422;\n    int _3436 = 32 >> ((want < _3422) ? _3422 : want);\n    int n = _3436;\n    vec2 _3448 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3460 = ivec2(clamp(floor(_3448 * float(_3436)), vec2(0.0), vec2(float(_3436 - 1))));\n    ivec2 page = _3460;\n    int _3478 = (((((_3433 * _3433) - (_3436 * _3436)) * 4) / 3) + (_3460.y * _3436)) + _3460.x;\n    int param = int(face.x + 0.5) + (_3478 >> 2);\n    vec4 _3488 = fa_light_texel(param);\n    int _3491 = _3478 & 3;\n    float _3495;\n    if (_3491 == 0)\n    {\n        _3495 = _3488.x;\n    }\n    else\n    {\n        float _3503;\n        if (_3491 == 1)\n        {\n            _3503 = _3488.y;\n        }\n        else\n        {\n            float _3511;\n            if (_3491 == 2)\n            {\n                _3511 = _3488.z;\n            }\n            else\n            {\n                _3511 = _3488.w;\n            }\n            _3503 = _3511;\n        }\n        _3495 = _3503;\n    }\n    if (_3495 < 0.5)\n    {\n        return -1;\n    }\n    int _3530 = int(_3495 + 0.5);\n    int _3534 = (_3530 >> 14) & 15;\n    int _3536 = 32 >> _3534;\n    n = _3536;\n    float _3539 = float(_3536);\n    page = ivec2(clamp(floor(_3448 * _3539), vec2(0.0), vec2(float(_3536 - 1))));\n    int _3551 = (_3530 & 16383) - 1;\n    int _3556 = int(fa_shadows[44].w + 0.5);\n    float _3567 = ((2.0 * face.z) * q.z) / (_3539 * 128.0);\n    float _3572;\n    if (biases.y > 0.0)\n    {\n        _3572 = biases.y;\n    }\n    else\n    {\n        _3572 = 1.5 * _3567;\n    }\n    vec3 _3586 = q + (dq * _3572);\n    float _3594 = _3586.z;\n    int _3614 = _3551 / _3556;\n    vec2 _3624 = vec2(float(_3551 - (_3614 * _3556)), float(_3614)) * 136.0;\n    uv = ((_3624 + vec2(4.0)) + clamp(((((_3586.xy / vec2((2.0 * face.z) * max(_3594, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3624 + vec2(0.5)) / fa_shadows[46].xy, (_3624 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3654;\n    if (biases.x > 0.0)\n    {\n        _3654 = biases.x;\n    }\n    else\n    {\n        _3654 = 1.5 * _3567;\n    }\n    z = vec4(_3594 - (_3654 * (1.0 + (0.5 * biases.z))), _3567, (_3567 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3530 >> 18);\n    return _3534;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3688 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3695;\n    if (!_3688)\n    {\n        _3695 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3695 = _3688;\n    }\n    if (_3695)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3708 = fa_light_texel(param);\n    float _3709 = _3708.x;\n    if (_3709 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3718 = int(_3709 + 0.5);\n    int param_1 = _3718;\n    vec4 _3722 = fa_light_texel(param_1);\n    int param_2 = _3718 + 1;\n    vec4 _3727 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3730 = _3722.y;\n    if (_3730 > 0.0)\n    {\n        float _3747 = 1.0 - smoothstep(0.75 * _3730, _3730, length(world - fa_shadows[27].xyz));\n        fade = _3747;\n        if (_3747 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3755 = _3722.x;\n    bool _3756 = _3755 > 2.5;\n    int face = 0;\n    bool _3760 = _3755 > 3.5;\n    bool _3772;\n    if (!_3760)\n    {\n        bool _3765 = !_3756;\n        bool _3771;\n        if (_3765)\n        {\n            _3771 = _3755 > 1.5;\n        }\n        else\n        {\n            _3771 = _3765;\n        }\n        _3772 = _3771;\n    }\n    else\n    {\n        _3772 = _3760;\n    }\n    if (_3772)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3786 = clamp(dot(n, l), 0.0, 1.0);\n    float _3792 = sqrt(1.0 - (_3786 * _3786));\n    int _3797 = int(_3722.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3756)\n    {\n        int param_4 = _3718 + 2;\n        vec4 _3816 = fa_light_texel(param_4);\n        int param_5 = (_3718 + 3) + face;\n        vec4 _3823 = fa_light_texel(param_5);\n        if (_3823.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3834 = world - lpos;\n        vec3 axis;\n        if (_3760)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3834;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3792;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3718 + 4;\n            vec3 _3864 = fa_light_texel(param_12).xyz;\n            int param_13 = _3718 + 5;\n            vec3 _3870 = fa_light_texel(param_13).xyz;\n            int param_14 = _3718 + 6;\n            vec3 _3876 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3834, _3864), dot(_3834, _3870), dot(_3834, _3876));\n            vec3 _3896 = vec3(dot(n, _3864), dot(n, _3870), dot(n, _3876));\n            axis = _3896;\n            dq = _3896 * _3792;\n        }\n        planes = _3816.xy;\n        bool _3906 = q.z < _3816.x;\n        bool _3915;\n        if (!_3906)\n        {\n            _3915 = q.z > planes.y;\n        }\n        else\n        {\n            _3915 = _3906;\n        }\n        bool _3928;\n        if (!_3915)\n        {\n            _3928 = abs(q.x) > (_3816.w * q.z);\n        }\n        else\n        {\n            _3928 = _3915;\n        }\n        bool _3941;\n        if (!_3928)\n        {\n            _3941 = abs(q.y) > (_3816.w * q.z);\n        }\n        else\n        {\n            _3941 = _3928;\n        }\n        if (_3941)\n        {\n            return 1.0;\n        }\n        float _3948 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3727.xy, min(sqrt(1.0 - (_3948 * _3948)) / max(abs(dot(n, _3834)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3823.xy, _3816.w, 0.0);\n        int _4021 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3816.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3727.z)), int(_3823.z + 0.5), 5);\n        own = _4021;\n        bool _4026 = (_3797 == 2) && (_4021 < 5);\n        wide = _4026;\n        tries = _4026 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4035 = (_3718 + 2) + (face * 6);\n        int param_15 = _4035;\n        int param_16 = _4035 + 1;\n        int param_17 = _4035 + 3;\n        vec4 _4049 = fa_light_texel(param_17);\n        int param_18 = _4035 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4035 + 5;\n        vec4 _4058 = fa_light_texel(param_19);\n        float _4070 = _4058.x * max(dot(_4049, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4087 = clamp(dot(n, _4049.xyz), -1.0, 1.0);\n        float _4106 = min(sqrt(1.0 - (_4087 * _4087)) / max(abs(dot(n, world - lpos)) / max(dot(_4049, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4109 = _3727.y;\n        float _4111;\n        if (_4109 > 0.0)\n        {\n            _4111 = _4109;\n        }\n        else\n        {\n            _4111 = 1.5 * _4070;\n        }\n        vec4 _4131 = vec4(world + (n * (_4111 * _3792)), 1.0);\n        float _4135 = dot(_4049, _4131);\n        if (_4135 < _4058.y)\n        {\n            return 1.0;\n        }\n        vec2 _4152 = vec2(dot(fa_light_texel(param_15), _4131), dot(fa_light_texel(param_16), _4131)) / vec2(_4135);\n        uv = _4152;\n        bool _4157 = _4152.x < rect.x;\n        bool _4166;\n        if (!_4157)\n        {\n            _4166 = uv.x > rect.z;\n        }\n        else\n        {\n            _4166 = _4157;\n        }\n        bool _4175;\n        if (!_4166)\n        {\n            _4175 = uv.y < rect.y;\n        }\n        else\n        {\n            _4175 = _4166;\n        }\n        bool _4184;\n        if (!_4175)\n        {\n            _4184 = uv.y > rect.w;\n        }\n        else\n        {\n            _4184 = _4175;\n        }\n        if (_4184)\n        {\n            return 1.0;\n        }\n        float _4190 = _3727.x;\n        float _4192;\n        if (_4190 > 0.0)\n        {\n            _4192 = _4190;\n        }\n        else\n        {\n            _4192 = 1.5 * _4070;\n        }\n        z = vec4(_4135 - (_4192 * (1.0 + (0.5 * _4106))), _4070, (_4070 * min(_4106, 3.0)) * 0.5, 0.0);\n        planes = _4058.yz;\n    }\n    float s = -1.0;\n    int _4232;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4264;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3756)\n        {\n            if (wide)\n            {\n                _4232 = min((own + 2), 5);\n            }\n            else\n            {\n                _4232 = own;\n            }\n            int param_20 = _4232;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4253 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4253;\n            if (_4253 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4264 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4264 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3797;\n        float param_37 = _3722.w;\n        float param_38 = _4264;\n        float _4307 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4307 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4307;\n        if (_3756)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4327;\n    if (s < 0.0)\n    {\n        _4327 = 1.0;\n    }\n    else\n    {\n        _4327 = mix(1.0, s, fade);\n    }\n    return _4327;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5225 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5231;\n    if (_5225)\n    {\n        _5231 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5231 = _5225;\n    }\n    bool _5237;\n    if (_5231)\n    {\n        _5237 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5237 = _5231;\n    }\n    if (_5237)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5249 = fa_light_texel(param);\n        float _5250 = _5249.z;\n        if (_5250 > 0.5)\n        {\n            traced = true;\n            float _5263 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5269 = ((0.00200000009499490261077880859375 * _5263) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5275 = vec4(world, 1.0);\n            float _5280 = dot(fa_mesh_fs_params[28], _5275);\n            if (_5280 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5297 = vec2(dot(fa_mesh_fs_params[26], _5275), dot(fa_mesh_fs_params[27], _5275)) / vec2(_5280);\n                float _5302 = (_5297.x * 0.5) + 0.5;\n                float _5306;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5306 = (_5297.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5306 = 0.5 - (_5297.y * 0.5);\n                }\n                bool _5322 = _5302 >= 0.0;\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5302 < 1.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                bool _5334;\n                if (_5328)\n                {\n                    _5334 = _5306 >= 0.0;\n                }\n                else\n                {\n                    _5334 = _5328;\n                }\n                bool _5340;\n                if (_5334)\n                {\n                    _5340 = _5306 < 1.0;\n                }\n                else\n                {\n                    _5340 = _5334;\n                }\n                if (_5340)\n                {\n                    ivec2 _5347 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5358 = clamp(ivec2(vec2(_5302, _5306) * fa_mesh_fs_params[24].zw), ivec2(0), _5347 - ivec2(1));\n                    float _5362;\n                    if (_5250 < 1.5)\n                    {\n                        _5362 = 1.0;\n                    }\n                    else\n                    {\n                        _5362 = (_5250 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5377 = texelFetch(fa_screen_tex_fa_shadow_smp, _5358, 0);\n                    bool _5380 = _5377.w > 0.5;\n                    bool _5390;\n                    if (_5380)\n                    {\n                        _5390 = abs(_5263 - _5377.x) <= _5269;\n                    }\n                    else\n                    {\n                        _5390 = _5380;\n                    }\n                    if (_5390)\n                    {\n                        best = mod(floor(_5377.z / _5362), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5358 + ivec2(-1);\n                        ivec2 param_2 = _5347;\n                        float param_3 = _5263;\n                        float param_4 = _5269;\n                        float param_5 = _5362;\n                        float param_6 = best;\n                        float _5415 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5415;\n                        ivec2 param_7 = _5358 + ivec2(0, -1);\n                        ivec2 param_8 = _5347;\n                        float param_9 = _5263;\n                        float param_10 = _5269;\n                        float param_11 = _5362;\n                        float param_12 = _5415;\n                        float _5430 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5430;\n                        ivec2 param_13 = _5358 + ivec2(1, -1);\n                        ivec2 param_14 = _5347;\n                        float param_15 = _5263;\n                        float param_16 = _5269;\n                        float param_17 = _5362;\n                        float param_18 = _5430;\n                        float _5445 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5445;\n                        ivec2 param_19 = _5358 + ivec2(-1, 0);\n                        ivec2 param_20 = _5347;\n                        float param_21 = _5263;\n                        float param_22 = _5269;\n                        float param_23 = _5362;\n                        float param_24 = _5445;\n                        float _5460 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5460;\n                        ivec2 param_25 = _5358 + ivec2(1, 0);\n                        ivec2 param_26 = _5347;\n                        float param_27 = _5263;\n                        float param_28 = _5269;\n                        float param_29 = _5362;\n                        float param_30 = _5460;\n                        float _5475 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5475;\n                        ivec2 param_31 = _5358 + ivec2(-1, 1);\n                        ivec2 param_32 = _5347;\n                        float param_33 = _5263;\n                        float param_34 = _5269;\n                        float param_35 = _5362;\n                        float param_36 = _5475;\n                        float _5490 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5490;\n                        ivec2 param_37 = _5358 + ivec2(0, 1);\n                        ivec2 param_38 = _5347;\n                        float param_39 = _5263;\n                        float param_40 = _5269;\n                        float param_41 = _5362;\n                        float param_42 = _5490;\n                        float _5505 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5505;\n                        ivec2 param_43 = _5358 + ivec2(1);\n                        ivec2 param_44 = _5347;\n                        float param_45 = _5263;\n                        float param_46 = _5269;\n                        float param_47 = _5362;\n                        float param_48 = _5505;\n                        float _5520 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5520;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5523 = !traced;\n    bool _5530;\n    if (!_5523)\n    {\n        _5530 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5530 = _5523;\n    }\n    if (_5530)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5543 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5543;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7675 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7682;\n    if (!_7675)\n    {\n        _7682 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7682 = _7675;\n    }\n    if (_7682)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7695 = fa_light_texel(param);\n    float _7696 = _7695.y;\n    float len = _7696;\n    if (_7696 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7706 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7714;\n    if (_7706)\n    {\n        _7714 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7714 = _7706;\n    }\n    vec4 _7715;\n    if (_7714)\n    {\n        _7715 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7715 = fa_mesh_fs_params[0];\n    }\n    float _7726 = length(world - _7715.xyz);\n    float _7735 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7726);\n    if (_7735 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7741 = len;\n    float _7744 = min(_7741, 0.89999997615814208984375 * dist);\n    len = _7744;\n    float _7749 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7726);\n    float _7754 = _7749 + (0.5 * _7744);\n    vec3 _7760 = world + (gn * _7749);\n    float _7762 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7823;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7777 = (float(k) + _7762) * 0.083333335816860198974609375;\n        vec3 _7785 = _7760 + (l * (_7777 * len));\n        vec4 _7791 = vec4(_7785, 1.0);\n        float _7796 = dot(fa_mesh_fs_params[28], _7791);\n        if (_7796 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7814 = vec2(dot(fa_mesh_fs_params[26], _7791), dot(fa_mesh_fs_params[27], _7791)) / vec2(_7796);\n        float _7818 = _7814.x * 0.5;\n        float _7819 = _7818 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7823 = (_7814.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7823 = 0.5 - (_7814.y * 0.5);\n        }\n        bool _7839 = _7819 < 0.0;\n        bool _7846;\n        if (!_7839)\n        {\n            _7846 = _7819 >= 1.0;\n        }\n        else\n        {\n            _7846 = _7839;\n        }\n        bool _7853;\n        if (!_7846)\n        {\n            _7853 = _7823 < 0.0;\n        }\n        else\n        {\n            _7853 = _7846;\n        }\n        bool _7860;\n        if (!_7853)\n        {\n            _7860 = _7823 >= 1.0;\n        }\n        else\n        {\n            _7860 = _7853;\n        }\n        if (_7860)\n        {\n            break;\n        }\n        vec4 _7884 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7819, _7823) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7884.w < 0.5)\n        {\n            continue;\n        }\n        float _7902 = (dot(fa_mesh_fs_params[29].xyz, _7785) + fa_mesh_fs_params[29].w) - _7884.x;\n        if ((_7902 > _7749) && (_7902 < _7754))\n        {\n            occ = max(occ, (1.0 - (_7777 * _7777)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7819, 0.5 - _7818), min(_7823, 1.0 - _7823))));\n        }\n    }\n    return 1.0 - (occ * _7735);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8563 = fa_baked_keep(param);\n    if (_8563 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8589 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14214 = _8589.color;\n    float _14215 = _8589.attenuation;\n    float _14216 = _8589.shadow;\n    bool _8593 = shadow_always || fa_light_is_area;\n    bool _8600;\n    if (!_8593)\n    {\n        _8600 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8600 = _8593;\n    }\n    bool _8609;\n    if (!_8600)\n    {\n        _8609 = dot(seen, _8589.direction) > 0.0;\n    }\n    else\n    {\n        _8609 = _8600;\n    }\n    bool _8618;\n    if (!_8609)\n    {\n        _8618 = dot(coat, _8589.direction) > 0.0;\n    }\n    else\n    {\n        _8618 = _8609;\n    }\n    bool _8625;\n    if (_8618)\n    {\n        _8625 = _8589.type == 0;\n    }\n    else\n    {\n        _8625 = _8618;\n    }\n    if (_8625 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8589.direction;\n        float _8636 = fa_shadow_factor(param_5, param_6);\n        _14216 = _8636;\n        _14214 *= _8636;\n    }\n    else\n    {\n        bool _8651;\n        if (_8618)\n        {\n            _8651 = _8589.type != 0;\n        }\n        else\n        {\n            _8651 = _8618;\n        }\n        bool _8657;\n        if (_8651)\n        {\n            _8657 = _14215 > 0.0;\n        }\n        else\n        {\n            _8657 = _8651;\n        }\n        if (_8657)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8589.direction;\n            float _8676 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14216 = _8676;\n            _14214 *= _8676;\n        }\n    }\n    bool _8690;\n    if (_8618)\n    {\n        _8690 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8690 = _8618;\n    }\n    bool _8696;\n    if (_8690)\n    {\n        _8696 = _14215 > 0.0;\n    }\n    else\n    {\n        _8696 = _8690;\n    }\n    if (_8696)\n    {\n        float _8703;\n        if (_8589.type == 0)\n        {\n            _8703 = 1000000000.0;\n        }\n        else\n        {\n            _8703 = _8589._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8589.direction;\n        float param_18 = _8703;\n        float _8721 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14216 *= _8721;\n        _14214 *= _8721;\n    }\n    float _8734 = _14215;\n    float _8735 = _8734 * _8563;\n    _14215 = _8735;\n    vec3 _8739 = _14214;\n    vec3 _8740 = _8739 * _8563;\n    _14214 = _8740;\n    return LightSample(_8589.direction, _8740, _8735, _14216, _8589._distance, _8589.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8811 = v - (n * dot(v, n));\n    vec3 t = _8811;\n    float _8815 = dot(_8811, _8811);\n    float l2 = _8815;\n    if (_8815 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8825;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8825 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8825 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8825;\n        l2 = dot(_8825, _8825);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9212;\n    if ((j == 0) || (j == 7))\n    {\n        _9212 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9222;\n        if ((j == 3) || (j == 4))\n        {\n            _9222 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9222 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9212 = _9222;\n    }\n    float _9243;\n    if ((j == 1) || (j == 2))\n    {\n        _9243 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9252;\n        if ((j == 5) || (j == 6))\n        {\n            _9252 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9252 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9243 = _9252;\n    }\n    return (pc + (ex * _9212)) + (ey * _9243);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8860 = dot(a, a);\n    float _8864 = dot(b, b);\n    if ((_8860 < 1.0000000195414813782625560981111e-24) || (_8864 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8878 = a * inversesqrt(_8860);\n    vec3 _8883 = b * inversesqrt(_8864);\n    float _8887 = dot(_8878, _8883);\n    float _8890 = abs(_8887);\n    float g = (((((((((((0.0416471660137176513671875 * _8890) - 0.1924748718738555908203125) * _8890) + 0.4179156124591827392578125) * _8890) - 0.616057217121124267578125) * _8890) + 0.777722418308258056640625) * _8890) - 0.999542415142059326171875) * _8890) + 1.570791721343994140625;\n    if (_8887 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8887 * _8887), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8878, _8883) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8947 = a.z > 0.0;\n    bool _8951 = b.z > 0.0;\n    if (_8947 && _8951)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8947 != _8951)\n        {\n            vec3 _8986 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8986.z = 0.0;\n            if (_8947)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8986;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8986;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8986;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8986;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9035 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9061 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9087 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9113 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9035;\n    vec3 param_1 = _9061;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9061;\n    vec3 param_7 = _9087;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9087;\n    vec3 param_13 = _9113;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9113;\n    vec3 param_19 = _9035;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9281 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9299;\n    for (int k = 0; k < (2 * _9281); k++)\n    {\n        bool _9296 = k >= _9281;\n        if (_9296)\n        {\n            _9299 = k - _9281;\n        }\n        else\n        {\n            _9299 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9281 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9345 = 2 * _9299;\n            int param_4 = _9345 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9345 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9345 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9382 = bvec4(_9296);\n        vec4 param_16 = vec4(_9382.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9382.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9382.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9382.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9393 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9296)\n        {\n            vec2 _14538 = sum;\n            _14538.y = _14538.y + _9393;\n            sum = _14538;\n        }\n        else\n        {\n            vec2 _14541 = sum;\n            _14541.x = _14541.x + _9393;\n            sum = _14541;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9417 = fa_light_base(param);\n    int param_1 = _9417;\n    int param_2 = _9417 + 1;\n    int param_3 = _9417 + 2;\n    int param_4 = _9417 + 4;\n    vec4 _9439 = fa_light_texel(param_4);\n    int param_5 = _9417 + 5;\n    vec4 _9444 = fa_light_texel(param_5);\n    int param_6 = _9417 + 6;\n    vec4 _9449 = fa_light_texel(param_6);\n    float _9450 = _9449.w;\n    vec3 _9455 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9457 = _9450 < 1.5;\n    bool _9464;\n    if (_9457)\n    {\n        _9464 = dot(normalize(fa_light_texel(param_3).xyz), _9455) >= 0.0;\n    }\n    else\n    {\n        _9464 = _9457;\n    }\n    if (_9464)\n    {\n        return vec3(0.0);\n    }\n    bool _9473 = (_9450 > 0.5) && _9457;\n    float _9477 = _9473 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9480 = _9439.xyz;\n    float _9482 = _9439.w;\n    vec3 _9488 = _9444.xyz;\n    float _9490 = _9444.w;\n    vec3 up = _9488 * (_9490 * _9477);\n    float _9496;\n    if (_9473)\n    {\n        _9496 = (3.1415927410125732421875 * _9482) * _9482;\n    }\n    else\n    {\n        _9496 = (4.0 * _9482) * _9490;\n    }\n    if (_9450 > 1.5)\n    {\n        vec3 _9522 = cross(_9480, -_9455);\n        vec3 perp = _9522;\n        float _9526 = dot(_9522, _9522);\n        vec3 _9529;\n        if (_9526 > 1.0000000133514319600180897396058e-10)\n        {\n            _9529 = perp * inversesqrt(_9526);\n        }\n        else\n        {\n            _9529 = _9488;\n        }\n        perp = _9529;\n        up = _9529 * _9490;\n    }\n    float _9550 = max(_9496, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9560 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9560;\n    vec3 param_10 = n;\n    vec3 param_11 = _9455;\n    vec3 param_12 = _9560;\n    vec3 param_13 = n;\n    vec3 param_14 = _9480 * (_9482 * _9477);\n    vec3 param_15 = _9560;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9591 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9591;\n    vec2 param_21 = _9591 + vec2(64.0, 0.0);\n    vec4 _9601 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9450;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9613 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9613.x) + (((f0 * _9601.x) + ((vec3(f90) - f0) * _9601.y)) * _9613.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9455, _9455)) + _9550) / _9550) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7286 = 1.0 / alpha;\n    return ((2.0 + _7286) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7286)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7321 = max(dot(L.nc, l), 0.0);\n    float _7327 = max(dot(L.nc, h), 0.0);\n    float _7336 = ((_7327 * _7327) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7336) * _7336)) * (0.5 / max(mix((2.0 * _7321) * L.coat_ndv, _7321 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7321)) * _7321;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9650;\n    if (L.sheen_on)\n    {\n        _9650 = L.sheen_scale;\n    }\n    else\n    {\n        _9650 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9650);\n    vec3 _9663 = normalize(l + v);\n    int param = li;\n    vec3 _9674 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9683 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9663), 0.0);\n        float param_3 = _9683;\n        float param_4 = ndv;\n        result += ((L.sheen * _9674) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9683)) * _9683) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9663;\n        float param_8 = max(dot(v, _9663), 0.0);\n        result += (_9674 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7189 = tdh / at;\n    float _7193 = bdh / ab;\n    float _7205 = ((_7189 * _7189) + (_7193 * _7193)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7205) * _7205);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7389 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7393 = max(_7389 * 0.25, 1.0);\n    float _7415 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7419 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7415) * pow(sqrt(max(1.0 - (_7415 * _7415), 0.0)), _7389)) * (_7389 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7419) * pow(sqrt(max(1.0 - (_7419 * _7419), 0.0)), _7393)) * (_7393 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7466 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7479 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7545 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7545) * _7545);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7479 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7466);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7479;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7479 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7466, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7466));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6453 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6456 = _6453.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6456 * _6456, exp2((-9.27999973297119140625) * ndv)) * _6456) + _6453.y)) + _6453.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5888 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5895 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5902 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5908 = dot(bx.xyz, d);\n    float _5912 = dot(by.xyz, d);\n    float _5916 = dot(bz.xyz, d);\n    float _5922;\n    if (_5908 > 9.9999999747524270787835121154785e-07)\n    {\n        _5922 = (1.0 - _5888) / _5908;\n    }\n    else\n    {\n        float _5936;\n        if (_5908 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5936 = ((-1.0) - _5888) / _5908;\n        }\n        else\n        {\n            _5936 = 1000000015047466219876688855040.0;\n        }\n        _5922 = _5936;\n    }\n    float tx = _5922;\n    float _5953;\n    if (_5912 > 9.9999999747524270787835121154785e-07)\n    {\n        _5953 = (1.0 - _5895) / _5912;\n    }\n    else\n    {\n        float _5966;\n        if (_5912 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5966 = ((-1.0) - _5895) / _5912;\n        }\n        else\n        {\n            _5966 = 1000000015047466219876688855040.0;\n        }\n        _5953 = _5966;\n    }\n    float ty = _5953;\n    float _5982;\n    if (_5916 > 9.9999999747524270787835121154785e-07)\n    {\n        _5982 = (1.0 - _5902) / _5916;\n    }\n    else\n    {\n        float _5995;\n        if (_5916 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5995 = ((-1.0) - _5902) / _5916;\n        }\n        else\n        {\n            _5995 = 1000000015047466219876688855040.0;\n        }\n        _5982 = _5995;\n    }\n    float _6007 = tx;\n    float _6010 = (_6007 > 0.0) ? _6007 : 1000000015047466219876688855040.0;\n    tx = _6010;\n    float _6011 = ty;\n    float _6014 = (_6011 > 0.0) ? _6011 : 1000000015047466219876688855040.0;\n    ty = _6014;\n    float _6024 = min(_6010, min(_6014, (_5982 > 0.0) ? _5982 : 1000000015047466219876688855040.0));\n    if (_6024 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6040 = (fa_world_pos + (d * _6024)) - posw.xyz;\n    vec3 _6045;\n    if (dot(_6040, _6040) > 1.0000000133514319600180897396058e-10)\n    {\n        _6045 = normalize(_6040);\n    }\n    else\n    {\n        _6045 = d;\n    }\n    return _6045;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5721;\n    if (lv == 0)\n    {\n        _5721 = 0.0;\n    }\n    else\n    {\n        _5721 = res + 2.0;\n    }\n    float _5731;\n    if (lv == 0)\n    {\n        _5731 = 0.0;\n    }\n    else\n    {\n        _5731 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5721, _5731)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5777;\n    if (res > 64.5)\n    {\n        _5777 = 5.0;\n    }\n    else\n    {\n        _5777 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5792 = clamp(rough, 0.0, 1.0) * (_5777 - 1.0);\n    int _5799 = int(min(floor(_5792), _5777 - 2.0));\n    float _5804 = _5792 - float(_5799);\n    vec3 param = d;\n    vec2 _5808 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5799;\n    vec2 param_4 = _5808;\n    vec3 _5818 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5804 < 0.00200000009499490261077880859375)\n    {\n        return _5818;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5799 + 1;\n    vec2 param_8 = _5808;\n    return mix(_5818, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5804));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6071 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6075 = _6071 > 0.0005000000237487256526947021484375;\n    bool _6081;\n    if (_6075)\n    {\n        _6081 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6081 = _6075;\n    }\n    if (_6081)\n    {\n        float _6087 = rough * rough;\n        float _6116 = 0.60000002384185791015625 * _6087;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6087)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6116, 0.0500000007450580596923828125 + _6116, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6087 * 0.60000002384185791015625)) * _6071;\n    }\n    vec4 _6180;\n    vec4 _6201;\n    vec4 _6215;\n    vec4 _6229;\n    vec4 _6243;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6071;\n        bool _6170;\n        if (_6075)\n        {\n            _6170 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6170 = _6075;\n        }\n        bool run = _6170;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6180 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6180 = fa_mesh_fs_params[47];\n            }\n            origin = _6180.xy;\n            res = _6180.z;\n            wgt = _6180.w;\n            run = _6180.w > 0.0;\n            if (t == 1)\n            {\n                _6201 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6201 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6215 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6215 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6229 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6229 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6243 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6243 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6201;\n                vec4 param_2 = _6215;\n                vec4 param_3 = _6229;\n                vec4 param_4 = _6243;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7009 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7009, _7009) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7009), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7037;\n            if (L.aniso >= 0.0)\n            {\n                _7037 = L.b;\n            }\n            else\n            {\n                _7037 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7037, v), _7037), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7068 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7068.x) + (vec3(L.f90) * _7068.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7138 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7138.x) + _7138.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _12511 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12511 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12511);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8005 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8009 = fa_xm_origin(param_1);\n    vec2 _8015 = (uv * _8005) - vec2(0.5);\n    vec2 _8018 = fract(_8015);\n    vec2 _8021 = floor(_8015);\n    vec2 param_2 = _8005;\n    vec2 param_3 = _8009;\n    vec2 param_4 = _8021;\n    vec2 param_5 = _8005;\n    vec2 param_6 = _8009;\n    vec2 param_7 = _8021 + vec2(1.0, 0.0);\n    vec2 param_8 = _8005;\n    vec2 param_9 = _8009;\n    vec2 param_10 = _8021 + vec2(0.0, 1.0);\n    vec2 param_11 = _8005;\n    vec2 param_12 = _8009;\n    vec2 param_13 = _8021 + vec2(1.0);\n    vec3 _8063 = vec3(_8018.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8063), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8063), vec3(_8018.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8082 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8086 = clamp(lod, 0.0, _8082);\n    int _8090 = int(floor(_8086));\n    int param = _8090;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8100 = float(_8090);\n    float _8101 = _8086 - _8100;\n    bool _8103 = _8101 > 0.001000000047497451305389404296875;\n    bool _8110;\n    if (_8103)\n    {\n        _8110 = _8100 < _8082;\n    }\n    else\n    {\n        _8110 = _8103;\n    }\n    if (_8110)\n    {\n        int param_2 = _8090 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8101));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8136 = fa_env_brdf(param, param_1);\n    vec3 _8160 = ((vec3(1.0) - clamp((f0 * _8136.x) + (vec3(f90) * _8136.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8160;\n    float _8166 = max(s.thickness, 0.0);\n    bool _8171 = _8166 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8171)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8166);\n    }\n    bool _8196 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8202;\n    if (_8196)\n    {\n        _8202 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8202 = _8196;\n    }\n    bool _8209;\n    if (!_8202)\n    {\n        _8209 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8209 = _8202;\n    }\n    if (_8209)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8224 = vec4(fa_world_pos, 1.0);\n    float _8229 = dot(fa_mesh_fs_params[28], _8224);\n    vec2 uv0 = vec2(0.5);\n    if (_8229 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8247 = vec2(dot(fa_mesh_fs_params[26], _8224), dot(fa_mesh_fs_params[27], _8224)) / vec2(_8229);\n        float _8255;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8255 = (_8247.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8255 = 0.5 - (_8247.y * 0.5);\n        }\n        uv0 = vec2((_8247.x * 0.5) + 0.5, _8255);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8276 = fa_xm_size(param_2);\n        vec2 _8284 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8276);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8284), 0).w > 0.5)\n        {\n            int _8304 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8327 = abs(dx) > _8304;\n                    bool _8335;\n                    if (!_8327)\n                    {\n                        _8335 = abs(dy) > _8304;\n                    }\n                    else\n                    {\n                        _8335 = _8327;\n                    }\n                    if (_8335)\n                    {\n                        continue;\n                    }\n                    vec4 _8356 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8284 + vec2(float(dx), float(dy)), vec2(0.0), _8276 - vec2(1.0))), 0);\n                    if (_8356.w > 0.5)\n                    {\n                        acc += _8356.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8160 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8171)\n    {\n        vec4 _8404 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8166), 1.0);\n        float _8409 = dot(fa_mesh_fs_params[28], _8404);\n        uv = vec2(0.5);\n        if (_8409 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8426 = vec2(dot(fa_mesh_fs_params[26], _8404), dot(fa_mesh_fs_params[27], _8404)) / vec2(_8409);\n            float _8434;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8434 = (_8426.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8434 = 0.5 - (_8426.y * 0.5);\n            }\n            uv = vec2((_8426.x * 0.5) + 0.5, _8434);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4871 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4874;\n            if (_4871 == 0)\n            {\n                _4874 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4882;\n                if (_4871 == 1)\n                {\n                    _4882 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4890;\n                    if (_4871 == 2)\n                    {\n                        _4890 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4898;\n                        if (_4871 == 3)\n                        {\n                            _4898 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4908 = bvec3(_4871 == 4);\n                            _4898 = vec3(_4908.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4908.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4908.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4890 = _4898;\n                    }\n                    _4882 = _4890;\n                }\n                _4874 = _4882;\n            }\n            paint = mix(_4874, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4930 = int(fa_shadows[25].x + 0.5);\n    float _4940 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4943 = _4930 > 0;\n    bool _4952;\n    if (_4943)\n    {\n        int param = _4930 - 1;\n        _4952 = _4940 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4952 = _4943;\n    }\n    if (_4952)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4956 = _4930 > 1;\n        bool _4963;\n        if (_4956)\n        {\n            _4963 = _4940 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4963 = _4956;\n        }\n        if (_4963)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4967 = _4930 > 2;\n        bool _4974;\n        if (_4967)\n        {\n            _4974 = _4940 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4974 = _4967;\n        }\n        if (_4974)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4978 = _4930 > 3;\n        bool _4985;\n        if (_4978)\n        {\n            _4985 = _4940 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4985 = _4978;\n        }\n        if (_4985)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12563 = int(fa_pv_info.x + 0.5);\n    vec3 _12567;\n    if (_12563 == 0)\n    {\n        _12567 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _12574;\n        if (_12563 == 1)\n        {\n            _12574 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _12584 = bvec3(_12563 == 2);\n            _12574 = vec3(_12584.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _12584.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _12584.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _12567 = _12574;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12567 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9835 = ivec2(frag) & ivec2(3);\n    int _9838 = _9835.x;\n    int _9841 = _9835.y;\n    int _9842 = _9841 & 1;\n    int _9855 = _9841 >> 1;\n    return (float((4 * ((2 * ((_9838 & 1) ^ _9842)) + _9842)) + ((2 * ((_9838 >> 1) ^ _9855)) + _9855)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9878 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9878)\n    {\n        vec3 param = c;\n        vec3 _9883 = fa_linear_to_srgb(param);\n        c = _9883;\n    }\n    float _9888 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9893;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9903;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9903 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9903 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9903, 0.0);\n        _9893 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9893 = 0.5;\n    }\n    c = floor((c * _9888) + vec3(_9893)) / vec3(_9888);\n    if (_9878)\n    {\n        vec3 param_2 = c;\n        vec3 _9933 = fa_srgb_to_linear(param_2);\n        c = _9933;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13735 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13735 = -_13735;\n    }\n    vec2 param = fa_uv;\n    vec2 _12816 = fa_retro_uv(param);\n    bool _12823 = fa_mesh_fs_params[65].x > 0.0;\n    bool _12831;\n    if (_12823)\n    {\n        _12831 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _12831 = _12823;\n    }\n    vec4 _12832;\n    if (_12831)\n    {\n        _12832 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _12832 = fa_mesh_fs_params[0];\n    }\n    vec3 _12844 = normalize(_12832.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13735, fa_world_tangent, _12816, fa_vertex_color, _12844, gl_FrontFacing);\n    Surface _12852 = fa_standard_surface(param_2);\n    vec3 _13766 = _12852.albedo;\n    float _13767 = _12852.alpha;\n    vec3 _13768 = _12852.normal;\n    float _13769 = _12852.metallic;\n    float _13770 = _12852.roughness;\n    float _13771 = _12852.occlusion;\n    vec3 _13772 = _12852.emission;\n    float _13773 = _12852.clearcoat;\n    float _13774 = _12852.clearcoat_roughness;\n    vec3 _13775 = _12852.sheen_color;\n    float _13776 = _12852.sheen_roughness;\n    float _13777 = _12852.anisotropy;\n    float _13778 = _12852.anisotropy_rotation;\n    float _13779 = _12852.specular;\n    float _13780 = _12852.ior;\n    vec3 _13781 = _12852.specular_color;\n    float _13782 = _12852.transmission;\n    float _13783 = _12852.thickness;\n    vec3 _13784 = _12852.attenuation_color;\n    float _13785 = _12852.attenuation_distance;\n    float _13786 = _12852.hair;\n    float _13787 = _12852.hair_shift;\n    float _13788 = _12852.hair_secondary_shift;\n    vec3 _13789 = _12852.hair_secondary_color;\n    float _13790 = _12852.hair_wrap;\n    vec2 _13791 = _12852.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13735, fa_world_tangent, _12816, fa_vertex_color, _12844, gl_FrontFacing);\n    Surface param_4 = _12852;\n    surface(param_3, param_4);\n    _13766 = param_4.albedo;\n    _13767 = param_4.alpha;\n    _13768 = param_4.normal;\n    _13769 = param_4.metallic;\n    _13770 = param_4.roughness;\n    _13771 = param_4.occlusion;\n    _13772 = param_4.emission;\n    _13773 = param_4.clearcoat;\n    _13774 = param_4.clearcoat_roughness;\n    _13775 = param_4.sheen_color;\n    _13776 = param_4.sheen_roughness;\n    _13777 = param_4.anisotropy;\n    _13778 = param_4.anisotropy_rotation;\n    _13779 = param_4.specular;\n    _13780 = param_4.ior;\n    _13781 = param_4.specular_color;\n    _13782 = param_4.transmission;\n    _13783 = param_4.thickness;\n    _13784 = param_4.attenuation_color;\n    _13785 = param_4.attenuation_distance;\n    _13786 = param_4.hair;\n    _13787 = param_4.hair_shift;\n    _13788 = param_4.hair_secondary_shift;\n    _13789 = param_4.hair_secondary_color;\n    _13790 = param_4.hair_wrap;\n    _13791 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13735;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _13766 = param_7;\n    _13768 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791);\n        vec3 param_10 = _13735;\n        fa_apply_weather(param_9, param_10);\n        _13766 = param_9.albedo;\n        _13767 = param_9.alpha;\n        _13768 = param_9.normal;\n        _13769 = param_9.metallic;\n        _13770 = param_9.roughness;\n        _13771 = param_9.occlusion;\n        _13772 = param_9.emission;\n        _13773 = param_9.clearcoat;\n        _13774 = param_9.clearcoat_roughness;\n        _13775 = param_9.sheen_color;\n        _13776 = param_9.sheen_roughness;\n        _13777 = param_9.anisotropy;\n        _13778 = param_9.anisotropy_rotation;\n        _13779 = param_9.specular;\n        _13780 = param_9.ior;\n        _13781 = param_9.specular_color;\n        _13782 = param_9.transmission;\n        _13783 = param_9.thickness;\n        _13784 = param_9.attenuation_color;\n        _13785 = param_9.attenuation_distance;\n        _13786 = param_9.hair;\n        _13787 = param_9.hair_shift;\n        _13788 = param_9.hair_secondary_shift;\n        _13789 = param_9.hair_secondary_color;\n        _13790 = param_9.hair_wrap;\n        _13791 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _13766;\n    }\n    else\n    {\n        vec3 _12904 = normalize(_13768);\n        bool _12910 = fa_mesh_fs_params[53].z > 0.5;\n        bool _12916;\n        if (_12910)\n        {\n            _12916 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _12916 = _12910;\n        }\n        if (_12916)\n        {\n            vec3 param_11 = _12904;\n            vec3 param_12 = _12844;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _12927 = clamp(_13769, 0.0, 1.0);\n        float _12931 = clamp(_13770, 0.0500000007450580596923828125, 1.0);\n        float _12935 = _12931 * _12931;\n        float _12939 = _12935 * _12935;\n        float _12944 = max(dot(_12904, _12844), 9.9999997473787516355514526367188e-05);\n        float _12950 = 1.0 - _12927;\n        float _12951 = clamp(_13782, 0.0, 1.0) * _12950;\n        vec3 _12960 = (_13766 * _12950) * (1.0 - _12951);\n        vec3 _12967 = mix(vec3(0.039999999105930328369140625), _13766, vec3(_12927));\n        vec3 f0 = _12967;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _13735, fa_world_tangent, _12816, fa_vertex_color, _12844, gl_FrontFacing);\n        Surface param_14 = Surface(_13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791);\n        vec3 param_15 = _12904;\n        vec3 param_16 = _12844;\n        float param_17 = _12927;\n        float param_18 = _12931;\n        vec3 param_19 = _12967;\n        FaLayers _12983 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _12904;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _12960) * _13771;\n        if (_12983.on)\n        {\n            lit *= _12983.base_scale;\n        }\n        int _13005 = fa_cl_ndir + fa_cl_local;\n        vec3 _13058;\n        float _13129;\n        for (int ln = 0; ln < _13005; ln++)\n        {\n            int param_21 = ln;\n            int _13018 = fa_cl_light(param_21);\n            int param_22 = _13018;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13735;\n            bool _13031 = fa_mesh_fs_params[58].x > 0.0;\n            bool _13038;\n            if (_13031)\n            {\n                int param_23 = _13018;\n                _13038 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _13038 = _13031;\n            }\n            if (_13038)\n            {\n                int param_24 = _13018;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _13735;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13057;\n            if (_12983.on)\n            {\n                _13057 = _12983.coat > 0.0;\n            }\n            else\n            {\n                _13057 = _12983.on;\n            }\n            if (_13057)\n            {\n                _13058 = _12983.nc;\n            }\n            else\n            {\n                _13058 = _12904;\n            }\n            bool _13078;\n            if (!_13031)\n            {\n                _13078 = _12983.on && _12983.hair_on;\n            }\n            else\n            {\n                _13078 = _13031;\n            }\n            int param_27 = _13018;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            vec3 param_30 = _12904;\n            vec3 param_31 = _13058;\n            bool param_32 = _13078;\n            LightSample _13093 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13100 = dot(_12904, _13093.direction);\n            float _13101 = max(_13100, 0.0);\n            float _13107 = _13093.attenuation * _13093.shadow;\n            vec3 _13112 = normalize(_13093.direction + _12844);\n            float _13117 = max(dot(_12904, _13112), 0.0);\n            float _13122 = max(dot(_12844, _13112), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_12983.on)\n                {\n                    _13129 = _12983.f90;\n                }\n                else\n                {\n                    _13129 = 1.0;\n                }\n                int param_33 = _13018;\n                vec3 param_34 = fa_world_pos;\n                vec3 param_35 = _12904;\n                vec3 param_36 = _12844;\n                vec3 param_37 = _12960;\n                vec3 param_38 = f0;\n                float param_39 = _13129;\n                float param_40 = _12931;\n                float param_41 = _12944;\n                float param_42 = _13107;\n                vec3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_12983.on)\n                {\n                    FaLayers param_43 = _12983;\n                    vec3 param_44 = area;\n                    int param_45 = _13018;\n                    vec3 param_46 = _12904;\n                    vec3 param_47 = _12844;\n                    vec3 param_48 = _13093.direction;\n                    float param_49 = _12944;\n                    float param_50 = _13107;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_12983.on)\n                {\n                    FaLayers param_51 = _12983;\n                    vec3 param_52 = _12960;\n                    vec3 param_53 = f0;\n                    vec3 param_54 = _12904;\n                    vec3 param_55 = _12844;\n                    vec3 param_56 = _13093.direction;\n                    vec3 param_57 = _13112;\n                    float param_58 = _13101;\n                    float param_59 = _12944;\n                    float param_60 = _13117;\n                    float param_61 = _13122;\n                    float param_62 = _12935;\n                    float param_63 = _12939;\n                    int param_64 = _13018;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13107));\n                }\n                else\n                {\n                    float _13231 = ((_13117 * _13117) * (_12939 - 1.0)) + 1.0;\n                    int param_65 = _13018;\n                    lit += (((_12960 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13122, 5.0))) * (((_12939 / ((3.1415927410125732421875 * _13231) * _13231)) * (0.5 / max(mix((2.0 * _13101) * _12944, _13101 + _12944, _12935), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13101))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13101 * _13107));\n                }\n            }\n            if (_13031 && (!fa_light_is_area))\n            {\n                float _13299 = clamp(-_13100, 0.0, 1.0);\n                if (_13299 > 0.0)\n                {\n                    int param_66 = _13018;\n                    lit += (((_12960 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13107 * _13299) * pow(clamp(dot(_12844, -_13093.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_67 = _12983;\n        vec3 param_68 = _12904;\n        vec3 param_69 = _12844;\n        vec3 param_70 = f0;\n        float param_71 = _12931;\n        float param_72 = _13771;\n        vec3 param_73 = _12904;\n        float param_74 = _12931;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_12951 > 0.0)\n        {\n            float _13366;\n            if (_12983.on)\n            {\n                _13366 = _12983.f90;\n            }\n            else\n            {\n                _13366 = 1.0;\n            }\n            float _13374;\n            if (_12983.on)\n            {\n                _13374 = _12983.base_scale;\n            }\n            else\n            {\n                _13374 = 1.0;\n            }\n            Surface param_75 = Surface(_13766, _13767, _13768, _13769, _13770, _13771, _13772, _13773, _13774, _13775, _13776, _13777, _13778, _13779, _13780, _13781, _13782, _13783, _13784, _13785, _13786, _13787, _13788, _13789, _13790, _13791);\n            vec3 param_76 = _12904;\n            vec3 param_77 = _12844;\n            float param_78 = _12931;\n            vec3 param_79 = f0;\n            float param_80 = _13366;\n            float param_81 = _13374;\n            float param_82 = _12951;\n            float param_83 = fa_tr_blend;\n            vec3 _13398 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13398;\n        }\n        result = lit;\n    }\n    vec3 _13405 = result;\n    vec3 _13406 = _13405 + _13772;\n    result = _13406;\n    vec3 param_84 = _13406;\n    vec3 param_85 = fa_world_pos;\n    vec3 _13412 = fa_shadow_debug(param_84, param_85);\n    result = _13412;\n    vec3 param_86 = _13412;\n    result = fa_pv_debug(param_86);\n    bool _13418 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13425;\n    if (!_13418)\n    {\n        _13425 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13425 = _13418;\n    }\n    if (_13425)\n    {\n        bool _13441;\n        if (_12823)\n        {\n            _13441 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _13441 = _12823;\n        }\n        vec4 _13442;\n        if (_13441)\n        {\n            _13442 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _13442 = fa_mesh_fs_params[0];\n        }\n        vec3 _13452 = fa_world_pos - _13442.xyz;\n        float _13458 = dot(_13452, fa_mesh_fs_params[9].xyz);\n        bool _13462 = fa_mesh_fs_params[9].w > 0.5;\n        float _13463;\n        if (_13462)\n        {\n            _13463 = _13458;\n        }\n        else\n        {\n            _13463 = length(_13452);\n        }\n        float _13475 = _13463 - fa_mesh_fs_params[8].x;\n        if (_13475 > 0.0)\n        {\n            float _13484 = fa_mesh_fs_params[7].w * _13475;\n            float tau = _13484 * _13484;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13500;\n                if (_13462)\n                {\n                    _13500 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13458);\n                }\n                else\n                {\n                    bool _13520;\n                    if (_12823)\n                    {\n                        _13520 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _13520 = _12823;\n                    }\n                    vec4 _13521;\n                    if (_13520)\n                    {\n                        _13521 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _13521 = fa_mesh_fs_params[0];\n                    }\n                    _13500 = _13521.y;\n                }\n                float _13540 = mix(_13500, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13463, 0.0, 1.0));\n                float _13544 = fa_world_pos.y - _13540;\n                float _13549 = _13540 - fa_mesh_fs_params[8].z;\n                float _13554 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13557 = _13549 <= 0.0;\n                bool _13558 = !_13557;\n                bool _13564;\n                if (_13558)\n                {\n                    _13564 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13564 = _13557;\n                }\n                float _13565;\n                if (_13564)\n                {\n                    _13565 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13565 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13549, 80.0));\n                }\n                bool _13592;\n                if (_13558)\n                {\n                    _13592 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13592 = _13557;\n                }\n                float _13593;\n                if (_13592)\n                {\n                    _13593 = fa_mesh_fs_params[8].y * _13549;\n                }\n                else\n                {\n                    _13593 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13549, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13618 = _13554 <= 0.0;\n                bool _13625;\n                if (!_13618)\n                {\n                    _13625 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13625 = _13618;\n                }\n                float _13626;\n                if (_13625)\n                {\n                    _13626 = fa_mesh_fs_params[8].y * _13554;\n                }\n                else\n                {\n                    _13626 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13554, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13653;\n                if (abs(_13544) < 0.001000000047497451305389404296875)\n                {\n                    _13653 = _13565;\n                }\n                else\n                {\n                    _13653 = (_13626 - _13593) / _13544;\n                }\n                tau += (_13475 * max(_13653, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13463 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13706 = 1.0 - fa_tr_blend;\n        result /= vec3(_13706);\n        _13767 *= _13706;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_87 = result;\n        vec3 _13723 = fa_retro_depth(param_87);\n        result = _13723;\n    }\n    fa_frag_color = vec4(result, _13767);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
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
            "inst_name": "_2587",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_9751",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _180 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_180 >> 16) & 255), float((_180 >> 8) & 255), float(_180 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _360 = int(fa_skin[0].y);\n    return (_360 == (-2)) ? fa_anim_header : _360;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _370 = fa_morph_header();\n    if (_370 < 0)\n    {\n        return;\n    }\n    int param = _370;\n    vec4 _379 = fa_pal_texel(param);\n    int _385 = min(int(_379.x), 64);\n    int _389 = int(_379.y);\n    int _394 = max(int(_379.z), 1);\n    int _398 = int(_379.w);\n    int _401 = _398 & 1;\n    int _402 = 1 + _401;\n    int _406 = _402 + ((_398 >> 1) & 1);\n    if (gl_VertexID >= _389)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _446;\n    for (int i = 0; i < _385; i++)\n    {\n        int param_1 = (_370 + 1) + (i >> 1);\n        vec4 _441 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _446 = _441.xy;\n        }\n        else\n        {\n            _446 = _441.zw;\n        }\n        int _464 = ((int(_446.x) * _389) + gl_VertexID) * _406;\n        int param_2 = _464;\n        int param_3 = _394;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _446.y);\n        if (shading)\n        {\n            if (_401 != 0)\n            {\n                int param_4 = _464 + 1;\n                int param_5 = _394;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _446.y);\n            }\n            if ((_398 & 2) != 0)\n            {\n                int param_6 = _464 + _402;\n                int param_7 = _394;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _446.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _523 = tangent;\n    vec3 _525 = _523.xyz + dt;\n    tangent.x = _525.x;\n    tangent.y = _525.y;\n    tangent.z = _525.z;\n    bool _539;\n    if (shading)\n    {\n        _539 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _539 = shading;\n    }\n    if (_539)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_398 & 2) != 0)\n        {\n            vec4 _555 = tangent;\n            vec4 _557 = tangent;\n            vec4 _562 = tangent;\n            vec3 _564 = _562.xyz * inversesqrt(max(dot(_555.xyz, _557.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _564.x;\n            tangent.y = _564.y;\n            tangent.z = _564.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _241 = cross(model[1].xyz, model[2].xyz);\n    float _245 = (dot(model[0].xyz, _241) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_241 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _245, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _245), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _108 = fa_mesh_vs_params[11].x > 0.0;\n    bool _115;\n    if (_108)\n    {\n        _115 = p.w > 0.0;\n    }\n    else\n    {\n        _115 = _108;\n    }\n    if (_115)\n    {\n        vec2 _129 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _130 = p;\n        float _133 = p.w;\n        float _144 = p.w;\n        vec2 _145 = (floor(((_130.xy / vec2(_133)) * _129) + vec2(0.5)) / _129) * _144;\n        p.x = _145.x;\n        p.y = _145.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _157;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _157 = uv * p.w;\n    }\n    else\n    {\n        _157 = uv;\n    }\n    return _157;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _596 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _772 = _596.uv;\n    VertexData param_6 = _596;\n    vertex(param_6);\n    _772 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _627 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _627;\n    vec4 param_7 = _627;\n    vec4 _630 = fa_retro_snap(param_7);\n    clip = _630;\n    vec2 param_8 = _772;\n    vec4 param_9 = _630;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_357",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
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
            "inst_name": "_2587",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_9751",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _334 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _334) & 65535u);\n    return float((weights[i >> 1] >> _334) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _381 = int(fa_skin[1].x);\n    if (_381 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _398 = uintBitsToFloat(weights[i]);\n            int _411 = base + ((int(joints[i]) + ((_398 < 0.0) ? 256 : 0)) * 3);\n            float _414 = abs(_398);\n            int param = _411;\n            r0 += (fa_pal_texel(param) * _414);\n            int param_1 = _411 + 1;\n            r1 += (fa_pal_texel(param_1) * _414);\n            int param_2 = _411 + 2;\n            r2 += (fa_pal_texel(param_2) * _414);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _381)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _465 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_465 == 0.0)\n            {\n                break;\n            }\n            int _476 = base + (param_6 * 3);\n            total += _465;\n            int param_7 = _476;\n            r0 += (fa_pal_texel(param_7) * _465);\n            int param_8 = _476 + 1;\n            r1 += (fa_pal_texel(param_8) * _465);\n            int param_9 = _476 + 2;\n            r2 += (fa_pal_texel(param_9) * _465);\n        }\n        if ((_381 < 8) && (total > 0.0))\n        {\n            vec4 _514 = vec4(total);\n            r0 /= _514;\n            r1 /= _514;\n            r2 /= _514;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _230 = cross(model[1].xyz, model[2].xyz);\n    float _234 = (dot(model[0].xyz, _230) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_230 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _234, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _234), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _588 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _758 = _588.uv;\n    VertexData param_6 = _588;\n    vertex(param_6);\n    _758 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _619 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _619;\n    vec4 param_7 = _619;\n    vec4 _622 = fa_retro_snap(param_7);\n    clip = _622;\n    vec2 param_8 = _758;\n    vec4 param_9 = _622;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _716 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _716;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_90",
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
            "inst_name": "_368",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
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
            "inst_name": "_2587",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_9751",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _619 = int(fa_skin[0].y);\n    return (_619 == (-2)) ? fa_anim_header : _619;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _629 = fa_morph_header();\n    if (_629 < 0)\n    {\n        return;\n    }\n    int param = _629;\n    vec4 _638 = fa_pal_texel(param);\n    int _644 = min(int(_638.x), 64);\n    int _648 = int(_638.y);\n    int _653 = max(int(_638.z), 1);\n    int _657 = int(_638.w);\n    int _660 = _657 & 1;\n    int _661 = 1 + _660;\n    int _665 = _661 + ((_657 >> 1) & 1);\n    if (gl_VertexID >= _648)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _705;\n    for (int i = 0; i < _644; i++)\n    {\n        int param_1 = (_629 + 1) + (i >> 1);\n        vec4 _700 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _705 = _700.xy;\n        }\n        else\n        {\n            _705 = _700.zw;\n        }\n        int _723 = ((int(_705.x) * _648) + gl_VertexID) * _665;\n        int param_2 = _723;\n        int param_3 = _653;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _705.y);\n        if (shading)\n        {\n            if (_660 != 0)\n            {\n                int param_4 = _723 + 1;\n                int param_5 = _653;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _705.y);\n            }\n            if ((_657 & 2) != 0)\n            {\n                int param_6 = _723 + _661;\n                int param_7 = _653;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _705.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _782 = tangent;\n    vec3 _784 = _782.xyz + dt;\n    tangent.x = _784.x;\n    tangent.y = _784.y;\n    tangent.z = _784.z;\n    bool _798;\n    if (shading)\n    {\n        _798 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _798 = shading;\n    }\n    if (_798)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_657 & 2) != 0)\n        {\n            vec4 _814 = tangent;\n            vec4 _816 = tangent;\n            vec4 _821 = tangent;\n            vec3 _823 = _821.xyz * inversesqrt(max(dot(_814.xyz, _816.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _823.x;\n            tangent.y = _823.y;\n            tangent.z = _823.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _360 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _360) & 65535u);\n    return float((weights[i >> 1] >> _360) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _407 = int(fa_skin[1].x);\n    if (_407 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _424 = uintBitsToFloat(weights[i]);\n            int _437 = base + ((int(joints[i]) + ((_424 < 0.0) ? 256 : 0)) * 3);\n            float _440 = abs(_424);\n            int param = _437;\n            r0 += (fa_pal_texel(param) * _440);\n            int param_1 = _437 + 1;\n            r1 += (fa_pal_texel(param_1) * _440);\n            int param_2 = _437 + 2;\n            r2 += (fa_pal_texel(param_2) * _440);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _407)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _491 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_491 == 0.0)\n            {\n                break;\n            }\n            int _502 = base + (param_6 * 3);\n            total += _491;\n            int param_7 = _502;\n            r0 += (fa_pal_texel(param_7) * _491);\n            int param_8 = _502 + 1;\n            r1 += (fa_pal_texel(param_8) * _491);\n            int param_9 = _502 + 2;\n            r2 += (fa_pal_texel(param_9) * _491);\n        }\n        if ((_407 < 8) && (total > 0.0))\n        {\n            vec4 _540 = vec4(total);\n            r0 /= _540;\n            r1 /= _540;\n            r2 /= _540;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _256 = cross(model[1].xyz, model[2].xyz);\n    float _260 = (dot(model[0].xyz, _256) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_256 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _260, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _260), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _855 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1040 = _855.uv;\n    VertexData param_6 = _855;\n    vertex(param_6);\n    _1040 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _886 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _886;\n    vec4 param_7 = _886;\n    vec4 _889 = fa_retro_snap(param_7);\n    clip = _889;\n    vec2 param_8 = _1040;\n    vec4 param_9 = _889;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1003 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1003;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_394",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_890",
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
            "inst_name": "_2587",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 47,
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
            "inst_name": "_9751",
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
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _654 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _654 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _417 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 clip = _417;\n    vec4 param_7 = _417;\n    vec4 _423 = fa_retro_snap(param_7);\n    clip = _423;\n    vec2 param_8 = _654;\n    vec4 param_9 = _423;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _247;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _247 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _247 = uv;\n    }\n    return _247;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _225 = fa_linear_to_srgb(param);\n        c = _225;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _234 = fa_srgb_to_linear(param_1);\n            c = _234;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _79;\n    if (i.front_facing)\n    {\n        _79 = i.world_normal;\n    }\n    else\n    {\n        _79 = -i.world_normal;\n    }\n    vec3 _103 = normalize(i.world_tangent.xyz - (_79 * dot(_79, i.world_tangent.xyz)));\n    vec3 _131 = normalize(((_103 * m.x) + ((cross(_79, _103) * i.world_tangent.w) * m.y)) + (_79 * m.z));\n    vec3 _134;\n    if (i.front_facing)\n    {\n        _134 = _131;\n    }\n    else\n    {\n        _134 = -_131;\n    }\n    return _134;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _299 = fa_tex_fix(param_2, param_3);\n    vec4 _1010 = base_t;\n    _1010.x = _299.x;\n    _1010.y = _299.y;\n    _1010.z = _299.z;\n    base_t = _1010;\n    vec4 _315 = (_1010 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _953 = i.world_normal;\n    vec2 _976 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _353 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_353 * 2.0) - vec3(1.0);\n        bool _361 = fa_mesh_fs_params[57].w > 0.5;\n        bool _368;\n        if (_361)\n        {\n            _368 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _368 = _361;\n        }\n        if (_368)\n        {\n            _976 = m.xy;\n        }\n        else\n        {\n            vec3 _377 = m;\n            vec2 _379 = _377.xy * fa_mesh_fs_params[6].x;\n            vec3 _1018 = _377;\n            _1018.x = _379.x;\n            _1018.y = _379.y;\n            m = _1018;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1018;\n            _953 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _410 = fa_tex_fix(param_12, param_13);\n    vec4 _1021 = mrt;\n    _1021.x = _410.x;\n    _1021.y = _410.y;\n    _1021.z = _410.z;\n    mrt = _1021;\n    vec4 _442 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _442.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _454 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _486 = fa_tex_fix(param_20, param_21);\n    float _958 = fa_mesh_fs_params[20].x;\n    float _959 = fa_mesh_fs_params[20].y;\n    float _962 = fa_mesh_fs_params[20].z;\n    float _961 = fa_mesh_fs_params[21].w;\n    float _964 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _958 *= _454.y;\n            _959 *= _454.z;\n            _961 *= _442.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _962 *= mrt.x;\n            _964 *= mrt.w;\n        }\n    }\n    return Surface(_315.xyz, _315.w, _953, clamp(fa_mesh_fs_params[5].x * _410.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _410.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_454.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _486), _958, _959, fa_mesh_fs_params[21].xyz, _961, _962, fa_mesh_fs_params[20].w, _964, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _976);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _824 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _824 = -_824;\n    }\n    vec2 param = fa_uv;\n    vec2 _656 = fa_retro_uv(param);\n    bool _664 = fa_mesh_fs_params[65].x > 0.0;\n    bool _672;\n    if (_664)\n    {\n        _672 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _672 = _664;\n    }\n    vec4 _673;\n    if (_672)\n    {\n        _673 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _673 = fa_mesh_fs_params[0];\n    }\n    vec3 _686 = normalize(_673.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _824, fa_world_tangent, _656, fa_vertex_color, _686, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _701 = normalize(param_3.normal);\n    vec3 _716 = normalize(vec3(dot(fa_pre_r0, _701), dot(fa_pre_r1, _701), dot(fa_pre_r2, _701)));\n    float _728 = _716.z;\n    vec2 e = _716.xy / vec2((abs(_716.x) + abs(_716.y)) + abs(_728));\n    if (_728 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _771 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _778;\n    if (_771)\n    {\n        _778 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _778 = _771;\n    }\n    if (_778)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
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
            "inst_name": "_364",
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
            "inst_name": "_157",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _202 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_202 >> 16) & 255), float((_202 >> 8) & 255), float(_202 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _385 = int(fa_skin[0].y);\n    return (_385 == (-2)) ? fa_anim_header : _385;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _268 = cross(model[1].xyz, model[2].xyz);\n    float _272 = (dot(model[0].xyz, _268) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_268 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _272, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _272), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _130 = fa_mesh_vs_params[11].x > 0.0;\n    bool _137;\n    if (_130)\n    {\n        _137 = p.w > 0.0;\n    }\n    else\n    {\n        _137 = _130;\n    }\n    if (_137)\n    {\n        vec2 _151 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _152 = p;\n        float _155 = p.w;\n        float _166 = p.w;\n        vec2 _167 = (floor(((_152.xy / vec2(_155)) * _151) + vec2(0.5)) / _151) * _166;\n        p.x = _167.x;\n        p.y = _167.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _179;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _179 = uv * p.w;\n    }\n    else\n    {\n        _179 = uv;\n    }\n    return _179;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    if (_709 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _822;\n    if (has_prev)\n    {\n        _822 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _822 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _837 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1130 = _837.uv;\n    VertexData param_6 = _837;\n    vertex(param_6);\n    _1130 = param_6.uv;\n    mat4 _845 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _852 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _871 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _852;\n    vec4 clip = _871;\n    vec4 param_7 = _871;\n    vec4 _877 = fa_retro_snap(param_7);\n    clip = _877;\n    vec2 param_8 = _1130;\n    vec4 param_9 = _877;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_845 * _852).z;\n    fa_pre_r0 = vec3(_845[0].x, _845[1].x, _845[2].x);\n    fa_pre_r1 = vec3(_845[0].y, _845[1].y, _845[2].y);\n    fa_pre_r2 = vec3(_845[0].z, _845[1].z, _845[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_822)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _852).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_123",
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
            "inst_name": "_382",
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
            "inst_name": "_818",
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
            "inst_name": "_157",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _194 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_194 >> 16) & 255), float((_194 >> 8) & 255), float(_194 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _362 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _362) & 65535u);\n    return float((weights[i >> 1] >> _362) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _408 = int(fa_skin[1].x);\n    if (_408 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _425 = uintBitsToFloat(weights[i]);\n            int _438 = base + ((int(joints[i]) + ((_425 < 0.0) ? 256 : 0)) * 3);\n            float _441 = abs(_425);\n            int param = _438;\n            r0 += (fa_pal_texel(param) * _441);\n            int param_1 = _438 + 1;\n            r1 += (fa_pal_texel(param_1) * _441);\n            int param_2 = _438 + 2;\n            r2 += (fa_pal_texel(param_2) * _441);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _408)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _492 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_492 == 0.0)\n            {\n                break;\n            }\n            int _503 = base + (param_6 * 3);\n            total += _492;\n            int param_7 = _503;\n            r0 += (fa_pal_texel(param_7) * _492);\n            int param_8 = _503 + 1;\n            r1 += (fa_pal_texel(param_8) * _492);\n            int param_9 = _503 + 2;\n            r2 += (fa_pal_texel(param_9) * _492);\n        }\n        if ((_408 < 8) && (total > 0.0))\n        {\n            vec4 _541 = vec4(total);\n            r0 /= _541;\n            r1 /= _541;\n            r2 /= _541;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _260 = cross(model[1].xyz, model[2].xyz);\n    float _264 = (dot(model[0].xyz, _260) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_260 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _264, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _264), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _122 = fa_mesh_vs_params[11].x > 0.0;\n    bool _129;\n    if (_122)\n    {\n        _129 = p.w > 0.0;\n    }\n    else\n    {\n        _129 = _122;\n    }\n    if (_129)\n    {\n        vec2 _143 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _144 = p;\n        float _147 = p.w;\n        float _158 = p.w;\n        vec2 _159 = (floor(((_144.xy / vec2(_147)) * _143) + vec2(0.5)) / _143) * _158;\n        p.x = _159.x;\n        p.y = _159.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _171;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _171 = uv * p.w;\n    }\n    else\n    {\n        _171 = uv;\n    }\n    return _171;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _626 = int(fa_skin[1].x);\n    if (_626 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _643 = uintBitsToFloat(weights[i]);\n            int _655 = base + ((int(joints[i]) + ((_643 < 0.0) ? 256 : 0)) * 3);\n            float _658 = abs(_643);\n            int param = _655;\n            r0 += (fa_prev_pal_texel(param) * _658);\n            int param_1 = _655 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _658);\n            int param_2 = _655 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _658);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _626)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _709 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_709 == 0.0)\n            {\n                break;\n            }\n            int _720 = base + (param_6 * 3);\n            total += _709;\n            int param_7 = _720;\n            r0 += (fa_prev_pal_texel(param_7) * _709);\n            int param_8 = _720 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _709);\n            int param_9 = _720 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _709);\n        }\n        if ((_626 < 8) && (total > 0.0))\n        {\n            vec4 _758 = vec4(total);\n            r0 /= _758;\n            r1 /= _758;\n            r2 /= _758;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1087 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1087;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _880;\n    if (has_prev)\n    {\n        _880 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _880 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _895 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1192 = _895.uv;\n    VertexData param_6 = _895;\n    vertex(param_6);\n    _1192 = param_6.uv;\n    mat4 _903 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _910 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _929 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _910;\n    vec4 clip = _929;\n    vec4 param_7 = _929;\n    vec4 _935 = fa_retro_snap(param_7);\n    clip = _935;\n    vec2 param_8 = _1192;\n    vec4 param_9 = _935;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_903 * _910).z;\n    fa_pre_r0 = vec3(_903[0].x, _903[1].x, _903[2].x);\n    fa_pre_r1 = vec3(_903[0].y, _903[1].y, _903[2].y);\n    fa_pre_r2 = vec3(_903[0].z, _903[1].z, _903[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_880)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _910).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1147 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1147;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_396",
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
            "inst_name": "_876",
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
            "inst_name": "_157",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _225 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_225 >> 16) & 255), float((_225 >> 8) & 255), float(_225 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nint fa_morph_header()\n{\n    int _868 = int(fa_skin[0].y);\n    return (_868 == (-2)) ? fa_anim_header : _868;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _393 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _393) & 65535u);\n    return float((weights[i >> 1] >> _393) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _439 = int(fa_skin[1].x);\n    if (_439 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _456 = uintBitsToFloat(weights[i]);\n            int _469 = base + ((int(joints[i]) + ((_456 < 0.0) ? 256 : 0)) * 3);\n            float _472 = abs(_456);\n            int param = _469;\n            r0 += (fa_pal_texel(param) * _472);\n            int param_1 = _469 + 1;\n            r1 += (fa_pal_texel(param_1) * _472);\n            int param_2 = _469 + 2;\n            r2 += (fa_pal_texel(param_2) * _472);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _439)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _523 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_523 == 0.0)\n            {\n                break;\n            }\n            int _534 = base + (param_6 * 3);\n            total += _523;\n            int param_7 = _534;\n            r0 += (fa_pal_texel(param_7) * _523);\n            int param_8 = _534 + 1;\n            r1 += (fa_pal_texel(param_8) * _523);\n            int param_9 = _534 + 2;\n            r2 += (fa_pal_texel(param_9) * _523);\n        }\n        if ((_439 < 8) && (total > 0.0))\n        {\n            vec4 _572 = vec4(total);\n            r0 /= _572;\n            r1 /= _572;\n            r2 /= _572;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _291 = cross(model[1].xyz, model[2].xyz);\n    float _295 = (dot(model[0].xyz, _291) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_291 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _295, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _295), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _153 = fa_mesh_vs_params[11].x > 0.0;\n    bool _160;\n    if (_153)\n    {\n        _160 = p.w > 0.0;\n    }\n    else\n    {\n        _160 = _153;\n    }\n    if (_160)\n    {\n        vec2 _174 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _175 = p;\n        float _178 = p.w;\n        float _189 = p.w;\n        vec2 _190 = (floor(((_175.xy / vec2(_178)) * _174) + vec2(0.5)) / _174) * _189;\n        p.x = _190.x;\n        p.y = _190.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _202;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _202 = uv * p.w;\n    }\n    else\n    {\n        _202 = uv;\n    }\n    return _202;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _657 = int(fa_skin[1].x);\n    if (_657 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _674 = uintBitsToFloat(weights[i]);\n            int _686 = base + ((int(joints[i]) + ((_674 < 0.0) ? 256 : 0)) * 3);\n            float _689 = abs(_674);\n            int param = _686;\n            r0 += (fa_prev_pal_texel(param) * _689);\n            int param_1 = _686 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _689);\n            int param_2 = _686 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _689);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _657)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _740 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_740 == 0.0)\n            {\n                break;\n            }\n            int _751 = base + (param_6 * 3);\n            total += _740;\n            int param_7 = _751;\n            r0 += (fa_prev_pal_texel(param_7) * _740);\n            int param_8 = _751 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _740);\n            int param_9 = _751 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _740);\n        }\n        if ((_657 < 8) && (total > 0.0))\n        {\n            vec4 _789 = vec4(total);\n            r0 /= _789;\n            r1 /= _789;\n            r2 /= _789;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    if (_1192 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1506 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1506) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1300;\n    if (has_prev)\n    {\n        _1300 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1300 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1315 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1629 = _1315.uv;\n    VertexData param_6 = _1315;\n    vertex(param_6);\n    _1629 = param_6.uv;\n    mat4 _1323 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1330 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1349 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1330;\n    vec4 clip = _1349;\n    vec4 param_7 = _1349;\n    vec4 _1355 = fa_retro_snap(param_7);\n    clip = _1355;\n    vec2 param_8 = _1629;\n    vec4 param_9 = _1355;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1323 * _1330).z;\n    fa_pre_r0 = vec3(_1323[0].x, _1323[1].x, _1323[2].x);\n    fa_pre_r1 = vec3(_1323[0].y, _1323[1].y, _1323[2].y);\n    fa_pre_r2 = vec3(_1323[0].z, _1323[1].z, _1323[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1300)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1330).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1588 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1588;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_147",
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
            "inst_name": "_427",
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
            "inst_name": "_1296",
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
            "inst_name": "_157",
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
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_242",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_184",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _92 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_92 >> 16) & 255), float((_92 >> 8) & 255), float(_92 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _283 = int(fa_skin[0].y);\n    return (_283 == (-2)) ? fa_anim_header : _283;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _293 = fa_morph_header();\n    if (_293 < 0)\n    {\n        return;\n    }\n    int param = _293;\n    vec4 _302 = fa_pal_texel(param);\n    int _308 = min(int(_302.x), 64);\n    int _312 = int(_302.y);\n    int _317 = max(int(_302.z), 1);\n    int _321 = int(_302.w);\n    int _324 = _321 & 1;\n    int _325 = 1 + _324;\n    int _329 = _325 + ((_321 >> 1) & 1);\n    if (gl_VertexID >= _312)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _369;\n    for (int i = 0; i < _308; i++)\n    {\n        int param_1 = (_293 + 1) + (i >> 1);\n        vec4 _364 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _369 = _364.xy;\n        }\n        else\n        {\n            _369 = _364.zw;\n        }\n        int _387 = ((int(_369.x) * _312) + gl_VertexID) * _329;\n        int param_2 = _387;\n        int param_3 = _317;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _369.y);\n        if (shading)\n        {\n            if (_324 != 0)\n            {\n                int param_4 = _387 + 1;\n                int param_5 = _317;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _369.y);\n            }\n            if ((_321 & 2) != 0)\n            {\n                int param_6 = _387 + _325;\n                int param_7 = _317;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _369.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _446 = tangent;\n    vec3 _448 = _446.xyz + dt;\n    tangent.x = _448.x;\n    tangent.y = _448.y;\n    tangent.z = _448.z;\n    bool _462;\n    if (shading)\n    {\n        _462 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _462 = shading;\n    }\n    if (_462)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_321 & 2) != 0)\n        {\n            vec4 _478 = tangent;\n            vec4 _480 = tangent;\n            vec4 _485 = tangent;\n            vec3 _487 = _485.xyz * inversesqrt(max(dot(_478.xyz, _480.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _487.x;\n            tangent.y = _487.y;\n            tangent.z = _487.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _156 = cross(model[1].xyz, model[2].xyz);\n    float _161 = (dot(model[0].xyz, _156) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_156 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _161, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _161), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_214",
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
            "inst_name": "_279",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _256 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _256) & 65535u);\n    return float((weights[i >> 1] >> _256) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _304 = int(fa_skin[1].x);\n    if (_304 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _321 = uintBitsToFloat(weights[i]);\n            int _334 = base + ((int(joints[i]) + ((_321 < 0.0) ? 256 : 0)) * 3);\n            float _337 = abs(_321);\n            int param = _334;\n            r0 += (fa_pal_texel(param) * _337);\n            int param_1 = _334 + 1;\n            r1 += (fa_pal_texel(param_1) * _337);\n            int param_2 = _334 + 2;\n            r2 += (fa_pal_texel(param_2) * _337);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _304)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _388 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_388 == 0.0)\n            {\n                break;\n            }\n            int _399 = base + (param_6 * 3);\n            total += _388;\n            int param_7 = _399;\n            r0 += (fa_pal_texel(param_7) * _388);\n            int param_8 = _399 + 1;\n            r1 += (fa_pal_texel(param_8) * _388);\n            int param_9 = _399 + 2;\n            r2 += (fa_pal_texel(param_9) * _388);\n        }\n        if ((_304 < 8) && (total > 0.0))\n        {\n            vec4 _437 = vec4(total);\n            r0 /= _437;\n            r1 /= _437;\n            r2 /= _437;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _82 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_82 >> 16) & 255), float((_82 >> 8) & 255), float(_82 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _573 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _573;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_203",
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
            "inst_name": "_290",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _282 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _282) & 65535u);\n    return float((weights[i >> 1] >> _282) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _330 = int(fa_skin[1].x);\n    if (_330 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _347 = uintBitsToFloat(weights[i]);\n            int _360 = base + ((int(joints[i]) + ((_347 < 0.0) ? 256 : 0)) * 3);\n            float _363 = abs(_347);\n            int param = _360;\n            r0 += (fa_pal_texel(param) * _363);\n            int param_1 = _360 + 1;\n            r1 += (fa_pal_texel(param_1) * _363);\n            int param_2 = _360 + 2;\n            r2 += (fa_pal_texel(param_2) * _363);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _330)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _414 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_414 == 0.0)\n            {\n                break;\n            }\n            int _425 = base + (param_6 * 3);\n            total += _414;\n            int param_7 = _425;\n            r0 += (fa_pal_texel(param_7) * _414);\n            int param_8 = _425 + 1;\n            r1 += (fa_pal_texel(param_8) * _414);\n            int param_9 = _425 + 2;\n            r2 += (fa_pal_texel(param_9) * _414);\n        }\n        if ((_330 < 8) && (total > 0.0))\n        {\n            vec4 _463 = vec4(total);\n            r0 /= _463;\n            r1 /= _463;\n            r2 /= _463;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _108 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_108 >> 16) & 255), float((_108 >> 8) & 255), float(_108 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nint fa_morph_header()\n{\n    int _542 = int(fa_skin[0].y);\n    return (_542 == (-2)) ? fa_anim_header : _542;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _552 = fa_morph_header();\n    if (_552 < 0)\n    {\n        return;\n    }\n    int param = _552;\n    vec4 _561 = fa_pal_texel(param);\n    int _567 = min(int(_561.x), 64);\n    int _571 = int(_561.y);\n    int _576 = max(int(_561.z), 1);\n    int _580 = int(_561.w);\n    int _583 = _580 & 1;\n    int _584 = 1 + _583;\n    int _588 = _584 + ((_580 >> 1) & 1);\n    if (gl_VertexID >= _571)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _628;\n    for (int i = 0; i < _567; i++)\n    {\n        int param_1 = (_552 + 1) + (i >> 1);\n        vec4 _623 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _628 = _623.xy;\n        }\n        else\n        {\n            _628 = _623.zw;\n        }\n        int _646 = ((int(_628.x) * _571) + gl_VertexID) * _588;\n        int param_2 = _646;\n        int param_3 = _576;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _628.y);\n        if (shading)\n        {\n            if (_583 != 0)\n            {\n                int param_4 = _646 + 1;\n                int param_5 = _576;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _628.y);\n            }\n            if ((_580 & 2) != 0)\n            {\n                int param_6 = _646 + _584;\n                int param_7 = _576;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _628.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _705 = tangent;\n    vec3 _707 = _705.xyz + dt;\n    tangent.x = _707.x;\n    tangent.y = _707.y;\n    tangent.z = _707.z;\n    bool _721;\n    if (shading)\n    {\n        _721 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _721 = shading;\n    }\n    if (_721)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_580 & 2) != 0)\n        {\n            vec4 _737 = tangent;\n            vec4 _739 = tangent;\n            vec4 _744 = tangent;\n            vec3 _746 = _744.xyz * inversesqrt(max(dot(_737.xyz, _739.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _746.x;\n            tangent.y = _746.y;\n            tangent.z = _746.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _171 = cross(model[1].xyz, model[2].xyz);\n    float _176 = (dot(model[0].xyz, _171) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_171 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _176, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _176), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _840 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _840;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_229",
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
            "inst_name": "_316",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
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
