{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "5f2db08f44a3252c0f73314675e5b456247d8a75f9c1e69f7456a0b6644cdc2d",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6578[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9833;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9833 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9833 = uv;\n    }\n    return _9833;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1863 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1870;\n    if (!_1863)\n    {\n        _1870 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1870 = _1863;\n    }\n    bool _1878;\n    if (!_1870)\n    {\n        _1878 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1878 = _1870;\n    }\n    bool _1885;\n    if (!_1878)\n    {\n        _1885 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1885 = _1878;\n    }\n    bool _1892;\n    if (!_1885)\n    {\n        _1892 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1892 = _1885;\n    }\n    if (_1892)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1902 = vec4(world_pos, 1.0);\n    float _1908 = dot(fa_mesh_fs_params[16], _1902);\n    if (!(_1908 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1930 = vec2(dot(fa_mesh_fs_params[14], _1902), dot(fa_mesh_fs_params[15], _1902)) / vec2(_1908);\n    int _1934 = int(fa_mesh_fs_params[18].x);\n    int _1938 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1938) + clamp(int(floor(((_1930.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1938 - 1)) * _1934)) + clamp(int(floor(((_1930.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1934 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2014 = fa_cluster_texel(param);\n    return ivec2(int(_2014.x), int(_2014.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8523 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8526 = fwidth(_8523);\n    bool _8529 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8536;\n    if (!_8529)\n    {\n        _8536 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8536 = _8529;\n    }\n    if (_8536)\n    {\n        fa_rt_slope = min(1.5 * _8526, 0.100000001490116119384765625 * _8523);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8551 = fa_cluster_lookup(param);\n    fa_cl_slot = _8551.x;\n    fa_cl_local = _8551.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9817 = fa_linear_to_srgb(param);\n        c = _9817;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9825 = fa_srgb_to_linear(param_1);\n            c = _9825;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _712;\n    if (i.front_facing)\n    {\n        _712 = i.world_normal;\n    }\n    else\n    {\n        _712 = -i.world_normal;\n    }\n    vec3 _736 = normalize(i.world_tangent.xyz - (_712 * dot(_712, i.world_tangent.xyz)));\n    vec3 _763 = normalize(((_736 * m.x) + ((cross(_712, _736) * i.world_tangent.w) * m.y)) + (_712 * m.z));\n    vec3 _766;\n    if (i.front_facing)\n    {\n        _766 = _763;\n    }\n    else\n    {\n        _766 = -_763;\n    }\n    return _766;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9979 = fa_tex_fix(param_2, param_3);\n    vec4 _14816 = base_t;\n    _14816.x = _9979.x;\n    _14816.y = _9979.y;\n    _14816.z = _9979.z;\n    base_t = _14816;\n    vec4 _9993 = (_14816 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _14489 = i.world_normal;\n    vec2 _14512 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _10028 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_10028 * 2.0) - vec3(1.0);\n        bool _10035 = fa_mesh_fs_params[57].w > 0.5;\n        bool _10042;\n        if (_10035)\n        {\n            _10042 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _10042 = _10035;\n        }\n        if (_10042)\n        {\n            _14512 = m.xy;\n        }\n        else\n        {\n            vec3 _10051 = m;\n            vec2 _10053 = _10051.xy * fa_mesh_fs_params[6].x;\n            vec3 _14824 = _10051;\n            _14824.x = _10053.x;\n            _14824.y = _10053.y;\n            m = _14824;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _14824;\n            _14489 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10083 = fa_tex_fix(param_12, param_13);\n    vec4 _14827 = mrt;\n    _14827.x = _10083.x;\n    _14827.y = _10083.y;\n    _14827.z = _10083.z;\n    mrt = _14827;\n    vec4 _10113 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10113.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10124 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10156 = fa_tex_fix(param_20, param_21);\n    float _14494 = fa_mesh_fs_params[20].x;\n    float _14495 = fa_mesh_fs_params[20].y;\n    float _14498 = fa_mesh_fs_params[20].z;\n    float _14497 = fa_mesh_fs_params[21].w;\n    float _14500 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _14494 *= _10124.y;\n            _14495 *= _10124.z;\n            _14497 *= _10113.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _14498 *= mrt.x;\n            _14500 *= mrt.w;\n        }\n    }\n    return Surface(_9993.xyz, _9993.w, _14489, clamp(fa_mesh_fs_params[5].x * _10083.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10083.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10124.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10156), _14494, _14495, fa_mesh_fs_params[21].xyz, _14497, _14498, fa_mesh_fs_params[20].w, _14500, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _14512);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2094 = rect.zw - rect.xy;\n    vec2 _2098 = _2094 * atlas;\n    vec2 _2102 = ddx * _2098;\n    vec2 _2106 = ddy * _2098;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2094), clamp(0.5 * log2(max(max(dot(_2102, _2102), dot(_2106, _2106)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2139 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2146;\n    if (!_2139)\n    {\n        _2146 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2146 = _2139;\n    }\n    if (_2146)\n    {\n        return;\n    }\n    vec3 _2152 = dFdx(world_pos);\n    vec3 _2155 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2159 = fa_cluster_texel(param);\n    int _2163 = int(_2159.w);\n    if (_2163 < 1)\n    {\n        return;\n    }\n    int _2173 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2173;\n    vec4 _2177 = fa_light_texel(param_1);\n    vec2 _2180 = _2177.yz;\n    int _2184 = int(_2177.w);\n    int param_2 = _2173 + 1;\n    vec4 _2189 = fa_light_texel(param_2);\n    float _2190 = _2189.x;\n    int _2196 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2200 = int(_2159.z);\n    vec3 _2465;\n    for (int k = 0; k < _2163; k++)\n    {\n        int _2213 = _2200 + k;\n        int param_3 = _2184 + (_2213 >> 2);\n        int _2230 = (_2173 + 2) + (int(fa_light_texel(param_3)[_2213 & 3]) * 7);\n        int param_4 = _2230 + 6;\n        vec4 _2235 = fa_light_texel(param_4);\n        if (((int(_2235.w + 0.5) >> _2196) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2230;\n        vec4 _2250 = fa_light_texel(param_5);\n        int param_6 = _2230 + 1;\n        vec4 _2255 = fa_light_texel(param_6);\n        int param_7 = _2230 + 2;\n        vec4 _2260 = fa_light_texel(param_7);\n        vec3 _2263 = _2250.xyz;\n        float _2268 = dot(_2263, world_pos) + _2250.w;\n        vec3 _2270 = _2255.xyz;\n        float _2275 = dot(_2270, world_pos) + _2255.w;\n        vec3 _2277 = _2260.xyz;\n        float _2282 = dot(_2277, world_pos) + _2260.w;\n        bool _2287 = abs(_2268) > 0.5;\n        bool _2295;\n        if (!_2287)\n        {\n            _2295 = abs(_2275) > 0.5;\n        }\n        else\n        {\n            _2295 = _2287;\n        }\n        bool _2303;\n        if (!_2295)\n        {\n            _2303 = abs(_2282) > 0.5;\n        }\n        else\n        {\n            _2303 = _2295;\n        }\n        if (_2303)\n        {\n            continue;\n        }\n        float _2318 = clamp(dot(geo_normal, normalize(_2277)) * _2235.z, 0.0, 1.0);\n        if (_2318 <= 0.0)\n        {\n            continue;\n        }\n        float _2338 = (clamp((0.5 - abs(_2282)) * 10.0, 0.0, 1.0) * _2318) * _2235.x;\n        vec2 _2346 = vec2(_2268 + 0.5, 0.5 - _2275);\n        vec2 _2356 = vec2(dot(_2263, _2152), dot(_2270, _2152));\n        vec2 _2366 = vec2(dot(_2263, _2155), dot(_2270, _2155));\n        int param_8 = _2230 + 5;\n        vec4 _2371 = fa_light_texel(param_8);\n        int param_9 = _2230 + 3;\n        vec4 _2376 = fa_light_texel(param_9);\n        int param_10 = _2230 + 4;\n        vec4 _2381 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2371.xyz;\n        bool _2391 = _2376.z > _2376.x;\n        if (_2391)\n        {\n            vec4 param_11 = _2376;\n            vec2 param_12 = _2346;\n            vec2 param_13 = _2180;\n            vec2 param_14 = _2356;\n            vec2 param_15 = _2366;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2190 > 0.5) && (_2190 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2417 = fa_dc_to_linear(param_16);\n                vec4 _14590 = tx;\n                _14590.x = _2417.x;\n                _14590.y = _2417.y;\n                _14590.z = _2417.z;\n                tx = _14590;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2338 * tex_a) * _2371.w, 0.0, 1.0)));\n        if (_2381.z > _2381.x)\n        {\n            vec4 param_17 = _2381;\n            vec2 param_18 = _2346;\n            vec2 param_19 = _2180;\n            vec2 param_20 = _2356;\n            vec2 param_21 = _2366;\n            vec4 _2461 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2190 > 1.5)\n            {\n                vec3 param_22 = _2461.xyz;\n                vec3 _2471 = fa_dc_to_srgb(param_22);\n                _2465 = _2471;\n            }\n            else\n            {\n                _2465 = _2461.xyz;\n            }\n            vec3 _2480 = (_2465 * 2.0) - vec3(1.0);\n            vec2 _2485 = _2480.xy * _2235.y;\n            vec3 _2507 = (normalize(_2263) * _2485.x) + (normalize(_2270) * _2485.y);\n            vec3 _2510 = normalize(normal);\n            normal = normalize(mix(_2510, normalize((_2510 * max(_2480.z, 0.0500000007450580596923828125)) + (_2507 - (_2510 * dot(_2510, _2507)))), vec3(clamp(_2338 * (_2391 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10485 = ix < org.x;\n    bool _10494;\n    if (!_10485)\n    {\n        _10494 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10494 = _10485;\n    }\n    bool _10502;\n    if (!_10494)\n    {\n        _10502 = iz < org.y;\n    }\n    else\n    {\n        _10502 = _10494;\n    }\n    bool _10511;\n    if (!_10502)\n    {\n        _10511 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10511 = _10502;\n    }\n    if (_10511)\n    {\n        return 0.0;\n    }\n    int _10521 = ((ix & 31) * 32) + (iz & 31);\n    int _10526 = base + (_10521 >> 2);\n    vec4 _10537 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10526 & 1023, _10526 >> 10), 0);\n    int _10540 = _10521 & 3;\n    float _10544;\n    if (_10540 == 0)\n    {\n        _10544 = _10537.x;\n    }\n    else\n    {\n        float _10552;\n        if (_10540 == 1)\n        {\n            _10552 = _10537.y;\n        }\n        else\n        {\n            float _10560;\n            if (_10540 == 2)\n            {\n                _10560 = _10537.z;\n            }\n            else\n            {\n                _10560 = _10537.w;\n            }\n            _10552 = _10560;\n        }\n        _10544 = _10552;\n    }\n    return float(y < (_10544 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10590 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10595 = _10590.xz - vec2(0.5);\n    vec2 _10598 = floor(_10595);\n    vec2 _10602 = _10595 - _10598;\n    int _10606 = int(_10598.x);\n    int _10610 = int(_10598.y);\n    int _10614 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10622 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10606;\n    int param_1 = _10610;\n    float _10630 = _10590.y;\n    float param_2 = _10630;\n    int param_3 = _10614;\n    ivec2 param_4 = _10622;\n    int _10638 = _10606 + 1;\n    int param_5 = _10638;\n    int param_6 = _10610;\n    float param_7 = _10630;\n    int param_8 = _10614;\n    ivec2 param_9 = _10622;\n    int _10652 = _10610 + 1;\n    int param_10 = _10606;\n    int param_11 = _10652;\n    float param_12 = _10630;\n    int param_13 = _10614;\n    ivec2 param_14 = _10622;\n    int param_15 = _10638;\n    int param_16 = _10652;\n    float param_17 = _10630;\n    int param_18 = _10614;\n    ivec2 param_19 = _10622;\n    float _10682 = _10602.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10682), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10682), _10602.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10272 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10282 = _10272 + vec3(dot(_10272, _10272.yzx + vec3(33.3300018310546875)));\n    return fract((_10282.x + _10282.y) * _10282.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10296 = floor(p);\n    vec2 _10299 = fract(p);\n    vec2 _10307 = (_10299 * _10299) * (vec2(3.0) - (_10299 * 2.0));\n    vec2 _10312 = mod(_10296, vec2(period));\n    vec2 _10319 = mod(_10296 + vec2(1.0), vec2(period));\n    vec2 param = _10312;\n    vec2 param_1 = vec2(_10319.x, _10312.y);\n    float _10331 = _10307.x;\n    vec2 param_2 = vec2(_10312.x, _10319.y);\n    vec2 param_3 = _10319;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10331), mix(fa_hash21(param_2), fa_hash21(param_3), _10331), _10307.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10374 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10374 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10382 = xz * 3.0;\n    vec2 _10388 = mod(floor(_10382), vec2(3840.0));\n    vec2 param = _10388 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10406 = fract(_10382) - vec2(0.5);\n    vec2 param_1 = _10388 + vec2(3.0);\n    vec2 param_2 = _10388 + vec2(29.0);\n    vec2 _10424 = _10406 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10388 + vec2(17.0);\n    float _10436 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10439 = length(_10424);\n    float _10444 = _10439 - (_10436 * 0.3499999940395355224609375);\n    return (_10424 / vec2(max(_10439, 9.9999997473787516355514526367188e-05))) * ((sin(_10444 * 70.0) * (((1.0 - _10436) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10444)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10406.x), abs(_10406.y))))) * _10374);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10698 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10698;\n    float _10702 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10702;\n    float _10706 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10706;\n    if (((_10698 <= 0.0) && (_10702 <= 0.0)) && (_10706 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10724 = 1.0 - fa_shelter(param);\n    float _10726 = wet;\n    float _10727 = _10726 * _10724;\n    wet = _10727;\n    float _10729 = snow;\n    float _10730 = _10729 * _10724;\n    snow = _10730;\n    float _10732 = pud;\n    float _10733 = _10732 * _10724;\n    pud = _10733;\n    if (((_10727 <= 0.0) && (_10730 <= 0.0)) && (_10733 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10748 = s.normal;\n    float _10752 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10748).y);\n    float _10755 = s.metallic;\n    float _10757 = 1.0 - clamp(_10755, 0.0, 1.0);\n    float _10761 = 1.0 - _10752;\n    float _10762 = wet * _10761;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10762) * _10757));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10762);\n    float _10785 = (0.300000011920928955078125 * _10762) * _10757;\n    if (_10785 > s.clearcoat)\n    {\n        s.clearcoat = _10785;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10798;\n    if (pud > 0.0)\n    {\n        _10798 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10798 = 0.0;\n    }\n    if (_10798 > 0.0)\n    {\n        vec2 _10816 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10816 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10816 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10849 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10798) * _10761;\n        if (_10849 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10849));\n            float _10864 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10864 > 0.0)\n            {\n                vec2 param_5 = _10816;\n                float param_6 = _10864;\n                float param_7 = fa_footprint;\n                vec2 _10876 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10876.x, 0.0, _10876.y) * _10849);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10849));\n            s.metallic *= (1.0 - _10849);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10849);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10849);\n            s.clearcoat = max(s.clearcoat, _10849);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10752 * 0.949999988079071044921875));\n    s.metallic *= _10761;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10752);\n    s.clearcoat *= _10761;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _11578 = float(3 << rootLevel);\n    float span = _11578;\n    vec3 _11584 = floor(rel / vec3(_11578));\n    bool _11587 = any(lessThan(_11584, vec3(0.0)));\n    bool _11595;\n    if (!_11587)\n    {\n        _11595 = any(greaterThanEqual(_11584, dims));\n    }\n    else\n    {\n        _11595 = _11587;\n    }\n    if (_11595)\n    {\n        return 0;\n    }\n    int _11615 = int((_11584.x + (dims.x * (_11584.y + (dims.y * _11584.z)))) + 0.5);\n    int param = base + (_11615 / 4);\n    int code = int(fa_light_texel(param)[_11615 & 3]);\n    vec3 org = _11584 * span;\n    int _11633 = rootLevel + 2;\n    for (int k = 0; (k < _11633) && (code > 0); k++)\n    {\n        float _11646 = span;\n        float _11647 = _11646 * 0.5;\n        span = _11647;\n        vec3 _11649 = org;\n        vec3 _11654 = step(_11649 + vec3(_11647), rel);\n        org = _11649 + (_11654 * _11647);\n        int _11672 = int(((_11654.x + (2.0 * _11654.y)) + (4.0 * _11654.z)) + 0.5);\n        int param_1 = (base + code) + (_11672 / 4);\n        code = int(fa_light_texel(param_1)[_11672 & 3]);\n    }\n    int _11689;\n    if (code < 0)\n    {\n        _11689 = -code;\n    }\n    else\n    {\n        _11689 = 0;\n    }\n    return _11689;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5683 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5686 = _5683.x;\n    float _5688 = _5683.z;\n    vec2 e = vec2(_5686, _5688);\n    if (_5683.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5688)) * ((_5686 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5686)) * ((_5688 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _11704 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _11712 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _11720 = fa_light_texel(param_2);\n    float _11724 = max(_11704.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11732 = (fa_world_pos - _11704.xyz) / vec3(_11724);\n    int _11739 = region + int(_11720.x + 0.5);\n    int param_3 = _11739;\n    vec3 param_4 = _11732;\n    vec3 param_5 = _11712.xyz;\n    int param_6 = int(_11712.w + 0.5);\n    int _11753 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_11753 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _11767 = _11732 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _11771 = _11739 + _11753;\n    int param_7 = _11771;\n    vec4 _11773 = fa_light_texel(param_7);\n    bool _11777 = _11773.x < 0.0;\n    int _11780;\n    if (_11777)\n    {\n        _11780 = min(int(_11773.y + 0.5), 8);\n    }\n    else\n    {\n        _11780 = 1;\n    }\n    float _11794 = 0.3257350027561187744140625 * n.y;\n    float _11798 = 0.3257350027561187744140625 * n.z;\n    float _11802 = 0.3257350027561187744140625 * n.x;\n    float _11809 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11816 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11825 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11832 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11845 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _11855 = 8 + int(_11720.w);\n    int _11867;\n    float _12023;\n    float _12036;\n    float _12050;\n    for (int i = 0; i < _11780; i++)\n    {\n        if (_11777)\n        {\n            int param_8 = (_11771 + 1) + (i / 4);\n            _11867 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _11867 = _11753;\n        }\n        vec4 brick = _11773;\n        if (_11777)\n        {\n            int param_9 = _11739 + _11867;\n            brick = fa_light_texel(param_9);\n        }\n        int _11900 = int(brick.x + 0.5);\n        int _11903 = _11900 & 15;\n        float _11907 = float(1 << _11903);\n        bool _11910 = !_11777;\n        bool _11916;\n        if (_11910)\n        {\n            _11916 = (_11900 & 16) != 0;\n        }\n        else\n        {\n            _11916 = _11910;\n        }\n        bool _11920 = (_11900 & 32) != 0;\n        vec3 spot = _11732;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_11777)\n        {\n            vec3 _11929 = spot;\n            vec3 _11938 = clamp(_11929, brick.yzw, brick.yzw + vec3(3.0 * _11907));\n            float _11945 = 1.0 - (length(_11929 - _11938) / _11907);\n            within = _11945;\n            spot = _11938;\n            if (!(_11945 > 0.0))\n            {\n                continue;\n            }\n            float _11955 = 1.0 - within;\n            pull = within / max(_11955 * _11955, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _11724 * _11907;\n            info.x = float(_11903);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _11982 = (spot - brick.yzw) / vec3(_11907);\n        vec3 _11985 = floor(_11982);\n        vec3 _11986 = clamp(_11985, vec3(0.0), vec3(2.0));\n        vec3 _11991 = clamp(_11982 - _11986, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _11855; k++)\n        {\n            float _12009 = float(k & 1);\n            float _12013 = float((k >> 1) & 1);\n            float _12017 = float((k >> 2) & 1);\n            if (_12009 > 0.5)\n            {\n                _12023 = _11991.x;\n            }\n            else\n            {\n                _12023 = 1.0 - _11991.x;\n            }\n            if (_12013 > 0.5)\n            {\n                _12036 = _11991.y;\n            }\n            else\n            {\n                _12036 = 1.0 - _11991.y;\n            }\n            if (_12017 > 0.5)\n            {\n                _12050 = _11991.z;\n            }\n            else\n            {\n                _12050 = 1.0 - _11991.z;\n            }\n            float w = (_12023 * _12036) * _12050;\n            vec3 _12064 = _11986 + vec3(_12009, _12013, _12017);\n            int _12077 = int(((_12064.x + (4.0 * _12064.y)) + (16.0 * _12064.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_11739 + _11867) + 1) + (_12077 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _12097 = int(blocks[_12077 & 3]);\n            if (_12097 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_12097 < 0))\n            {\n                continue;\n            }\n            vec2 _12124 = vec2(float(_12097 % 102) * 10.0, 1024.0 + (float(_12097 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_11920)\n            {\n                vec2 param_11 = _12124 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _12147 = ((_11767 - (brick.yzw + (_12064 * _11907))) * _11724) - moved;\n            float _12150 = length(_12147);\n            if (_12150 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _12159 = _12147 / vec3(_12150);\n                float _12166 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_12159, n)) * 0.5);\n                w *= (_12166 * _12166);\n                if (!_11916)\n                {\n                    vec3 param_12 = _12159;\n                    vec2 param_13 = (_12124 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _12187 = fa_gi_fetch(param_13);\n                    float _12194 = min(_12150 / _11720.y, 1.0);\n                    float _12197 = _12187.x;\n                    if (_12194 > _12197)\n                    {\n                        float _12210 = max(_12187.y - (_12197 * _12197), 0.0);\n                        float _12215 = _12194 - _12197;\n                        float _12224 = _12210 / max(_12210 + (_12215 * _12215), 9.9999999600419720025001879548654e-13);\n                        w *= ((_12224 * _12224) * _12224);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _12124 + vec2(0.5, 10.5);\n            vec4 _12244 = fa_gi_fetch(param_14);\n            vec2 param_15 = _12124 + vec2(1.5, 10.5);\n            vec4 _12249 = fa_gi_fetch(param_15);\n            vec2 param_16 = _12124 + vec2(2.5, 10.5);\n            vec4 _12254 = fa_gi_fetch(param_16);\n            vec2 param_17 = _12124 + vec2(3.5, 10.5);\n            vec4 _12259 = fa_gi_fetch(param_17);\n            vec2 param_18 = _12124 + vec2(4.5, 10.5);\n            vec4 _12264 = fa_gi_fetch(param_18);\n            vec2 param_19 = _12124 + vec2(5.5, 10.5);\n            vec4 _12269 = fa_gi_fetch(param_19);\n            vec2 param_20 = _12124 + vec2(6.5, 10.5);\n            here += ((((((((((_12244.xyz * 0.2820948064327239990234375) + (vec3(_12244.w, _12249.xy) * _11794)) + (vec3(_12249.zw, _12254.x) * _11798)) + (_12254.yzw * _11802)) + (_12259.xyz * _11809)) + (vec3(_12259.w, _12264.xy) * _11816)) + (vec3(_12264.zw, _12269.x) * _11825)) + (_12269.yzw * _11832)) + (fa_gi_fetch(param_20).xyz * _11845)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _12360 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_12360 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_12360 / total));\n        weights += _12360;\n        if (_11910 || (_12360 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_11985, vec3(1.0)), 2.0);\n        }\n        if (_11777 && (_12360 > strongest))\n        {\n            strongest = _12360;\n            spacing = _11724 * _11907;\n            info.x = float(_11903);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _11720.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _12434 = !moving;\n    bool _12441;\n    if (_12434)\n    {\n        _12441 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _12441 = _12434;\n    }\n    if (_12441)\n    {\n        return;\n    }\n    vec4 _12446 = slot;\n    float _12448 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _12446;\n    spacing = _12448;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _12457 = left * layer.w;\n    bool _12460 = !(left > 0.001000000047497451305389404296875);\n    bool _12467;\n    if (!_12460)\n    {\n        _12467 = !(_12457 > 0.0);\n    }\n    else\n    {\n        _12467 = _12460;\n    }\n    if (_12467)\n    {\n        return;\n    }\n    acc += (layer.xyz * _12457);\n    left -= _12457;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _12485 = int(fa_mesh_fs_params[53].y + 0.5);\n    int _12490 = int(fa_mesh_fs_params[53].z + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _12490) && (i < 8); i++)\n    {\n        int param = _12485;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _12532 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _12532;\n        if (!(_12532.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_12490 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6503 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6511 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6514 = int(_6503);\n    int _6517 = int(_6511);\n    float _6527 = _6511 - float(_6517);\n    int _6582 = (_6514 * 9) + _6517;\n    int _6602 = ((_6514 + 1) * 9) + _6517;\n    return mix(mix(_6578[_6582], _6578[_6582 + 1], _6527), mix(_6578[_6602], _6578[_6602 + 1], _6527), _6503 - float(_6514));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _14398 = false;\n    float _14399 = 1.0;\n    float _14400 = 1.0;\n    float _14401 = 1.0;\n    float _14402 = 0.0;\n    float _14403 = 0.0;\n    float _14404 = 0.0;\n    float _14405 = 0.0;\n    float _14407 = 1.0;\n    bool _14408 = false;\n    vec3 _14409 = vec3(0.0);\n    float _14410 = 1.0;\n    float _14411 = 1.0;\n    float _14412 = 1.0;\n    float _14413 = 0.0;\n    float _14414 = 0.0;\n    vec3 _14415 = vec3(1.0, 0.0, 0.0);\n    vec3 _14416 = vec3(0.0, 0.0, 1.0);\n    float _14417 = 1.0;\n    float _14418 = 1.0;\n    bool _14419 = false;\n    float _14420 = 0.0;\n    vec3 _14421 = vec3(1.0, 0.0, 0.0);\n    float _14422 = 0.0;\n    float _14423 = 0.0;\n    vec3 _14424 = vec3(1.0);\n    float _14425 = 0.0;\n    float _6661 = clamp(s.specular, 0.0, 1.0);\n    float _6665 = clamp(s.ior, 1.0, 3.0);\n    bool _6670 = (_6661 != 1.0) || (_6665 != 1.5);\n    bool _6678;\n    if (!_6670)\n    {\n        _6678 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6678 = _6670;\n    }\n    if (_6678)\n    {\n        float _6686 = (_6665 - 1.0) / (_6665 + 1.0);\n        f0 = mix(min(vec3(_6686 * _6686) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6661, s.albedo, vec3(metallic));\n        _14399 = mix(_6661, 1.0, metallic);\n        _14398 = true;\n    }\n    float _6713 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6713 > 0.0)\n    {\n        float _6721 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _14402 = _6713;\n        _14403 = _6721;\n        float _6728 = _6721 * _6721;\n        _14404 = _6728;\n        _14405 = _6728 * _6728;\n        float _6740 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _14407 = _6740;\n        _14400 = 1.0 - (_6713 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6740, 0.0, 1.0), 5.0))));\n        _14398 = true;\n    }\n    vec3 _6759 = max(s.sheen_color, vec3(0.0));\n    float _6768 = max(_6759.x, max(_6759.y, _6759.z));\n    if (_6768 > 0.0)\n    {\n        float _6776 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _14408 = true;\n        _14409 = _6759;\n        _14410 = _6776;\n        _14411 = _6776 * _6776;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6776;\n        float _6793 = fa_sheen_albedo(param, param_1);\n        _14413 = _6793;\n        _14412 = 1.0 - min(_6768 * _6793, 1.0);\n        _14398 = true;\n    }\n    _14401 = _14400 * _14412;\n    float _6812 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6812 != 0.0)\n    {\n        vec3 _6827 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6827;\n        if (dot(_6827, _6827) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6839 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6839.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6839.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6839.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6843 = t;\n        vec3 _6844 = normalize(_6843);\n        t = _6844;\n        vec3 _6869 = normalize((_6844 * cos(s.anisotropy_rotation)) + ((cross(n, _6844) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _14415 = _6869;\n        _14416 = cross(n, _6869);\n        float _6879 = roughness * roughness;\n        float _6885 = mix(_6879, 1.0, _6812 * _6812);\n        bool _6887 = _6812 > 0.0;\n        _14417 = _6887 ? _6885 : _6879;\n        _14418 = _6887 ? _6879 : _6885;\n        _14414 = _6812;\n        _14398 = true;\n    }\n    float _6904 = clamp(s.hair, 0.0, 1.0);\n    if (_6904 > 0.0)\n    {\n        vec3 _6919 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6919;\n        if (dot(_6919, _6919) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6930 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6930.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6930.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6930.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6934 = t_1;\n        vec3 _6935 = normalize(_6934);\n        t_1 = _6935;\n        vec3 _6944 = cross(n, _6935) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _14421 = normalize((t_1 * s.hair_flow.x) + (_6944 * s.hair_flow.y));\n        }\n        else\n        {\n            _14421 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6944 * sin(s.anisotropy_rotation)));\n        }\n        _14419 = true;\n        _14420 = _6904;\n        _14422 = clamp(s.hair_shift, -1.0, 1.0);\n        _14423 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _14424 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _14425 = clamp(s.hair_wrap, 0.0, 1.0) * _6904;\n        _14398 = true;\n    }\n    return FaLayers(_14398, _14399, _14400, _14401, _14402, _14403, _14404, _14405, i.world_normal, _14407, _14408, _14409, _14410, _14411, _14412, _14413, _14414, _14415, _14416, _14417, _14418, _14419, _14420, _14421, _14422, _14423, _14424, _14425);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5663 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5663;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6315 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6320 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6315 > 0.0005000000237487256526947021484375)\n    {\n        if (_6320)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6315;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6315;\n        }\n    }\n    bool _6370 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6370)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6401 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6401)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6320 || _6370) || _6401)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10964 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10969 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10974 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10979 = fa_light_texel(param_3);\n    bool _10982 = _10979.z < 0.5;\n    bool _10990;\n    if (!_10982)\n    {\n        _10990 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10990 = _10982;\n    }\n    if (_10990)\n    {\n        return vec3(0.0);\n    }\n    float _10997 = max(_10964.w, 9.9999997473787516355514526367188e-05);\n    vec3 _11000 = _10969.xyz;\n    vec3 _11004 = _10964.xyz;\n    vec3 _11008 = (fa_world_pos - _11004) / vec3(_10997);\n    vec3 _11017 = min(_11008 + vec3(0.5), (_11000 - vec3(0.5)) - _11008);\n    float _11026 = min(_11017.x, min(_11017.y, _11017.z));\n    if (!(_11026 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _11041 = _11000 - vec3(1.0);\n    vec3 _11042 = clamp(_11008, vec3(0.0), _11041);\n    vec3 _11050 = min(floor(_11042), max(_11000 - vec3(2.0), vec3(0.0)));\n    vec3 _11054 = _11042 - _11050;\n    vec3 _11065 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10997));\n    int _11070 = int(_10974.y + 0.5);\n    float _11075 = 0.3257350027561187744140625 * n.y;\n    float _11079 = 0.3257350027561187744140625 * n.z;\n    float _11083 = 0.3257350027561187744140625 * n.x;\n    float _11090 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11097 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11106 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11113 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11126 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11133 = 8 + int(_10979.w);\n    float _11160;\n    float _11173;\n    float _11187;\n    for (int k = 0; k < _11133; k++)\n    {\n        float _11146 = float(k & 1);\n        float _11150 = float((k >> 1) & 1);\n        float _11154 = float((k >> 2) & 1);\n        if (_11146 > 0.5)\n        {\n            _11160 = _11054.x;\n        }\n        else\n        {\n            _11160 = 1.0 - _11054.x;\n        }\n        if (_11150 > 0.5)\n        {\n            _11173 = _11054.y;\n        }\n        else\n        {\n            _11173 = 1.0 - _11054.y;\n        }\n        if (_11154 > 0.5)\n        {\n            _11187 = _11054.z;\n        }\n        else\n        {\n            _11187 = 1.0 - _11054.z;\n        }\n        float _11197 = (_11160 * _11173) * _11187;\n        if (!(_11197 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11210 = min(_11050 + vec3(_11146, _11150, _11154), _11041);\n        int _11230 = int(((_10974.x + _11210.x) + (_10969.x * (_11210.y + (_10969.y * _11210.z)))) + 0.5);\n        vec2 _11244 = vec2(float(_11230 % _11070) * 10.0, 1024.0 + (float(_11230 / _11070) * 11.0));\n        vec2 param_4 = _11244 + vec2(9.5, 10.5);\n        vec4 _11252 = fa_gi_fetch(param_4);\n        bool _11255 = _11252.y < 0.5;\n        bool _11264;\n        if (!_11255)\n        {\n            _11264 = _11252.x > _10979.y;\n        }\n        else\n        {\n            _11264 = _11255;\n        }\n        if (_11264)\n        {\n            continue;\n        }\n        vec3 _11276 = _11065 - (_11004 + (_11210 * _10997));\n        float _11279 = length(_11276);\n        vec3 _11285 = _11276 / vec3(max(_11279, 9.9999997473787516355514526367188e-05));\n        float _11295 = max(9.9999997473787516355514526367188e-05, (dot(-_11285, n) + 1.0) * 0.5);\n        float w = _11197 * (_11295 * _11295);\n        vec3 param_5 = _11285;\n        vec2 param_6 = (_11244 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11314 = fa_gi_fetch(param_6);\n        float _11321 = _11279 / max(_10974.z, 9.9999997473787516355514526367188e-05);\n        float _11324 = _11314.x;\n        if (_11321 > _11324)\n        {\n            float _11337 = max(_11314.y - (_11324 * _11324), 0.0);\n            float _11342 = _11321 - _11324;\n            float _11351 = _11337 / max(_11337 + (_11342 * _11342), 9.9999999600419720025001879548654e-13);\n            w *= ((_11351 * _11351) * _11351);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11244 + vec2(0.5, 10.5);\n        vec2 param_8 = _11244 + vec2(1.5, 10.5);\n        vec2 param_9 = _11244 + vec2(2.5, 10.5);\n        vec2 param_10 = _11244 + vec2(3.5, 10.5);\n        vec2 param_11 = _11244 + vec2(4.5, 10.5);\n        vec2 param_12 = _11244 + vec2(5.5, 10.5);\n        vec2 param_13 = _11244 + vec2(6.5, 10.5);\n        vec2 param_14 = _11244 + vec2(7.5, 10.5);\n        vec2 param_15 = _11244 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11075)) + (fa_gi_fetch(param_9).xyz * _11079)) + (fa_gi_fetch(param_10).xyz * _11083)) + (fa_gi_fetch(param_11).xyz * _11090)) + (fa_gi_fetch(param_12).xyz * _11097)) + (fa_gi_fetch(param_13).xyz * _11106)) + (fa_gi_fetch(param_14).xyz * _11113)) + (fa_gi_fetch(param_15).xyz * _11126)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_11026 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11475;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11475 = _10979.x;\n    }\n    else\n    {\n        _11475 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10974.w * _11475);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _11495 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11503;\n    if (_11495)\n    {\n        _11503 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11503 = _11495;\n    }\n    vec4 _11504;\n    if (_11503)\n    {\n        _11504 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11504 = fa_mesh_fs_params[0];\n    }\n    vec3 _11516 = normalize(_11504.xyz - fa_world_pos);\n    int _11521 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11526 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11526) && (k < 8); k++)\n    {\n        int param = _11521 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11516;\n        vec3 _11551 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11556 = param_3 * left;\n        acc += (_11551 * _11556);\n        left -= _11556;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _12869 = 1.0 - fa_pv_cover;\n    float left = _12869;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_12869 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _12884 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _12884;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _12925 = vec4(fa_world_pos, 1.0);\n        vec2 _12944 = vec2(dot(fa_mesh_fs_params[26], _12925), dot(fa_mesh_fs_params[27], _12925)) / vec2(max(dot(fa_mesh_fs_params[28], _12925), 9.9999997473787516355514526367188e-05));\n        float _12953;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _12953 = (_12944.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _12953 = 0.5 - (_12944.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_12944.x * 0.5) + 0.5, _12953) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8491;\n    if (fa_lm.z > 0.5)\n    {\n        _8491 = 0.0;\n    }\n    else\n    {\n        _8491 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8504 = _8491 < 1.0;\n    bool _8510;\n    if (_8504)\n    {\n        int param = li;\n        _8510 = fa_light_baked(param);\n    }\n    else\n    {\n        _8510 = _8504;\n    }\n    return _8510 ? _8491 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8765 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8771;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8771 = normalize(_8765);\n    }\n    else\n    {\n        _8771 = normalize(_8765 - world_pos);\n    }\n    vec3 _8786;\n    if (dot(gn, _8771) < 0.0)\n    {\n        _8786 = -gn;\n    }\n    else\n    {\n        _8786 = gn;\n    }\n    return _8786;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1091 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1104 = (c - (ru * hx)) - p;\n        vec3 _1110 = ru * (2.0 * hx);\n        float _1116 = max(dot(_1110, _1110), 9.9999999392252902907785028219223e-09);\n        float _1120 = dot(_1104, _1110);\n        float t = clamp((-_1120) / _1116, 0.0, 1.0);\n        if (_1091)\n        {\n            float _1135 = dot(r, _1110);\n            float _1141 = _1116 - (_1135 * _1135);\n            if (abs(_1141) > (9.9999997473787516355514526367188e-06 * _1116))\n            {\n                t = clamp(((dot(r, _1104) * _1135) - _1120) / _1141, 0.0, 1.0);\n            }\n        }\n        return (p + _1104) + (_1110 * t);\n    }\n    vec3 q = p;\n    float _1173 = dot(r, axis);\n    bool _1181;\n    if (_1091)\n    {\n        _1181 = abs(_1173) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1181 = _1091;\n    }\n    if (_1181)\n    {\n        float _1191 = dot(c - p, axis) / _1173;\n        if (_1191 > 0.0)\n        {\n            q = p + (r * _1191);\n        }\n    }\n    vec3 _1204 = q - c;\n    vec2 xy = vec2(dot(_1204, ru), dot(_1204, uu));\n    if (shape > 0.5)\n    {\n        float _1219 = length(xy);\n        if (_1219 > hx)\n        {\n            xy *= (hx / _1219);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _778 = abs(d);\n    float _780 = _778.x;\n    float _782 = _778.y;\n    bool _783 = _780 >= _782;\n    bool _791;\n    if (_783)\n    {\n        _791 = _780 >= _778.z;\n    }\n    else\n    {\n        _791 = _783;\n    }\n    int _792;\n    if (_791)\n    {\n        _792 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _806;\n        if (_782 >= _778.z)\n        {\n            _806 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _806 = (d.z > 0.0) ? 4 : 5;\n        }\n        _792 = _806;\n    }\n    return _792;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1011 = dot(d, right);\n    float _1015 = dot(d, up);\n    float _1026;\n    if (((_1011 * _1011) + (_1015 * _1015)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1026 = atan(_1015, _1011) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1026 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1026 - floor(_1026)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1257 = fa_light_base(param);\n    bool _1261 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1257;\n    vec4 _1265 = fa_light_texel(param_1);\n    int param_2 = _1257 + 1;\n    vec4 _1270 = fa_light_texel(param_2);\n    float _1273 = _1270.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1284 = _1261 && (_1273 > 2.5);\n    fa_light_is_area = _1284;\n    bool _1286 = _1273 < 0.5;\n    vec3 l;\n    if (_1286)\n    {\n        l = normalize(_1265.xyz);\n        if (_1261)\n        {\n            int param_3 = _1257 + 6;\n            vec4 _1300 = fa_light_texel(param_3);\n            if (_1300.z > 0.5)\n            {\n                int param_4 = _1257 + 4;\n                vec4 _1310 = fa_light_texel(param_4);\n                int param_5 = _1257 + 5;\n                vec4 _1315 = fa_light_texel(param_5);\n                vec2 param_6 = _1300.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1310.xyz) * _1310.w, (-dot(world_pos, _1315.xyz)) * _1315.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1345 = _1265.xyz;\n        vec3 _1347 = _1345 - world_pos;\n        vec3 to_light = _1347;\n        float _1350 = length(_1347);\n        float reach = _1350;\n        bool front = true;\n        if (_1284)\n        {\n            int param_8 = _1257 + 7;\n            reach = max(_1350 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1257 + 4;\n            vec4 _1374 = fa_light_texel(param_9);\n            int param_10 = _1257 + 5;\n            vec4 _1379 = fa_light_texel(param_10);\n            int param_11 = _1257 + 6;\n            vec4 _1384 = fa_light_texel(param_11);\n            float _1385 = _1384.w;\n            int param_12 = _1257 + 2;\n            vec3 _1392 = normalize(fa_light_texel(param_12).xyz);\n            bool _1394 = _1385 > 1.5;\n            bool _1402;\n            if (!_1394)\n            {\n                _1402 = dot(_1392, to_light) < 0.0;\n            }\n            else\n            {\n                _1402 = _1394;\n            }\n            front = _1402;\n            vec3 r = vec3(0.0);\n            bool _1408 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1419;\n            if (_1408)\n            {\n                _1419 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1419 = _1408;\n            }\n            vec4 _1420;\n            if (_1419)\n            {\n                _1420 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1420 = fa_mesh_fs_params[0];\n            }\n            vec3 _1433 = _1420.xyz - world_pos;\n            bool _1437 = dot(n, n) > 0.5;\n            bool _1445;\n            if (_1437)\n            {\n                _1445 = dot(_1433, _1433) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1445 = _1437;\n            }\n            if (_1445)\n            {\n                r = reflect(-normalize(_1433), normalize(n));\n            }\n            vec3 param_13 = _1345;\n            vec3 param_14 = _1392;\n            vec3 param_15 = _1374.xyz;\n            vec3 param_16 = _1379.xyz;\n            float param_17 = _1374.w;\n            float param_18 = _1379.w;\n            float param_19 = _1385;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1481 = length(to_light);\n        dist = _1481;\n        l = to_light / vec3(max(_1481, 9.9999997473787516355514526367188e-05));\n        float _1495 = reach / max(_1265.w, 0.001000000047497451305389404296875);\n        float _1501 = clamp(1.0 - (_1495 * _1495), 0.0, 1.0);\n        float _1503;\n        if (front)\n        {\n            _1503 = _1501 * _1501;\n        }\n        else\n        {\n            _1503 = 0.0;\n        }\n        atten = _1503;\n        bool _1514 = _1273 < 2.5;\n        if ((_1273 > 1.5) && _1514)\n        {\n            int param_22 = _1257 + 2;\n            vec4 _1522 = fa_light_texel(param_22);\n            float _1532 = _1522.w;\n            int param_23 = _1257 + 3;\n            vec4 _1537 = fa_light_texel(param_23);\n            float _1538 = _1537.x;\n            float cos_inner = _1538;\n            if (_1538 > 1.5)\n            {\n                cos_inner = mix(_1532, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1532, cos_inner, dot(-l, normalize(_1522.xyz)));\n        }\n        if (_1261 && (_1273 < 1.5))\n        {\n            int param_24 = _1257 + 6;\n            vec4 _1562 = fa_light_texel(param_24);\n            if (_1562.z > 0.5)\n            {\n                vec3 _1570 = -to_light;\n                int param_25 = _1257 + 4;\n                int param_26 = _1257 + 5;\n                vec3 _1584 = fa_light_texel(param_25).xyz;\n                vec3 _1588 = fa_light_texel(param_26).xyz;\n                vec3 _1597 = vec3(dot(_1570, _1584), dot(_1570, _1588), dot(_1570, cross(_1584, _1588)));\n                vec3 param_27 = _1597;\n                int _1601 = fa_cube_face(param_27);\n                int param_28 = _1601;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1628 = vec2(dot(_1597, cross(param_29, param_30)), dot(_1597, param_30)) / vec2(max(dot(_1597, param_29), 9.9999997473787516355514526367188e-05));\n                int _1632 = _1601 / 3;\n                vec2 param_31 = _1562.xy + (vec2(float(_1601 - (_1632 * 3)), float(_1632)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1628.x), 0.5 - (0.5 * _1628.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1257 + 7;\n            vec4 _1662 = fa_light_texel(param_33);\n            if (_1662.z > 0.5)\n            {\n                int param_34 = _1257 + 2;\n                int param_35 = _1257 + 4;\n                int param_36 = _1257 + 5;\n                vec2 param_37 = _1662.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1261 && _1514)\n            {\n                int param_42 = _1257 + 6;\n                vec4 _1709 = fa_light_texel(param_42);\n                int param_43 = _1257 + 7;\n                vec4 _1714 = fa_light_texel(param_43);\n                bool _1717 = _1709.z > 0.5;\n                bool _1724;\n                if (!_1717)\n                {\n                    _1724 = _1714.z > 0.5;\n                }\n                else\n                {\n                    _1724 = _1717;\n                }\n                if (_1724)\n                {\n                    int param_44 = _1257 + 2;\n                    vec4 _1731 = fa_light_texel(param_44);\n                    vec3 _1735 = normalize(_1731.xyz);\n                    int param_45 = _1257 + 4;\n                    vec4 _1740 = fa_light_texel(param_45);\n                    int param_46 = _1257 + 5;\n                    vec4 _1745 = fa_light_texel(param_46);\n                    if (_1717)\n                    {\n                        vec3 _1753 = -to_light;\n                        float _1760 = _1731.w;\n                        float _1776 = 0.5 / max(dot(_1753, _1735) * (sqrt(max(1.0 - (_1760 * _1760), 0.0)) / max(_1760, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1709.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1753, _1740.xyz) * _1776), 0.5 - (dot(_1753, _1745.xyz) * _1776));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1714.z > 0.5)\n                    {\n                        vec2 param_49 = _1714.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1735;\n                        vec3 param_52 = _1740.xyz;\n                        vec3 param_53 = _1745.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _14386 = _1270.xyz * atten;\n    if (_1261)\n    {\n        _14386 *= fa_light_tint;\n    }\n    int _1845;\n    if (_1286)\n    {\n        _1845 = 0;\n    }\n    else\n    {\n        _1845 = ((_1273 > 1.5) && (_1273 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _14386, atten, 1.0, dist, _1845);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2589;\n    if (i == 0)\n    {\n        _2589 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2607;\n        if (i == 1)\n        {\n            _2607 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2615;\n            if (i == 2)\n            {\n                _2615 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2615 = fa_shadows[24].w;\n            }\n            _2607 = _2615;\n        }\n        _2589 = _2607;\n    }\n    return _2589;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3058 = fa_vsm_texel(param);\n    int _3061 = entry & 3;\n    float _3064;\n    if (_3061 == 0)\n    {\n        _3064 = _3058.x;\n    }\n    else\n    {\n        float _3072;\n        if (_3061 == 1)\n        {\n            _3072 = _3058.y;\n        }\n        else\n        {\n            float _3080;\n            if (_3061 == 2)\n            {\n                _3080 = _3058.z;\n            }\n            else\n            {\n                _3080 = _3058.w;\n            }\n            _3072 = _3080;\n        }\n        _3064 = _3072;\n    }\n    return _3064;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3107 = 0.125 * exp2(float(level));\n    float _3113 = exp2(float(got - level));\n    float _3136 = _3107 * _3113;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3107)) + vec2(0.5))) / vec2(_3113)) * _3136), _3136, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3155 = 0.125 * exp2(float(level));\n    vec2 _3164 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3155));\n    float _3166 = _3164.x;\n    bool _3167 = _3166 < 0.0;\n    bool _3174;\n    if (!_3167)\n    {\n        _3174 = _3164.y < 0.0;\n    }\n    else\n    {\n        _3174 = _3167;\n    }\n    bool _3181;\n    if (!_3174)\n    {\n        _3181 = _3166 >= 64.0;\n    }\n    else\n    {\n        _3181 = _3174;\n    }\n    bool _3188;\n    if (!_3181)\n    {\n        _3188 = _3164.y >= 64.0;\n    }\n    else\n    {\n        _3188 = _3181;\n    }\n    if (_3188)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3204 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3164)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3204.y * 64) + _3204.x;\n    float _3216 = fa_vsm_entry(param, param_1);\n    if (_3216 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3228 = (int(_3216 + 0.5) >> 14) & 15;\n    if (_3228 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3228;\n        vec2 param_4 = _3164;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3216);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3164 * _3155), _3155, _3216);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3265 = int(found.w + 0.5);\n    int _3273 = (_3265 & 16383) - 1;\n    int _3279 = int(fa_shadows[44].w + 0.5);\n    float _3283 = found.z * 0.0078125;\n    float _3288;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3288 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3288 = found.z * 0.01171875;\n    }\n    float _3301 = _3288 * b.z;\n    int _3327 = _3273 / _3279;\n    vec2 _3338 = vec2(float(_3273 - (_3327 * _3279)), float(_3327)) * 136.0;\n    uv = ((_3338 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3301)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3338 + vec2(0.5)) / fa_shadows[46].xy, (_3338 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3372 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3377;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3377 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3377 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3301)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3377 * (1.0 + (0.5 * b.w))) / _3372), _3283, _3372, ((_3283 * min(b.w, 3.0)) * 0.5) / _3372);\n    fa_vsm_fresh = float(_3265 >> 18);\n    return (_3265 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2905 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2910 = clamp(dot(n, l), 0.0, 1.0);\n    float _2916 = sqrt(1.0 - (_2910 * _2910));\n    float _2924 = min(_2916 / max(_2910, 0.20000000298023223876953125), 4.0);\n    float _2929;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2929 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2929 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2954 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2929 * _2916)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2954.xy;\n    z = vec4(0.0);\n    float _2962 = _2954.x;\n    bool _2965 = _2962 < rect.x;\n    bool _2974;\n    if (!_2965)\n    {\n        _2974 = _2962 > rect.z;\n    }\n    else\n    {\n        _2974 = _2965;\n    }\n    bool _2983;\n    if (!_2974)\n    {\n        _2983 = _2954.y < rect.y;\n    }\n    else\n    {\n        _2983 = _2974;\n    }\n    bool _2992;\n    if (!_2983)\n    {\n        _2992 = _2954.y > rect.w;\n    }\n    else\n    {\n        _2992 = _2983;\n    }\n    bool _2999;\n    if (!_2992)\n    {\n        _2999 = _2954.z > 1.0;\n    }\n    else\n    {\n        _2999 = _2992;\n    }\n    if (_2999)\n    {\n        return false;\n    }\n    float _3008;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3008 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3008 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2954.z - ((_3008 * (1.0 + (0.5 * _2924))) / _2905), fa_shadows[ci * 1 + 20].x, _2905, ((fa_shadows[ci * 1 + 20].x * min(_2924, 3.0)) * 0.5) / _2905);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2648 = fa_shadow_depth(param, param_1);\n    float _2652;\n    if (conv.x < 0.5)\n    {\n        _2652 = _2648;\n    }\n    else\n    {\n        _2652 = (conv.y * conv.z) / (conv.z - (_2648 * (conv.z - conv.y)));\n    }\n    return _2652;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2550;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2550 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2550 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2550, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2698 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2704 = vec2(cos(_2698), sin(_2698));\n    vec2 dir = _2704;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2713;\n        if (k < 0.0)\n        {\n            _2713 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2713 = k;\n        }\n        float _2736 = clamp((_2713 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2754 = sqrt((float(i) + 0.5) * 0.0625) * _2736;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2754));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2768 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2768 < (zr - (_2754 * plane)))\n            {\n                sum += _2768;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2796 = sum / cnt;\n        float _2806;\n        if (k < 0.0)\n        {\n            _2806 = (-k) / max(_2796, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2806 = k;\n        }\n        fa_shadow_want = ((max(zr - _2796, 0.0) * unit) * _2806) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2704;\n    }\n    float lit = 0.0;\n    int _2840 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2840; i_1++)\n    {\n        float _2859 = sqrt((float(i_1) + 0.5) / float(_2840)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2859));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2859 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2840);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4361 = int(fa_shadows[25].x + 0.5);\n    if (_4361 < 1)\n    {\n        return 1.0;\n    }\n    bool _4370 = fa_shadows[29].y > 0.5;\n    float _4380 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4383;\n    if (_4370)\n    {\n        _4383 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4361 - 1;\n        _4383 = fa_shadow_split_at(param);\n    }\n    if (_4380 > _4383)\n    {\n        return 1.0;\n    }\n    int _4405 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4370)\n    {\n        int _4422 = int(fa_shadows[45].w + 0.5);\n        float _4437 = log2(max(((fa_shadows[45].x * _4380) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4442 = clamp(int(floor(_4437)), 0, _4422);\n        own = _4442;\n        if (((fa_shadows[25].y > 0.0) && (_4437 > 0.0)) && (_4442 < _4422))\n        {\n            t = clamp((fract(_4437) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4467 = (_4405 == 2) && (own < _4422);\n        wide = _4467;\n        int _4469;\n        if (_4467)\n        {\n            _4469 = min((own + 2), _4422);\n        }\n        else\n        {\n            _4469 = own;\n        }\n        m = _4469;\n        end = _4422 + 1;\n        tries = _4422 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4485 = _4361 > 1;\n        bool _4492;\n        if (_4485)\n        {\n            _4492 = _4380 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4492 = _4485;\n        }\n        if (_4492)\n        {\n            m = 1;\n        }\n        bool _4496 = _4361 > 2;\n        bool _4503;\n        if (_4496)\n        {\n            _4503 = _4380 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4503 = _4496;\n        }\n        if (_4503)\n        {\n            m = 2;\n        }\n        bool _4507 = _4361 > 3;\n        bool _4514;\n        if (_4507)\n        {\n            _4514 = _4380 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4514 = _4507;\n        }\n        if (_4514)\n        {\n            m = 3;\n        }\n        int _4518 = min(_4361, 4);\n        end = _4518;\n        tries = _4518;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4370)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4554 = clamp(dot(n, l), 0.0, 1.0);\n        float _4560 = sqrt(1.0 - (_4554 * _4554));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4560, min(_4560 / max(_4554, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4653;\n    int _4724;\n    float _4752;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4370)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4607 = fa_vsm_page_at(param_1, param_2);\n            float _4609 = _4607.w;\n            bool _4610 = _4609 >= 0.0;\n            has = _4610;\n            none = (_4609 > (-1.5)) && (!_4610);\n            if (_4610)\n            {\n                vec4 param_3 = _4607;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4630 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4630;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4646 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4646;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4653 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4653 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4405;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4653;\n            float _4695 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4695;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4724 = end;\n            }\n            else\n            {\n                _4724 = m + 1;\n            }\n            m = _4724;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4370)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4752 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4752 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4771 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4752, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4380 - (fa_shadow_split_at(param_29) - _4771)) / _4771, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4370)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4370)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4820 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4380 - (fa_shadows[24].x - _4820)) / _4820, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4841;\n        if ((found + 1) < _4361)\n        {\n            _4841 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4841 = 1.0;\n        }\n        s = mix(s, _4841, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _5013 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5019;\n    if (_5013)\n    {\n        _5019 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5019 = _5013;\n    }\n    if (_5019)\n    {\n        float _5033 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5041 = vec4(fa_world_pos, 1.0);\n        float _5047 = dot(fa_mesh_fs_params[28], _5041);\n        if (_5047 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5066 = vec2(dot(fa_mesh_fs_params[26], _5041), dot(fa_mesh_fs_params[27], _5041)) / vec2(_5047);\n            float _5071 = (_5066.x * 0.5) + 0.5;\n            float _5075;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5075 = (_5066.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5075 = 0.5 - (_5066.y * 0.5);\n            }\n            bool _5091 = _5071 >= 0.0;\n            bool _5097;\n            if (_5091)\n            {\n                _5097 = _5071 < 1.0;\n            }\n            else\n            {\n                _5097 = _5091;\n            }\n            bool _5103;\n            if (_5097)\n            {\n                _5103 = _5075 >= 0.0;\n            }\n            else\n            {\n                _5103 = _5097;\n            }\n            bool _5109;\n            if (_5103)\n            {\n                _5109 = _5075 < 1.0;\n            }\n            else\n            {\n                _5109 = _5103;\n            }\n            if (_5109)\n            {\n                vec4 _5134 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5071, _5075) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5137 = _5134.w > 0.5;\n                bool _5153;\n                if (_5137)\n                {\n                    _5153 = abs(_5033 - _5134.x) <= (((0.00200000009499490261077880859375 * _5033) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5153 = _5137;\n                }\n                if (_5153)\n                {\n                    rt_hit = true;\n                    rt_vis = _5134.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5160 = !rt_hit;\n    bool _5167;\n    if (!_5160)\n    {\n        _5167 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5167 = _5160;\n    }\n    if (_5167)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5176 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5176;\n    }\n    if (rt_hit)\n    {\n        float _5183;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5183 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5183 = rt_vis;\n        }\n        return _5183;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5206 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5209 = _5206.w > 0.5;\n    bool _5219;\n    if (_5209)\n    {\n        _5219 = abs(d - _5206.x) <= tol;\n    }\n    else\n    {\n        _5219 = _5209;\n    }\n    if (_5219)\n    {\n        best = min(best, mod(floor(_5206.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3436 = int(face.y + 0.5);\n    int _3447 = 32 >> _3436;\n    int _3450 = 32 >> ((want < _3436) ? _3436 : want);\n    int n = _3450;\n    vec2 _3462 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3474 = ivec2(clamp(floor(_3462 * float(_3450)), vec2(0.0), vec2(float(_3450 - 1))));\n    ivec2 page = _3474;\n    int _3492 = (((((_3447 * _3447) - (_3450 * _3450)) * 4) / 3) + (_3474.y * _3450)) + _3474.x;\n    int param = int(face.x + 0.5) + (_3492 >> 2);\n    vec4 _3502 = fa_light_texel(param);\n    int _3505 = _3492 & 3;\n    float _3509;\n    if (_3505 == 0)\n    {\n        _3509 = _3502.x;\n    }\n    else\n    {\n        float _3517;\n        if (_3505 == 1)\n        {\n            _3517 = _3502.y;\n        }\n        else\n        {\n            float _3525;\n            if (_3505 == 2)\n            {\n                _3525 = _3502.z;\n            }\n            else\n            {\n                _3525 = _3502.w;\n            }\n            _3517 = _3525;\n        }\n        _3509 = _3517;\n    }\n    if (_3509 < 0.5)\n    {\n        return -1;\n    }\n    int _3544 = int(_3509 + 0.5);\n    int _3548 = (_3544 >> 14) & 15;\n    int _3550 = 32 >> _3548;\n    n = _3550;\n    float _3553 = float(_3550);\n    page = ivec2(clamp(floor(_3462 * _3553), vec2(0.0), vec2(float(_3550 - 1))));\n    int _3565 = (_3544 & 16383) - 1;\n    int _3570 = int(fa_shadows[44].w + 0.5);\n    float _3581 = ((2.0 * face.z) * q.z) / (_3553 * 128.0);\n    float _3586;\n    if (biases.y > 0.0)\n    {\n        _3586 = biases.y;\n    }\n    else\n    {\n        _3586 = 1.5 * _3581;\n    }\n    vec3 _3600 = q + (dq * _3586);\n    float _3608 = _3600.z;\n    int _3628 = _3565 / _3570;\n    vec2 _3638 = vec2(float(_3565 - (_3628 * _3570)), float(_3628)) * 136.0;\n    uv = ((_3638 + vec2(4.0)) + clamp(((((_3600.xy / vec2((2.0 * face.z) * max(_3608, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3638 + vec2(0.5)) / fa_shadows[46].xy, (_3638 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3668;\n    if (biases.x > 0.0)\n    {\n        _3668 = biases.x;\n    }\n    else\n    {\n        _3668 = 1.5 * _3581;\n    }\n    z = vec4(_3608 - (_3668 * (1.0 + (0.5 * biases.z))), _3581, (_3581 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3544 >> 18);\n    return _3548;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3702 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3709;\n    if (!_3702)\n    {\n        _3709 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3709 = _3702;\n    }\n    if (_3709)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3722 = fa_light_texel(param);\n    float _3723 = _3722.x;\n    if (_3723 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3732 = int(_3723 + 0.5);\n    int param_1 = _3732;\n    vec4 _3736 = fa_light_texel(param_1);\n    int param_2 = _3732 + 1;\n    vec4 _3741 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3744 = _3736.y;\n    if (_3744 > 0.0)\n    {\n        float _3761 = 1.0 - smoothstep(0.75 * _3744, _3744, length(world - fa_shadows[27].xyz));\n        fade = _3761;\n        if (_3761 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3769 = _3736.x;\n    bool _3770 = _3769 > 2.5;\n    int face = 0;\n    bool _3774 = _3769 > 3.5;\n    bool _3786;\n    if (!_3774)\n    {\n        bool _3779 = !_3770;\n        bool _3785;\n        if (_3779)\n        {\n            _3785 = _3769 > 1.5;\n        }\n        else\n        {\n            _3785 = _3779;\n        }\n        _3786 = _3785;\n    }\n    else\n    {\n        _3786 = _3774;\n    }\n    if (_3786)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3800 = clamp(dot(n, l), 0.0, 1.0);\n    float _3806 = sqrt(1.0 - (_3800 * _3800));\n    int _3811 = int(_3736.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3770)\n    {\n        int param_4 = _3732 + 2;\n        vec4 _3830 = fa_light_texel(param_4);\n        int param_5 = (_3732 + 3) + face;\n        vec4 _3837 = fa_light_texel(param_5);\n        if (_3837.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3848 = world - lpos;\n        vec3 axis;\n        if (_3774)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3848;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3806;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3732 + 4;\n            vec3 _3878 = fa_light_texel(param_12).xyz;\n            int param_13 = _3732 + 5;\n            vec3 _3884 = fa_light_texel(param_13).xyz;\n            int param_14 = _3732 + 6;\n            vec3 _3890 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3848, _3878), dot(_3848, _3884), dot(_3848, _3890));\n            vec3 _3910 = vec3(dot(n, _3878), dot(n, _3884), dot(n, _3890));\n            axis = _3910;\n            dq = _3910 * _3806;\n        }\n        planes = _3830.xy;\n        bool _3920 = q.z < _3830.x;\n        bool _3929;\n        if (!_3920)\n        {\n            _3929 = q.z > planes.y;\n        }\n        else\n        {\n            _3929 = _3920;\n        }\n        bool _3942;\n        if (!_3929)\n        {\n            _3942 = abs(q.x) > (_3830.w * q.z);\n        }\n        else\n        {\n            _3942 = _3929;\n        }\n        bool _3955;\n        if (!_3942)\n        {\n            _3955 = abs(q.y) > (_3830.w * q.z);\n        }\n        else\n        {\n            _3955 = _3942;\n        }\n        if (_3955)\n        {\n            return 1.0;\n        }\n        float _3962 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3741.xy, min(sqrt(1.0 - (_3962 * _3962)) / max(abs(dot(n, _3848)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3837.xy, _3830.w, 0.0);\n        int _4035 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3830.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3741.z)), int(_3837.z + 0.5), 5);\n        own = _4035;\n        bool _4040 = (_3811 == 2) && (_4035 < 5);\n        wide = _4040;\n        tries = _4040 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4049 = (_3732 + 2) + (face * 6);\n        int param_15 = _4049;\n        int param_16 = _4049 + 1;\n        int param_17 = _4049 + 3;\n        vec4 _4063 = fa_light_texel(param_17);\n        int param_18 = _4049 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4049 + 5;\n        vec4 _4072 = fa_light_texel(param_19);\n        float _4084 = _4072.x * max(dot(_4063, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4101 = clamp(dot(n, _4063.xyz), -1.0, 1.0);\n        float _4120 = min(sqrt(1.0 - (_4101 * _4101)) / max(abs(dot(n, world - lpos)) / max(dot(_4063, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4123 = _3741.y;\n        float _4125;\n        if (_4123 > 0.0)\n        {\n            _4125 = _4123;\n        }\n        else\n        {\n            _4125 = 1.5 * _4084;\n        }\n        vec4 _4145 = vec4(world + (n * (_4125 * _3806)), 1.0);\n        float _4149 = dot(_4063, _4145);\n        if (_4149 < _4072.y)\n        {\n            return 1.0;\n        }\n        vec2 _4166 = vec2(dot(fa_light_texel(param_15), _4145), dot(fa_light_texel(param_16), _4145)) / vec2(_4149);\n        uv = _4166;\n        bool _4171 = _4166.x < rect.x;\n        bool _4180;\n        if (!_4171)\n        {\n            _4180 = uv.x > rect.z;\n        }\n        else\n        {\n            _4180 = _4171;\n        }\n        bool _4189;\n        if (!_4180)\n        {\n            _4189 = uv.y < rect.y;\n        }\n        else\n        {\n            _4189 = _4180;\n        }\n        bool _4198;\n        if (!_4189)\n        {\n            _4198 = uv.y > rect.w;\n        }\n        else\n        {\n            _4198 = _4189;\n        }\n        if (_4198)\n        {\n            return 1.0;\n        }\n        float _4204 = _3741.x;\n        float _4206;\n        if (_4204 > 0.0)\n        {\n            _4206 = _4204;\n        }\n        else\n        {\n            _4206 = 1.5 * _4084;\n        }\n        z = vec4(_4149 - (_4206 * (1.0 + (0.5 * _4120))), _4084, (_4084 * min(_4120, 3.0)) * 0.5, 0.0);\n        planes = _4072.yz;\n    }\n    float s = -1.0;\n    int _4246;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4278;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3770)\n        {\n            if (wide)\n            {\n                _4246 = min((own + 2), 5);\n            }\n            else\n            {\n                _4246 = own;\n            }\n            int param_20 = _4246;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4267 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4267;\n            if (_4267 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4278 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4278 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3811;\n        float param_37 = _3736.w;\n        float param_38 = _4278;\n        float _4321 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4321 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4321;\n        if (_3770)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4341;\n    if (s < 0.0)\n    {\n        _4341 = 1.0;\n    }\n    else\n    {\n        _4341 = mix(1.0, s, fade);\n    }\n    return _4341;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5239 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5245;\n    if (_5239)\n    {\n        _5245 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5245 = _5239;\n    }\n    bool _5251;\n    if (_5245)\n    {\n        _5251 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5251 = _5245;\n    }\n    if (_5251)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5263 = fa_light_texel(param);\n        float _5264 = _5263.z;\n        if (_5264 > 0.5)\n        {\n            traced = true;\n            float _5277 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5283 = ((0.00200000009499490261077880859375 * _5277) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5289 = vec4(world, 1.0);\n            float _5294 = dot(fa_mesh_fs_params[28], _5289);\n            if (_5294 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5311 = vec2(dot(fa_mesh_fs_params[26], _5289), dot(fa_mesh_fs_params[27], _5289)) / vec2(_5294);\n                float _5316 = (_5311.x * 0.5) + 0.5;\n                float _5320;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5320 = (_5311.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5320 = 0.5 - (_5311.y * 0.5);\n                }\n                bool _5336 = _5316 >= 0.0;\n                bool _5342;\n                if (_5336)\n                {\n                    _5342 = _5316 < 1.0;\n                }\n                else\n                {\n                    _5342 = _5336;\n                }\n                bool _5348;\n                if (_5342)\n                {\n                    _5348 = _5320 >= 0.0;\n                }\n                else\n                {\n                    _5348 = _5342;\n                }\n                bool _5354;\n                if (_5348)\n                {\n                    _5354 = _5320 < 1.0;\n                }\n                else\n                {\n                    _5354 = _5348;\n                }\n                if (_5354)\n                {\n                    ivec2 _5361 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5372 = clamp(ivec2(vec2(_5316, _5320) * fa_mesh_fs_params[24].zw), ivec2(0), _5361 - ivec2(1));\n                    float _5376;\n                    if (_5264 < 1.5)\n                    {\n                        _5376 = 1.0;\n                    }\n                    else\n                    {\n                        _5376 = (_5264 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5391 = texelFetch(fa_screen_tex_fa_shadow_smp, _5372, 0);\n                    bool _5394 = _5391.w > 0.5;\n                    bool _5404;\n                    if (_5394)\n                    {\n                        _5404 = abs(_5277 - _5391.x) <= _5283;\n                    }\n                    else\n                    {\n                        _5404 = _5394;\n                    }\n                    if (_5404)\n                    {\n                        best = mod(floor(_5391.z / _5376), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5372 + ivec2(-1);\n                        ivec2 param_2 = _5361;\n                        float param_3 = _5277;\n                        float param_4 = _5283;\n                        float param_5 = _5376;\n                        float param_6 = best;\n                        float _5429 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5429;\n                        ivec2 param_7 = _5372 + ivec2(0, -1);\n                        ivec2 param_8 = _5361;\n                        float param_9 = _5277;\n                        float param_10 = _5283;\n                        float param_11 = _5376;\n                        float param_12 = _5429;\n                        float _5444 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5444;\n                        ivec2 param_13 = _5372 + ivec2(1, -1);\n                        ivec2 param_14 = _5361;\n                        float param_15 = _5277;\n                        float param_16 = _5283;\n                        float param_17 = _5376;\n                        float param_18 = _5444;\n                        float _5459 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5459;\n                        ivec2 param_19 = _5372 + ivec2(-1, 0);\n                        ivec2 param_20 = _5361;\n                        float param_21 = _5277;\n                        float param_22 = _5283;\n                        float param_23 = _5376;\n                        float param_24 = _5459;\n                        float _5474 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5474;\n                        ivec2 param_25 = _5372 + ivec2(1, 0);\n                        ivec2 param_26 = _5361;\n                        float param_27 = _5277;\n                        float param_28 = _5283;\n                        float param_29 = _5376;\n                        float param_30 = _5474;\n                        float _5489 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5489;\n                        ivec2 param_31 = _5372 + ivec2(-1, 1);\n                        ivec2 param_32 = _5361;\n                        float param_33 = _5277;\n                        float param_34 = _5283;\n                        float param_35 = _5376;\n                        float param_36 = _5489;\n                        float _5504 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5504;\n                        ivec2 param_37 = _5372 + ivec2(0, 1);\n                        ivec2 param_38 = _5361;\n                        float param_39 = _5277;\n                        float param_40 = _5283;\n                        float param_41 = _5376;\n                        float param_42 = _5504;\n                        float _5519 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5519;\n                        ivec2 param_43 = _5372 + ivec2(1);\n                        ivec2 param_44 = _5361;\n                        float param_45 = _5277;\n                        float param_46 = _5283;\n                        float param_47 = _5376;\n                        float param_48 = _5519;\n                        float _5534 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5534;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5537 = !traced;\n    bool _5544;\n    if (!_5537)\n    {\n        _5544 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5544 = _5537;\n    }\n    if (_5544)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5557 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5557;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7689 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7696;\n    if (!_7689)\n    {\n        _7696 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7696 = _7689;\n    }\n    if (_7696)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7709 = fa_light_texel(param);\n    float _7710 = _7709.y;\n    float len = _7710;\n    if (_7710 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7720 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7728;\n    if (_7720)\n    {\n        _7728 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7728 = _7720;\n    }\n    vec4 _7729;\n    if (_7728)\n    {\n        _7729 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7729 = fa_mesh_fs_params[0];\n    }\n    float _7740 = length(world - _7729.xyz);\n    float _7749 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7740);\n    if (_7749 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7755 = len;\n    float _7758 = min(_7755, 0.89999997615814208984375 * dist);\n    len = _7758;\n    float _7763 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7740);\n    float _7768 = _7763 + (0.5 * _7758);\n    vec3 _7774 = world + (gn * _7763);\n    float _7776 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7837;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7791 = (float(k) + _7776) * 0.083333335816860198974609375;\n        vec3 _7799 = _7774 + (l * (_7791 * len));\n        vec4 _7805 = vec4(_7799, 1.0);\n        float _7810 = dot(fa_mesh_fs_params[28], _7805);\n        if (_7810 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7828 = vec2(dot(fa_mesh_fs_params[26], _7805), dot(fa_mesh_fs_params[27], _7805)) / vec2(_7810);\n        float _7832 = _7828.x * 0.5;\n        float _7833 = _7832 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7837 = (_7828.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7837 = 0.5 - (_7828.y * 0.5);\n        }\n        bool _7853 = _7833 < 0.0;\n        bool _7860;\n        if (!_7853)\n        {\n            _7860 = _7833 >= 1.0;\n        }\n        else\n        {\n            _7860 = _7853;\n        }\n        bool _7867;\n        if (!_7860)\n        {\n            _7867 = _7837 < 0.0;\n        }\n        else\n        {\n            _7867 = _7860;\n        }\n        bool _7874;\n        if (!_7867)\n        {\n            _7874 = _7837 >= 1.0;\n        }\n        else\n        {\n            _7874 = _7867;\n        }\n        if (_7874)\n        {\n            break;\n        }\n        vec4 _7898 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7833, _7837) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7898.w < 0.5)\n        {\n            continue;\n        }\n        float _7916 = (dot(fa_mesh_fs_params[29].xyz, _7799) + fa_mesh_fs_params[29].w) - _7898.x;\n        if ((_7916 > _7763) && (_7916 < _7768))\n        {\n            occ = max(occ, (1.0 - (_7791 * _7791)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7833, 0.5 - _7832), min(_7837, 1.0 - _7837))));\n        }\n    }\n    return 1.0 - (occ * _7749);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8577 = fa_baked_keep(param);\n    if (_8577 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8603 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _14469 = _8603.color;\n    float _14470 = _8603.attenuation;\n    float _14471 = _8603.shadow;\n    bool _8607 = shadow_always || fa_light_is_area;\n    bool _8614;\n    if (!_8607)\n    {\n        _8614 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8614 = _8607;\n    }\n    bool _8623;\n    if (!_8614)\n    {\n        _8623 = dot(seen, _8603.direction) > 0.0;\n    }\n    else\n    {\n        _8623 = _8614;\n    }\n    bool _8632;\n    if (!_8623)\n    {\n        _8632 = dot(coat, _8603.direction) > 0.0;\n    }\n    else\n    {\n        _8632 = _8623;\n    }\n    bool _8639;\n    if (_8632)\n    {\n        _8639 = _8603.type == 0;\n    }\n    else\n    {\n        _8639 = _8632;\n    }\n    if (_8639 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8603.direction;\n        float _8650 = fa_shadow_factor(param_5, param_6);\n        _14471 = _8650;\n        _14469 *= _8650;\n    }\n    else\n    {\n        bool _8665;\n        if (_8632)\n        {\n            _8665 = _8603.type != 0;\n        }\n        else\n        {\n            _8665 = _8632;\n        }\n        bool _8671;\n        if (_8665)\n        {\n            _8671 = _14470 > 0.0;\n        }\n        else\n        {\n            _8671 = _8665;\n        }\n        if (_8671)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8603.direction;\n            float _8690 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _14471 = _8690;\n            _14469 *= _8690;\n        }\n    }\n    bool _8704;\n    if (_8632)\n    {\n        _8704 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8704 = _8632;\n    }\n    bool _8710;\n    if (_8704)\n    {\n        _8710 = _14470 > 0.0;\n    }\n    else\n    {\n        _8710 = _8704;\n    }\n    if (_8710)\n    {\n        float _8717;\n        if (_8603.type == 0)\n        {\n            _8717 = 1000000000.0;\n        }\n        else\n        {\n            _8717 = _8603._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8603.direction;\n        float param_18 = _8717;\n        float _8735 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _14471 *= _8735;\n        _14469 *= _8735;\n    }\n    float _8748 = _14470;\n    float _8749 = _8748 * _8577;\n    _14470 = _8749;\n    vec3 _8753 = _14469;\n    vec3 _8754 = _8753 * _8577;\n    _14469 = _8754;\n    return LightSample(_8603.direction, _8754, _8749, _14471, _8603._distance, _8603.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8825 = v - (n * dot(v, n));\n    vec3 t = _8825;\n    float _8829 = dot(_8825, _8825);\n    float l2 = _8829;\n    if (_8829 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8839;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8839 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8839 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8839;\n        l2 = dot(_8839, _8839);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9226;\n    if ((j == 0) || (j == 7))\n    {\n        _9226 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9236;\n        if ((j == 3) || (j == 4))\n        {\n            _9236 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9236 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9226 = _9236;\n    }\n    float _9257;\n    if ((j == 1) || (j == 2))\n    {\n        _9257 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9266;\n        if ((j == 5) || (j == 6))\n        {\n            _9266 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9266 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9257 = _9266;\n    }\n    return (pc + (ex * _9226)) + (ey * _9257);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8874 = dot(a, a);\n    float _8878 = dot(b, b);\n    if ((_8874 < 1.0000000195414813782625560981111e-24) || (_8878 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8892 = a * inversesqrt(_8874);\n    vec3 _8897 = b * inversesqrt(_8878);\n    float _8901 = dot(_8892, _8897);\n    float _8904 = abs(_8901);\n    float g = (((((((((((0.0416471660137176513671875 * _8904) - 0.1924748718738555908203125) * _8904) + 0.4179156124591827392578125) * _8904) - 0.616057217121124267578125) * _8904) + 0.777722418308258056640625) * _8904) - 0.999542415142059326171875) * _8904) + 1.570791721343994140625;\n    if (_8901 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8901 * _8901), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8892, _8897) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8961 = a.z > 0.0;\n    bool _8965 = b.z > 0.0;\n    if (_8961 && _8965)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8961 != _8965)\n        {\n            vec3 _9000 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9000.z = 0.0;\n            if (_8961)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9000;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9000;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9000;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9000;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9049 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9075 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9101 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9127 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9049;\n    vec3 param_1 = _9075;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9075;\n    vec3 param_7 = _9101;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9101;\n    vec3 param_13 = _9127;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9127;\n    vec3 param_19 = _9049;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9295 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9313;\n    for (int k = 0; k < (2 * _9295); k++)\n    {\n        bool _9310 = k >= _9295;\n        if (_9310)\n        {\n            _9313 = k - _9295;\n        }\n        else\n        {\n            _9313 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9295 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9359 = 2 * _9313;\n            int param_4 = _9359 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9359 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9359 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9396 = bvec4(_9310);\n        vec4 param_16 = vec4(_9396.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9396.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9396.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9396.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9407 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9310)\n        {\n            vec2 _14793 = sum;\n            _14793.y = _14793.y + _9407;\n            sum = _14793;\n        }\n        else\n        {\n            vec2 _14796 = sum;\n            _14796.x = _14796.x + _9407;\n            sum = _14796;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9431 = fa_light_base(param);\n    int param_1 = _9431;\n    int param_2 = _9431 + 1;\n    int param_3 = _9431 + 2;\n    int param_4 = _9431 + 4;\n    vec4 _9453 = fa_light_texel(param_4);\n    int param_5 = _9431 + 5;\n    vec4 _9458 = fa_light_texel(param_5);\n    int param_6 = _9431 + 6;\n    vec4 _9463 = fa_light_texel(param_6);\n    float _9464 = _9463.w;\n    vec3 _9469 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9471 = _9464 < 1.5;\n    bool _9478;\n    if (_9471)\n    {\n        _9478 = dot(normalize(fa_light_texel(param_3).xyz), _9469) >= 0.0;\n    }\n    else\n    {\n        _9478 = _9471;\n    }\n    if (_9478)\n    {\n        return vec3(0.0);\n    }\n    bool _9487 = (_9464 > 0.5) && _9471;\n    float _9491 = _9487 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9494 = _9453.xyz;\n    float _9496 = _9453.w;\n    vec3 _9502 = _9458.xyz;\n    float _9504 = _9458.w;\n    vec3 up = _9502 * (_9504 * _9491);\n    float _9510;\n    if (_9487)\n    {\n        _9510 = (3.1415927410125732421875 * _9496) * _9496;\n    }\n    else\n    {\n        _9510 = (4.0 * _9496) * _9504;\n    }\n    if (_9464 > 1.5)\n    {\n        vec3 _9536 = cross(_9494, -_9469);\n        vec3 perp = _9536;\n        float _9540 = dot(_9536, _9536);\n        vec3 _9543;\n        if (_9540 > 1.0000000133514319600180897396058e-10)\n        {\n            _9543 = perp * inversesqrt(_9540);\n        }\n        else\n        {\n            _9543 = _9502;\n        }\n        perp = _9543;\n        up = _9543 * _9504;\n    }\n    float _9564 = max(_9510, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9574 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9574;\n    vec3 param_10 = n;\n    vec3 param_11 = _9469;\n    vec3 param_12 = _9574;\n    vec3 param_13 = n;\n    vec3 param_14 = _9494 * (_9496 * _9491);\n    vec3 param_15 = _9574;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9605 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9605;\n    vec2 param_21 = _9605 + vec2(64.0, 0.0);\n    vec4 _9615 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9464;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9627 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9627.x) + (((f0 * _9615.x) + ((vec3(f90) - f0) * _9615.y)) * _9627.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9469, _9469)) + _9564) / _9564) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7300 = 1.0 / alpha;\n    return ((2.0 + _7300) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7300)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7335 = max(dot(L.nc, l), 0.0);\n    float _7341 = max(dot(L.nc, h), 0.0);\n    float _7350 = ((_7341 * _7341) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7350) * _7350)) * (0.5 / max(mix((2.0 * _7335) * L.coat_ndv, _7335 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7335)) * _7335;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9664;\n    if (L.sheen_on)\n    {\n        _9664 = L.sheen_scale;\n    }\n    else\n    {\n        _9664 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9664);\n    vec3 _9677 = normalize(l + v);\n    int param = li;\n    vec3 _9688 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9697 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9677), 0.0);\n        float param_3 = _9697;\n        float param_4 = ndv;\n        result += ((L.sheen * _9688) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9697)) * _9697) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9677;\n        float param_8 = max(dot(v, _9677), 0.0);\n        result += (_9688 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7203 = tdh / at;\n    float _7207 = bdh / ab;\n    float _7219 = ((_7203 * _7203) + (_7207 * _7207)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7219) * _7219);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7403 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7407 = max(_7403 * 0.25, 1.0);\n    float _7429 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7433 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7429) * pow(sqrt(max(1.0 - (_7429 * _7429), 0.0)), _7403)) * (_7403 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7433) * pow(sqrt(max(1.0 - (_7433 * _7433), 0.0)), _7407)) * (_7407 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7480 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7493 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7559 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7559) * _7559);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7493 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7480);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7493;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7493 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7480, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7480));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6467 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6470 = _6467.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6470 * _6470, exp2((-9.27999973297119140625) * ndv)) * _6470) + _6467.y)) + _6467.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5902 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5909 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5916 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5922 = dot(bx.xyz, d);\n    float _5926 = dot(by.xyz, d);\n    float _5930 = dot(bz.xyz, d);\n    float _5936;\n    if (_5922 > 9.9999999747524270787835121154785e-07)\n    {\n        _5936 = (1.0 - _5902) / _5922;\n    }\n    else\n    {\n        float _5950;\n        if (_5922 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5950 = ((-1.0) - _5902) / _5922;\n        }\n        else\n        {\n            _5950 = 1000000015047466219876688855040.0;\n        }\n        _5936 = _5950;\n    }\n    float tx = _5936;\n    float _5967;\n    if (_5926 > 9.9999999747524270787835121154785e-07)\n    {\n        _5967 = (1.0 - _5909) / _5926;\n    }\n    else\n    {\n        float _5980;\n        if (_5926 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5980 = ((-1.0) - _5909) / _5926;\n        }\n        else\n        {\n            _5980 = 1000000015047466219876688855040.0;\n        }\n        _5967 = _5980;\n    }\n    float ty = _5967;\n    float _5996;\n    if (_5930 > 9.9999999747524270787835121154785e-07)\n    {\n        _5996 = (1.0 - _5916) / _5930;\n    }\n    else\n    {\n        float _6009;\n        if (_5930 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6009 = ((-1.0) - _5916) / _5930;\n        }\n        else\n        {\n            _6009 = 1000000015047466219876688855040.0;\n        }\n        _5996 = _6009;\n    }\n    float _6021 = tx;\n    float _6024 = (_6021 > 0.0) ? _6021 : 1000000015047466219876688855040.0;\n    tx = _6024;\n    float _6025 = ty;\n    float _6028 = (_6025 > 0.0) ? _6025 : 1000000015047466219876688855040.0;\n    ty = _6028;\n    float _6038 = min(_6024, min(_6028, (_5996 > 0.0) ? _5996 : 1000000015047466219876688855040.0));\n    if (_6038 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6054 = (fa_world_pos + (d * _6038)) - posw.xyz;\n    vec3 _6059;\n    if (dot(_6054, _6054) > 1.0000000133514319600180897396058e-10)\n    {\n        _6059 = normalize(_6054);\n    }\n    else\n    {\n        _6059 = d;\n    }\n    return _6059;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5735;\n    if (lv == 0)\n    {\n        _5735 = 0.0;\n    }\n    else\n    {\n        _5735 = res + 2.0;\n    }\n    float _5745;\n    if (lv == 0)\n    {\n        _5745 = 0.0;\n    }\n    else\n    {\n        _5745 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5735, _5745)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5791;\n    if (res > 64.5)\n    {\n        _5791 = 5.0;\n    }\n    else\n    {\n        _5791 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5806 = clamp(rough, 0.0, 1.0) * (_5791 - 1.0);\n    int _5813 = int(min(floor(_5806), _5791 - 2.0));\n    float _5818 = _5806 - float(_5813);\n    vec3 param = d;\n    vec2 _5822 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5813;\n    vec2 param_4 = _5822;\n    vec3 _5832 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5818 < 0.00200000009499490261077880859375)\n    {\n        return _5832;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5813 + 1;\n    vec2 param_8 = _5822;\n    return mix(_5832, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5818));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6085 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6089 = _6085 > 0.0005000000237487256526947021484375;\n    bool _6095;\n    if (_6089)\n    {\n        _6095 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6095 = _6089;\n    }\n    if (_6095)\n    {\n        float _6101 = rough * rough;\n        float _6130 = 0.60000002384185791015625 * _6101;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6101)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6130, 0.0500000007450580596923828125 + _6130, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6101 * 0.60000002384185791015625)) * _6085;\n    }\n    vec4 _6194;\n    vec4 _6215;\n    vec4 _6229;\n    vec4 _6243;\n    vec4 _6257;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6085;\n        bool _6184;\n        if (_6089)\n        {\n            _6184 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6184 = _6089;\n        }\n        bool run = _6184;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6194 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6194 = fa_mesh_fs_params[47];\n            }\n            origin = _6194.xy;\n            res = _6194.z;\n            wgt = _6194.w;\n            run = _6194.w > 0.0;\n            if (t == 1)\n            {\n                _6215 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6215 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6229 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6229 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6243 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6243 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6257 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6257 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6215;\n                vec4 param_2 = _6229;\n                vec4 param_3 = _6243;\n                vec4 param_4 = _6257;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7023 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7023, _7023) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7023), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7051;\n            if (L.aniso >= 0.0)\n            {\n                _7051 = L.b;\n            }\n            else\n            {\n                _7051 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7051, v), _7051), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7082 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7082.x) + (vec3(L.f90) * _7082.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7152 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7152.x) + _7152.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _12766 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_12766 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _12766);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8019 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8023 = fa_xm_origin(param_1);\n    vec2 _8029 = (uv * _8019) - vec2(0.5);\n    vec2 _8032 = fract(_8029);\n    vec2 _8035 = floor(_8029);\n    vec2 param_2 = _8019;\n    vec2 param_3 = _8023;\n    vec2 param_4 = _8035;\n    vec2 param_5 = _8019;\n    vec2 param_6 = _8023;\n    vec2 param_7 = _8035 + vec2(1.0, 0.0);\n    vec2 param_8 = _8019;\n    vec2 param_9 = _8023;\n    vec2 param_10 = _8035 + vec2(0.0, 1.0);\n    vec2 param_11 = _8019;\n    vec2 param_12 = _8023;\n    vec2 param_13 = _8035 + vec2(1.0);\n    vec3 _8077 = vec3(_8032.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8077), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8077), vec3(_8032.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8096 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8100 = clamp(lod, 0.0, _8096);\n    int _8104 = int(floor(_8100));\n    int param = _8104;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8114 = float(_8104);\n    float _8115 = _8100 - _8114;\n    bool _8117 = _8115 > 0.001000000047497451305389404296875;\n    bool _8124;\n    if (_8117)\n    {\n        _8124 = _8114 < _8096;\n    }\n    else\n    {\n        _8124 = _8117;\n    }\n    if (_8124)\n    {\n        int param_2 = _8104 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8115));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8150 = fa_env_brdf(param, param_1);\n    vec3 _8174 = ((vec3(1.0) - clamp((f0 * _8150.x) + (vec3(f90) * _8150.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8174;\n    float _8180 = max(s.thickness, 0.0);\n    bool _8185 = _8180 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8185)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8180);\n    }\n    bool _8210 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8216;\n    if (_8210)\n    {\n        _8216 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8216 = _8210;\n    }\n    bool _8223;\n    if (!_8216)\n    {\n        _8223 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8223 = _8216;\n    }\n    if (_8223)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8238 = vec4(fa_world_pos, 1.0);\n    float _8243 = dot(fa_mesh_fs_params[28], _8238);\n    vec2 uv0 = vec2(0.5);\n    if (_8243 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8261 = vec2(dot(fa_mesh_fs_params[26], _8238), dot(fa_mesh_fs_params[27], _8238)) / vec2(_8243);\n        float _8269;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8269 = (_8261.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8269 = 0.5 - (_8261.y * 0.5);\n        }\n        uv0 = vec2((_8261.x * 0.5) + 0.5, _8269);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8290 = fa_xm_size(param_2);\n        vec2 _8298 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8290);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8298), 0).w > 0.5)\n        {\n            int _8318 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8341 = abs(dx) > _8318;\n                    bool _8349;\n                    if (!_8341)\n                    {\n                        _8349 = abs(dy) > _8318;\n                    }\n                    else\n                    {\n                        _8349 = _8341;\n                    }\n                    if (_8349)\n                    {\n                        continue;\n                    }\n                    vec4 _8370 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8298 + vec2(float(dx), float(dy)), vec2(0.0), _8290 - vec2(1.0))), 0);\n                    if (_8370.w > 0.5)\n                    {\n                        acc += _8370.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8174 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8185)\n    {\n        vec4 _8418 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8180), 1.0);\n        float _8423 = dot(fa_mesh_fs_params[28], _8418);\n        uv = vec2(0.5);\n        if (_8423 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8440 = vec2(dot(fa_mesh_fs_params[26], _8418), dot(fa_mesh_fs_params[27], _8418)) / vec2(_8423);\n            float _8448;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8448 = (_8440.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8448 = 0.5 - (_8440.y * 0.5);\n            }\n            uv = vec2((_8440.x * 0.5) + 0.5, _8448);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4885 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4888;\n            if (_4885 == 0)\n            {\n                _4888 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4896;\n                if (_4885 == 1)\n                {\n                    _4896 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4904;\n                    if (_4885 == 2)\n                    {\n                        _4904 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4912;\n                        if (_4885 == 3)\n                        {\n                            _4912 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4922 = bvec3(_4885 == 4);\n                            _4912 = vec3(_4922.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4922.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4922.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4904 = _4912;\n                    }\n                    _4896 = _4904;\n                }\n                _4888 = _4896;\n            }\n            paint = mix(_4888, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4944 = int(fa_shadows[25].x + 0.5);\n    float _4954 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4957 = _4944 > 0;\n    bool _4966;\n    if (_4957)\n    {\n        int param = _4944 - 1;\n        _4966 = _4954 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4966 = _4957;\n    }\n    if (_4966)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4970 = _4944 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4954 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4981 = _4944 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4954 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4992 = _4944 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4954 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[53].w < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _12818 = int(fa_pv_info.x + 0.5);\n    vec3 _12822;\n    if (_12818 == 0)\n    {\n        _12822 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _12829;\n        if (_12818 == 1)\n        {\n            _12829 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _12839 = bvec3(_12818 == 2);\n            _12829 = vec3(_12839.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _12839.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _12839.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _12822 = _12829;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _12822 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9849 = ivec2(frag) & ivec2(3);\n    int _9852 = _9849.x;\n    int _9855 = _9849.y;\n    int _9856 = _9855 & 1;\n    int _9869 = _9855 >> 1;\n    return (float((4 * ((2 * ((_9852 & 1) ^ _9856)) + _9856)) + ((2 * ((_9852 >> 1) ^ _9869)) + _9869)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9892 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9892)\n    {\n        vec3 param = c;\n        vec3 _9897 = fa_linear_to_srgb(param);\n        c = _9897;\n    }\n    float _9902 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9907;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9917;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9917 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9917 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9917, 0.0);\n        _9907 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9907 = 0.5;\n    }\n    c = floor((c * _9902) + vec3(_9907)) / vec3(_9902);\n    if (_9892)\n    {\n        vec3 param_2 = c;\n        vec3 _9947 = fa_srgb_to_linear(param_2);\n        c = _9947;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _13990 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _13990 = -_13990;\n    }\n    vec2 param = fa_uv;\n    vec2 _13071 = fa_retro_uv(param);\n    bool _13078 = fa_mesh_fs_params[65].x > 0.0;\n    bool _13086;\n    if (_13078)\n    {\n        _13086 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _13086 = _13078;\n    }\n    vec4 _13087;\n    if (_13086)\n    {\n        _13087 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _13087 = fa_mesh_fs_params[0];\n    }\n    vec3 _13099 = normalize(_13087.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing);\n    Surface _13107 = fa_standard_surface(param_2);\n    vec3 _14021 = _13107.albedo;\n    float _14022 = _13107.alpha;\n    vec3 _14023 = _13107.normal;\n    float _14024 = _13107.metallic;\n    float _14025 = _13107.roughness;\n    float _14026 = _13107.occlusion;\n    vec3 _14027 = _13107.emission;\n    float _14028 = _13107.clearcoat;\n    float _14029 = _13107.clearcoat_roughness;\n    vec3 _14030 = _13107.sheen_color;\n    float _14031 = _13107.sheen_roughness;\n    float _14032 = _13107.anisotropy;\n    float _14033 = _13107.anisotropy_rotation;\n    float _14034 = _13107.specular;\n    float _14035 = _13107.ior;\n    vec3 _14036 = _13107.specular_color;\n    float _14037 = _13107.transmission;\n    float _14038 = _13107.thickness;\n    vec3 _14039 = _13107.attenuation_color;\n    float _14040 = _13107.attenuation_distance;\n    float _14041 = _13107.hair;\n    float _14042 = _13107.hair_shift;\n    float _14043 = _13107.hair_secondary_shift;\n    vec3 _14044 = _13107.hair_secondary_color;\n    float _14045 = _13107.hair_wrap;\n    vec2 _14046 = _13107.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing);\n    Surface param_4 = _13107;\n    surface(param_3, param_4);\n    _14021 = param_4.albedo;\n    _14022 = param_4.alpha;\n    _14023 = param_4.normal;\n    _14024 = param_4.metallic;\n    _14025 = param_4.roughness;\n    _14026 = param_4.occlusion;\n    _14027 = param_4.emission;\n    _14028 = param_4.clearcoat;\n    _14029 = param_4.clearcoat_roughness;\n    _14030 = param_4.sheen_color;\n    _14031 = param_4.sheen_roughness;\n    _14032 = param_4.anisotropy;\n    _14033 = param_4.anisotropy_rotation;\n    _14034 = param_4.specular;\n    _14035 = param_4.ior;\n    _14036 = param_4.specular_color;\n    _14037 = param_4.transmission;\n    _14038 = param_4.thickness;\n    _14039 = param_4.attenuation_color;\n    _14040 = param_4.attenuation_distance;\n    _14041 = param_4.hair;\n    _14042 = param_4.hair_shift;\n    _14043 = param_4.hair_secondary_shift;\n    _14044 = param_4.hair_secondary_color;\n    _14045 = param_4.hair_wrap;\n    _14046 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _13990;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _14021 = param_7;\n    _14023 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046);\n        vec3 param_10 = _13990;\n        fa_apply_weather(param_9, param_10);\n        _14021 = param_9.albedo;\n        _14022 = param_9.alpha;\n        _14023 = param_9.normal;\n        _14024 = param_9.metallic;\n        _14025 = param_9.roughness;\n        _14026 = param_9.occlusion;\n        _14027 = param_9.emission;\n        _14028 = param_9.clearcoat;\n        _14029 = param_9.clearcoat_roughness;\n        _14030 = param_9.sheen_color;\n        _14031 = param_9.sheen_roughness;\n        _14032 = param_9.anisotropy;\n        _14033 = param_9.anisotropy_rotation;\n        _14034 = param_9.specular;\n        _14035 = param_9.ior;\n        _14036 = param_9.specular_color;\n        _14037 = param_9.transmission;\n        _14038 = param_9.thickness;\n        _14039 = param_9.attenuation_color;\n        _14040 = param_9.attenuation_distance;\n        _14041 = param_9.hair;\n        _14042 = param_9.hair_shift;\n        _14043 = param_9.hair_secondary_shift;\n        _14044 = param_9.hair_secondary_color;\n        _14045 = param_9.hair_wrap;\n        _14046 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _14021;\n    }\n    else\n    {\n        vec3 _13159 = normalize(_14023);\n        bool _13165 = fa_mesh_fs_params[53].z > 0.5;\n        bool _13171;\n        if (_13165)\n        {\n            _13171 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _13171 = _13165;\n        }\n        if (_13171)\n        {\n            vec3 param_11 = _13159;\n            vec3 param_12 = _13099;\n            fa_pv_apply(param_11, param_12);\n        }\n        float _13182 = clamp(_14024, 0.0, 1.0);\n        float _13186 = clamp(_14025, 0.0500000007450580596923828125, 1.0);\n        float _13190 = _13186 * _13186;\n        float _13194 = _13190 * _13190;\n        float _13199 = max(dot(_13159, _13099), 9.9999997473787516355514526367188e-05);\n        float _13205 = 1.0 - _13182;\n        float _13206 = clamp(_14037, 0.0, 1.0) * _13205;\n        vec3 _13215 = (_14021 * _13205) * (1.0 - _13206);\n        vec3 _13222 = mix(vec3(0.039999999105930328369140625), _14021, vec3(_13182));\n        vec3 f0 = _13222;\n        SurfaceInput param_13 = SurfaceInput(fa_world_pos, _13990, fa_world_tangent, _13071, fa_vertex_color, _13099, gl_FrontFacing);\n        Surface param_14 = Surface(_14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046);\n        vec3 param_15 = _13159;\n        vec3 param_16 = _13099;\n        float param_17 = _13182;\n        float param_18 = _13186;\n        vec3 param_19 = _13222;\n        FaLayers _13238 = fa_layers_setup(param_13, param_14, param_15, param_16, param_17, param_18, param_19);\n        f0 = param_19;\n        vec3 param_20 = _13159;\n        vec3 lit = (fa_indirect_diffuse(param_20) * _13215) * _14026;\n        if (_13238.on)\n        {\n            lit *= _13238.base_scale;\n        }\n        int _13260 = fa_cl_ndir + fa_cl_local;\n        vec3 _13313;\n        float _13384;\n        for (int ln = 0; ln < _13260; ln++)\n        {\n            int param_21 = ln;\n            int _13273 = fa_cl_light(param_21);\n            int param_22 = _13273;\n            if (fa_baked_keep(param_22) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _13990;\n            bool _13286 = fa_mesh_fs_params[58].x > 0.0;\n            bool _13293;\n            if (_13286)\n            {\n                int param_23 = _13273;\n                _13293 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _13293 = _13286;\n            }\n            if (_13293)\n            {\n                int param_24 = _13273;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _13990;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            bool _13312;\n            if (_13238.on)\n            {\n                _13312 = _13238.coat > 0.0;\n            }\n            else\n            {\n                _13312 = _13238.on;\n            }\n            if (_13312)\n            {\n                _13313 = _13238.nc;\n            }\n            else\n            {\n                _13313 = _13159;\n            }\n            bool _13333;\n            if (!_13286)\n            {\n                _13333 = _13238.on && _13238.hair_on;\n            }\n            else\n            {\n                _13333 = _13286;\n            }\n            int param_27 = _13273;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            vec3 param_30 = _13159;\n            vec3 param_31 = _13313;\n            bool param_32 = _13333;\n            LightSample _13348 = fa_light_shadowed(param_27, param_28, param_29, param_30, param_31, param_32);\n            float _13355 = dot(_13159, _13348.direction);\n            float _13356 = max(_13355, 0.0);\n            float _13362 = _13348.attenuation * _13348.shadow;\n            vec3 _13367 = normalize(_13348.direction + _13099);\n            float _13372 = max(dot(_13159, _13367), 0.0);\n            float _13377 = max(dot(_13099, _13367), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_13238.on)\n                {\n                    _13384 = _13238.f90;\n                }\n                else\n                {\n                    _13384 = 1.0;\n                }\n                int param_33 = _13273;\n                vec3 param_34 = fa_world_pos;\n                vec3 param_35 = _13159;\n                vec3 param_36 = _13099;\n                vec3 param_37 = _13215;\n                vec3 param_38 = f0;\n                float param_39 = _13384;\n                float param_40 = _13186;\n                float param_41 = _13199;\n                float param_42 = _13362;\n                vec3 area = fa_area_shade(param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42);\n                if (_13238.on)\n                {\n                    FaLayers param_43 = _13238;\n                    vec3 param_44 = area;\n                    int param_45 = _13273;\n                    vec3 param_46 = _13159;\n                    vec3 param_47 = _13099;\n                    vec3 param_48 = _13348.direction;\n                    float param_49 = _13199;\n                    float param_50 = _13362;\n                    area = fa_area_layers(param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_13238.on)\n                {\n                    FaLayers param_51 = _13238;\n                    vec3 param_52 = _13215;\n                    vec3 param_53 = f0;\n                    vec3 param_54 = _13159;\n                    vec3 param_55 = _13099;\n                    vec3 param_56 = _13348.direction;\n                    vec3 param_57 = _13367;\n                    float param_58 = _13356;\n                    float param_59 = _13199;\n                    float param_60 = _13372;\n                    float param_61 = _13377;\n                    float param_62 = _13190;\n                    float param_63 = _13194;\n                    int param_64 = _13273;\n                    lit += (fa_layers_light(param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63) * ((fa_light_rgb(param_64) * fa_light_tint) * _13362));\n                }\n                else\n                {\n                    float _13486 = ((_13372 * _13372) * (_13194 - 1.0)) + 1.0;\n                    int param_65 = _13273;\n                    lit += (((_13215 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _13377, 5.0))) * (((_13194 / ((3.1415927410125732421875 * _13486) * _13486)) * (0.5 / max(mix((2.0 * _13356) * _13199, _13356 + _13199, _13190), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _13356))) * (fa_light_rgb(param_65) * fa_light_tint)) * (_13356 * _13362));\n                }\n            }\n            if (_13286 && (!fa_light_is_area))\n            {\n                float _13554 = clamp(-_13355, 0.0, 1.0);\n                if (_13554 > 0.0)\n                {\n                    int param_66 = _13273;\n                    lit += (((_13215 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_66) * fa_light_tint)) * (((_13362 * _13554) * pow(clamp(dot(_13099, -_13348.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_67 = _13238;\n        vec3 param_68 = _13159;\n        vec3 param_69 = _13099;\n        vec3 param_70 = f0;\n        float param_71 = _13186;\n        float param_72 = _14026;\n        vec3 param_73 = _13159;\n        float param_74 = _13186;\n        lit += (fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72) * fa_pv_reflect(param_73, param_74));\n        if (_13206 > 0.0)\n        {\n            float _13621;\n            if (_13238.on)\n            {\n                _13621 = _13238.f90;\n            }\n            else\n            {\n                _13621 = 1.0;\n            }\n            float _13629;\n            if (_13238.on)\n            {\n                _13629 = _13238.base_scale;\n            }\n            else\n            {\n                _13629 = 1.0;\n            }\n            Surface param_75 = Surface(_14021, _14022, _14023, _14024, _14025, _14026, _14027, _14028, _14029, _14030, _14031, _14032, _14033, _14034, _14035, _14036, _14037, _14038, _14039, _14040, _14041, _14042, _14043, _14044, _14045, _14046);\n            vec3 param_76 = _13159;\n            vec3 param_77 = _13099;\n            float param_78 = _13186;\n            vec3 param_79 = f0;\n            float param_80 = _13621;\n            float param_81 = _13629;\n            float param_82 = _13206;\n            float param_83 = fa_tr_blend;\n            vec3 _13653 = fa_transmitted(param_75, param_76, param_77, param_78, param_79, param_80, param_81, param_82, param_83);\n            fa_tr_blend = param_83;\n            lit += _13653;\n        }\n        result = lit;\n    }\n    vec3 _13660 = result;\n    vec3 _13661 = _13660 + _14027;\n    result = _13661;\n    vec3 param_84 = _13661;\n    vec3 param_85 = fa_world_pos;\n    vec3 _13667 = fa_shadow_debug(param_84, param_85);\n    result = _13667;\n    vec3 param_86 = _13667;\n    result = fa_pv_debug(param_86);\n    bool _13673 = fa_mesh_fs_params[7].w > 0.0;\n    bool _13680;\n    if (!_13673)\n    {\n        _13680 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _13680 = _13673;\n    }\n    if (_13680)\n    {\n        bool _13696;\n        if (_13078)\n        {\n            _13696 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _13696 = _13078;\n        }\n        vec4 _13697;\n        if (_13696)\n        {\n            _13697 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _13697 = fa_mesh_fs_params[0];\n        }\n        vec3 _13707 = fa_world_pos - _13697.xyz;\n        float _13713 = dot(_13707, fa_mesh_fs_params[9].xyz);\n        bool _13717 = fa_mesh_fs_params[9].w > 0.5;\n        float _13718;\n        if (_13717)\n        {\n            _13718 = _13713;\n        }\n        else\n        {\n            _13718 = length(_13707);\n        }\n        float _13730 = _13718 - fa_mesh_fs_params[8].x;\n        if (_13730 > 0.0)\n        {\n            float _13739 = fa_mesh_fs_params[7].w * _13730;\n            float tau = _13739 * _13739;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _13755;\n                if (_13717)\n                {\n                    _13755 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _13713);\n                }\n                else\n                {\n                    bool _13775;\n                    if (_13078)\n                    {\n                        _13775 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _13775 = _13078;\n                    }\n                    vec4 _13776;\n                    if (_13775)\n                    {\n                        _13776 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _13776 = fa_mesh_fs_params[0];\n                    }\n                    _13755 = _13776.y;\n                }\n                float _13795 = mix(_13755, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _13718, 0.0, 1.0));\n                float _13799 = fa_world_pos.y - _13795;\n                float _13804 = _13795 - fa_mesh_fs_params[8].z;\n                float _13809 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _13812 = _13804 <= 0.0;\n                bool _13813 = !_13812;\n                bool _13819;\n                if (_13813)\n                {\n                    _13819 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13819 = _13812;\n                }\n                float _13820;\n                if (_13819)\n                {\n                    _13820 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _13820 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _13804, 80.0));\n                }\n                bool _13847;\n                if (_13813)\n                {\n                    _13847 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13847 = _13812;\n                }\n                float _13848;\n                if (_13847)\n                {\n                    _13848 = fa_mesh_fs_params[8].y * _13804;\n                }\n                else\n                {\n                    _13848 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13804, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _13873 = _13809 <= 0.0;\n                bool _13880;\n                if (!_13873)\n                {\n                    _13880 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _13880 = _13873;\n                }\n                float _13881;\n                if (_13880)\n                {\n                    _13881 = fa_mesh_fs_params[8].y * _13809;\n                }\n                else\n                {\n                    _13881 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _13809, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _13908;\n                if (abs(_13799) < 0.001000000047497451305389404296875)\n                {\n                    _13908 = _13820;\n                }\n                else\n                {\n                    _13908 = (_13881 - _13848) / _13799;\n                }\n                tau += (_13730 * max(_13908, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_13718 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _13961 = 1.0 - fa_tr_blend;\n        result /= vec3(_13961);\n        _14022 *= _13961;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_87 = result;\n        vec3 _13978 = fa_retro_depth(param_87);\n        result = _13978;\n    }\n    fa_frag_color = vec4(result, _14022);\n}\n\n",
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
            "inst_name": "_904",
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
            "inst_name": "_2601",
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
            "inst_name": "_9765",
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
            "inst_name": "_904",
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
            "inst_name": "_2601",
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
            "inst_name": "_9765",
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
            "inst_name": "_904",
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
            "inst_name": "_2601",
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
            "inst_name": "_9765",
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
            "inst_name": "_904",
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
            "inst_name": "_2601",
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
            "inst_name": "_9765",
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
