{
  "format": "factoria.shader/1",
  "engine": "0.63.0",
  "template": "1dbad4e820db6524126c578bd9cbe142b867dd5035582af2455d70aa941db19e",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _150 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_150 >> 16) & 255), float((_150 >> 8) & 255), float(_150 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _211 = cross(model[1].xyz, model[2].xyz);\n    float _215 = (dot(model[0].xyz, _211) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_211 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _215, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _215), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _77 = fa_mesh_vs_params[11].x > 0.0;\n    bool _84;\n    if (_77)\n    {\n        _84 = p.w > 0.0;\n    }\n    else\n    {\n        _84 = _77;\n    }\n    if (_84)\n    {\n        vec2 _98 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _99 = p;\n        float _102 = p.w;\n        float _113 = p.w;\n        vec2 _114 = (floor(((_99.xy / vec2(_102)) * _98) + vec2(0.5)) / _98) * _113;\n        p.x = _114.x;\n        p.y = _114.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _126;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _126 = uv * p.w;\n    }\n    else\n    {\n        _126 = uv;\n    }\n    return _126;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _300 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _457 = _300.uv;\n    VertexData param_6 = _300;\n    vertex(param_6);\n    _457 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _333 = fa_retro_snap(param_7);\n    vec2 param_8 = _457;\n    vec4 param_9 = _333;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _333;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _4966[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[60];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8128;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8128 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8128 = uv;\n    }\n    return _8128;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1632 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1639;\n    if (!_1632)\n    {\n        _1639 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1639 = _1632;\n    }\n    bool _1647;\n    if (!_1639)\n    {\n        _1647 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1647 = _1639;\n    }\n    bool _1654;\n    if (!_1647)\n    {\n        _1654 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1654 = _1647;\n    }\n    bool _1661;\n    if (!_1654)\n    {\n        _1661 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1661 = _1654;\n    }\n    if (_1661)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1671 = vec4(world_pos, 1.0);\n    float _1677 = dot(fa_mesh_fs_params[16], _1671);\n    if (!(_1677 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1699 = vec2(dot(fa_mesh_fs_params[14], _1671), dot(fa_mesh_fs_params[15], _1671)) / vec2(_1677);\n    int _1703 = int(fa_mesh_fs_params[18].x);\n    int _1707 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1707) + clamp(int(floor(((_1699.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1707 - 1)) * _1703)) + clamp(int(floor(((_1699.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1703 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1783 = fa_cluster_texel(param);\n    return ivec2(int(_1783.x), int(_1783.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _6895 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _6898 = fwidth(_6895);\n    bool _6901 = fa_mesh_fs_params[25].y > 0.5;\n    bool _6908;\n    if (!_6901)\n    {\n        _6908 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _6908 = _6901;\n    }\n    if (_6908)\n    {\n        fa_rt_slope = min(1.5 * _6898, 0.100000001490116119384765625 * _6895);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _6924 = fa_cluster_lookup(param);\n    fa_cl_slot = _6924.x;\n    fa_cl_local = _6924.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8112 = fa_linear_to_srgb(param);\n        c = _8112;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8120 = fa_srgb_to_linear(param_1);\n            c = _8120;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _577;\n    if (i.front_facing)\n    {\n        _577 = i.world_normal;\n    }\n    else\n    {\n        _577 = -i.world_normal;\n    }\n    vec3 _601 = normalize(i.world_tangent.xyz - (_577 * dot(_577, i.world_tangent.xyz)));\n    vec3 _628 = normalize(((_601 * m.x) + ((cross(_577, _601) * i.world_tangent.w) * m.y)) + (_577 * m.z));\n    vec3 _631;\n    if (i.front_facing)\n    {\n        _631 = _628;\n    }\n    else\n    {\n        _631 = -_628;\n    }\n    return _631;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8260 = fa_tex_fix(param_2, param_3);\n    vec4 _11230 = base_t;\n    _11230.x = _8260.x;\n    _11230.y = _8260.y;\n    _11230.z = _8260.z;\n    base_t = _11230;\n    vec4 _8274 = (_11230 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10957 = i.world_normal;\n    vec2 _10980 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8309 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8309 * 2.0) - vec3(1.0);\n        bool _8316 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8323;\n        if (_8316)\n        {\n            _8323 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8323 = _8316;\n        }\n        if (_8323)\n        {\n            _10980 = m.xy;\n        }\n        else\n        {\n            vec3 _8332 = m;\n            vec2 _8334 = _8332.xy * fa_mesh_fs_params[6].x;\n            vec3 _11238 = _8332;\n            _11238.x = _8334.x;\n            _11238.y = _8334.y;\n            m = _11238;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11238;\n            _10957 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8364 = fa_tex_fix(param_12, param_13);\n    vec4 _11241 = mrt;\n    _11241.x = _8364.x;\n    _11241.y = _8364.y;\n    _11241.z = _8364.z;\n    mrt = _11241;\n    vec4 _8394 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8394.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8405 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8437 = fa_tex_fix(param_20, param_21);\n    float _10962 = fa_mesh_fs_params[20].x;\n    float _10963 = fa_mesh_fs_params[20].y;\n    float _10966 = fa_mesh_fs_params[20].z;\n    float _10965 = fa_mesh_fs_params[21].w;\n    float _10968 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10962 *= _8405.y;\n            _10963 *= _8405.z;\n            _10965 *= _8394.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10966 *= mrt.x;\n            _10968 *= mrt.w;\n        }\n    }\n    return Surface(_8274.xyz, _8274.w, _10957, clamp(fa_mesh_fs_params[5].x * _8364.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8364.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8405.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8437), _10962, _10963, fa_mesh_fs_params[21].xyz, _10965, _10966, fa_mesh_fs_params[20].w, _10968, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10980);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1863 = rect.zw - rect.xy;\n    vec2 _1867 = _1863 * atlas;\n    vec2 _1871 = ddx * _1867;\n    vec2 _1875 = ddy * _1867;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1863), clamp(0.5 * log2(max(max(dot(_1871, _1871), dot(_1875, _1875)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1908 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1915;\n    if (!_1908)\n    {\n        _1915 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1915 = _1908;\n    }\n    if (_1915)\n    {\n        return;\n    }\n    vec3 _1921 = dFdx(world_pos);\n    vec3 _1924 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1928 = fa_cluster_texel(param);\n    int _1932 = int(_1928.w);\n    if (_1932 < 1)\n    {\n        return;\n    }\n    int _1942 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1942;\n    vec4 _1946 = fa_light_texel(param_1);\n    vec2 _1949 = _1946.yz;\n    int _1953 = int(_1946.w);\n    int param_2 = _1942 + 1;\n    vec4 _1958 = fa_light_texel(param_2);\n    float _1959 = _1958.x;\n    int _1965 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1969 = int(_1928.z);\n    vec3 _2234;\n    for (int k = 0; k < _1932; k++)\n    {\n        int _1982 = _1969 + k;\n        int param_3 = _1953 + (_1982 >> 2);\n        int _1999 = (_1942 + 2) + (int(fa_light_texel(param_3)[_1982 & 3]) * 7);\n        int param_4 = _1999 + 6;\n        vec4 _2004 = fa_light_texel(param_4);\n        if (((int(_2004.w + 0.5) >> _1965) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _1999;\n        vec4 _2019 = fa_light_texel(param_5);\n        int param_6 = _1999 + 1;\n        vec4 _2024 = fa_light_texel(param_6);\n        int param_7 = _1999 + 2;\n        vec4 _2029 = fa_light_texel(param_7);\n        vec3 _2032 = _2019.xyz;\n        float _2037 = dot(_2032, world_pos) + _2019.w;\n        vec3 _2039 = _2024.xyz;\n        float _2044 = dot(_2039, world_pos) + _2024.w;\n        vec3 _2046 = _2029.xyz;\n        float _2051 = dot(_2046, world_pos) + _2029.w;\n        bool _2056 = abs(_2037) > 0.5;\n        bool _2064;\n        if (!_2056)\n        {\n            _2064 = abs(_2044) > 0.5;\n        }\n        else\n        {\n            _2064 = _2056;\n        }\n        bool _2072;\n        if (!_2064)\n        {\n            _2072 = abs(_2051) > 0.5;\n        }\n        else\n        {\n            _2072 = _2064;\n        }\n        if (_2072)\n        {\n            continue;\n        }\n        float _2087 = clamp(dot(geo_normal, normalize(_2046)) * _2004.z, 0.0, 1.0);\n        if (_2087 <= 0.0)\n        {\n            continue;\n        }\n        float _2107 = (clamp((0.5 - abs(_2051)) * 10.0, 0.0, 1.0) * _2087) * _2004.x;\n        vec2 _2115 = vec2(_2037 + 0.5, 0.5 - _2044);\n        vec2 _2125 = vec2(dot(_2032, _1921), dot(_2039, _1921));\n        vec2 _2135 = vec2(dot(_2032, _1924), dot(_2039, _1924));\n        int param_8 = _1999 + 5;\n        vec4 _2140 = fa_light_texel(param_8);\n        int param_9 = _1999 + 3;\n        vec4 _2145 = fa_light_texel(param_9);\n        int param_10 = _1999 + 4;\n        vec4 _2150 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2140.xyz;\n        bool _2160 = _2145.z > _2145.x;\n        if (_2160)\n        {\n            vec4 param_11 = _2145;\n            vec2 param_12 = _2115;\n            vec2 param_13 = _1949;\n            vec2 param_14 = _2125;\n            vec2 param_15 = _2135;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1959 > 0.5) && (_1959 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2186 = fa_dc_to_linear(param_16);\n                vec4 _11057 = tx;\n                _11057.x = _2186.x;\n                _11057.y = _2186.y;\n                _11057.z = _2186.z;\n                tx = _11057;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2107 * tex_a) * _2140.w, 0.0, 1.0)));\n        if (_2150.z > _2150.x)\n        {\n            vec4 param_17 = _2150;\n            vec2 param_18 = _2115;\n            vec2 param_19 = _1949;\n            vec2 param_20 = _2125;\n            vec2 param_21 = _2135;\n            vec4 _2230 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1959 > 1.5)\n            {\n                vec3 param_22 = _2230.xyz;\n                vec3 _2240 = fa_dc_to_srgb(param_22);\n                _2234 = _2240;\n            }\n            else\n            {\n                _2234 = _2230.xyz;\n            }\n            vec3 _2249 = (_2234 * 2.0) - vec3(1.0);\n            vec2 _2254 = _2249.xy * _2004.y;\n            vec3 _2276 = (normalize(_2032) * _2254.x) + (normalize(_2039) * _2254.y);\n            vec3 _2279 = normalize(normal);\n            normal = normalize(mix(_2279, normalize((_2279 * max(_2249.z, 0.0500000007450580596923828125)) + (_2276 - (_2279 * dot(_2279, _2276)))), vec3(clamp(_2107 * (_2160 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8553 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8563 = _8553 + vec3(dot(_8553, _8553.yzx + vec3(33.3300018310546875)));\n    return fract((_8563.x + _8563.y) * _8563.z);\n}\n\nfloat fa_vnoise(vec2 p)\n{\n    vec2 _8577 = floor(p);\n    vec2 _8580 = fract(p);\n    vec2 _8588 = (_8580 * _8580) * (vec2(3.0) - (_8580 * 2.0));\n    vec2 param = _8577;\n    vec2 param_1 = _8577 + vec2(1.0, 0.0);\n    float _8597 = _8588.x;\n    vec2 param_2 = _8577 + vec2(0.0, 1.0);\n    vec2 param_3 = _8577 + vec2(1.0);\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8597), mix(fa_hash21(param_2), fa_hash21(param_3), _8597), _8588.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain)\n{\n    vec2 _8617 = xz * 3.0;\n    vec2 _8620 = floor(_8617);\n    vec2 param = _8620 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8638 = fract(_8617) - vec2(0.5);\n    vec2 param_1 = _8620 + vec2(3.0);\n    vec2 param_2 = _8620 + vec2(29.0);\n    vec2 _8656 = _8638 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8620 + vec2(17.0);\n    float _8668 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8671 = length(_8656);\n    float _8676 = _8671 - (_8668 * 0.3499999940395355224609375);\n    return (_8656 / vec2(max(_8671, 9.9999997473787516355514526367188e-05))) * (sin(_8676 * 70.0) * (((1.0 - _8668) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8676)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8638.x), abs(_8638.y)))));\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8715 = clamp(fa_mesh_fs_params[58].x, 0.0, 1.0);\n    float _8719 = clamp(fa_mesh_fs_params[58].y, 0.0, 1.0);\n    float _8723 = clamp(fa_mesh_fs_params[58].w, 0.0, 1.0);\n    if (((_8715 <= 0.0) && (_8719 <= 0.0)) && (_8723 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8738 = s.normal;\n    float _8742 = _8719 * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8738).y);\n    float _8745 = s.metallic;\n    float _8747 = 1.0 - clamp(_8745, 0.0, 1.0);\n    float _8751 = 1.0 - _8742;\n    float _8752 = _8715 * _8751;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8752) * _8747));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8752);\n    float _8775 = (0.300000011920928955078125 * _8752) * _8747;\n    if (_8775 > s.clearcoat)\n    {\n        s.clearcoat = _8775;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8788;\n    if (_8723 > 0.0)\n    {\n        _8788 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8788 = 0.0;\n    }\n    if (_8788 > 0.0)\n    {\n        vec2 param = fa_world_pos.xz * 0.4000000059604644775390625;\n        vec2 param_1 = (fa_world_pos.xz * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float _8834 = (smoothstep(0.0, 0.07999999821186065673828125, (_8723 * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param) * 0.64999997615814208984375) + (fa_vnoise(param_1) * 0.3499999940395355224609375))) * _8788) * _8751;\n        if (_8834 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8834));\n            float _8849 = clamp(fa_mesh_fs_params[59].x, 0.0, 1.0);\n            if (_8849 > 0.0)\n            {\n                vec2 param_2 = fa_world_pos.xz;\n                float param_3 = _8849;\n                vec2 _8859 = fa_ripples(param_2, param_3);\n                n += (vec3(_8859.x, 0.0, _8859.y) * _8834);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8834));\n            s.metallic *= (1.0 - _8834);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8834);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8834);\n            s.clearcoat = max(s.clearcoat, _8834);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8742 * 0.949999988079071044921875));\n    s.metallic *= _8751;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8742);\n    s.clearcoat *= _8751;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _4891 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _4899 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _4902 = int(_4891);\n    int _4905 = int(_4899);\n    float _4915 = _4899 - float(_4905);\n    int _4970 = (_4902 * 9) + _4905;\n    int _4990 = ((_4902 + 1) * 9) + _4905;\n    return mix(mix(_4966[_4970], _4966[_4970 + 1], _4915), mix(_4966[_4990], _4966[_4990 + 1], _4915), _4891 - float(_4902));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10866 = false;\n    float _10867 = 1.0;\n    float _10868 = 1.0;\n    float _10869 = 1.0;\n    float _10870 = 0.0;\n    float _10871 = 0.0;\n    float _10872 = 0.0;\n    float _10873 = 0.0;\n    float _10875 = 1.0;\n    bool _10876 = false;\n    vec3 _10877 = vec3(0.0);\n    float _10878 = 1.0;\n    float _10879 = 1.0;\n    float _10880 = 1.0;\n    float _10881 = 0.0;\n    float _10882 = 0.0;\n    vec3 _10883 = vec3(1.0, 0.0, 0.0);\n    vec3 _10884 = vec3(0.0, 0.0, 1.0);\n    float _10885 = 1.0;\n    float _10886 = 1.0;\n    bool _10887 = false;\n    float _10888 = 0.0;\n    vec3 _10889 = vec3(1.0, 0.0, 0.0);\n    float _10890 = 0.0;\n    float _10891 = 0.0;\n    vec3 _10892 = vec3(1.0);\n    float _10893 = 0.0;\n    float _5050 = clamp(s.specular, 0.0, 1.0);\n    float _5054 = clamp(s.ior, 1.0, 3.0);\n    bool _5059 = (_5050 != 1.0) || (_5054 != 1.5);\n    bool _5068;\n    if (!_5059)\n    {\n        _5068 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5068 = _5059;\n    }\n    if (_5068)\n    {\n        float _5076 = (_5054 - 1.0) / (_5054 + 1.0);\n        f0 = mix(min(vec3(_5076 * _5076) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5050, s.albedo, vec3(metallic));\n        _10867 = mix(_5050, 1.0, metallic);\n        _10866 = true;\n    }\n    float _5103 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5103 > 0.0)\n    {\n        float _5111 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10870 = _5103;\n        _10871 = _5111;\n        float _5118 = _5111 * _5111;\n        _10872 = _5118;\n        _10873 = _5118 * _5118;\n        float _5130 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10875 = _5130;\n        _10868 = 1.0 - (_5103 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5130, 0.0, 1.0), 5.0))));\n        _10866 = true;\n    }\n    vec3 _5149 = max(s.sheen_color, vec3(0.0));\n    float _5158 = max(_5149.x, max(_5149.y, _5149.z));\n    if (_5158 > 0.0)\n    {\n        float _5166 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10876 = true;\n        _10877 = _5149;\n        _10878 = _5166;\n        _10879 = _5166 * _5166;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5166;\n        float _5183 = fa_sheen_albedo(param, param_1);\n        _10881 = _5183;\n        _10880 = 1.0 - min(_5158 * _5183, 1.0);\n        _10866 = true;\n    }\n    _10869 = _10868 * _10880;\n    float _5202 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5202 != 0.0)\n    {\n        vec3 _5217 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5217;\n        if (dot(_5217, _5217) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5229 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5229.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5229.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5229.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5233 = t;\n        vec3 _5234 = normalize(_5233);\n        t = _5234;\n        vec3 _5259 = normalize((_5234 * cos(s.anisotropy_rotation)) + ((cross(n, _5234) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10883 = _5259;\n        _10884 = cross(n, _5259);\n        float _5269 = roughness * roughness;\n        float _5275 = mix(_5269, 1.0, _5202 * _5202);\n        bool _5277 = _5202 > 0.0;\n        _10885 = _5277 ? _5275 : _5269;\n        _10886 = _5277 ? _5269 : _5275;\n        _10882 = _5202;\n        _10866 = true;\n    }\n    float _5294 = clamp(s.hair, 0.0, 1.0);\n    if (_5294 > 0.0)\n    {\n        vec3 _5309 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5309;\n        if (dot(_5309, _5309) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5320 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5320.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5320.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5320.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5324 = t_1;\n        vec3 _5325 = normalize(_5324);\n        t_1 = _5325;\n        vec3 _5334 = cross(n, _5325) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10889 = normalize((t_1 * s.hair_flow.x) + (_5334 * s.hair_flow.y));\n        }\n        else\n        {\n            _10889 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5334 * sin(s.anisotropy_rotation)));\n        }\n        _10887 = true;\n        _10888 = _5294;\n        _10890 = clamp(s.hair_shift, -1.0, 1.0);\n        _10891 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10892 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10893 = clamp(s.hair_wrap, 0.0, 1.0) * _5294;\n        _10866 = true;\n    }\n    return FaLayers(_10866, _10867, _10868, _10869, _10870, _10871, _10872, _10873, i.world_normal, _10875, _10876, _10877, _10878, _10879, _10880, _10881, _10882, _10883, _10884, _10885, _10886, _10887, _10888, _10889, _10890, _10891, _10892, _10893);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4046 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4046;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[58].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4702 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4707 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4702 > 0.0005000000237487256526947021484375)\n    {\n        if (_4707)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4702;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4702;\n        }\n    }\n    bool _4758 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4758)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4789 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4789)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4707 || _4758) || _4789)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4066 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4069 = _4066.x;\n    float _4071 = _4066.z;\n    vec2 e = vec2(_4069, _4071);\n    if (_4066.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4071)) * ((_4069 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4069)) * ((_4071 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8948 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8953 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8958 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8963 = fa_light_texel(param_3);\n    bool _8966 = _8963.z < 0.5;\n    bool _8974;\n    if (!_8966)\n    {\n        _8974 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8974 = _8966;\n    }\n    if (_8974)\n    {\n        return vec3(0.0);\n    }\n    float _8981 = max(_8948.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8984 = _8953.xyz;\n    vec3 _8988 = _8948.xyz;\n    vec3 _8992 = (fa_world_pos - _8988) / vec3(_8981);\n    vec3 _9001 = min(_8992 + vec3(0.5), (_8984 - vec3(0.5)) - _8992);\n    float _9010 = min(_9001.x, min(_9001.y, _9001.z));\n    if (!(_9010 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9025 = _8984 - vec3(1.0);\n    vec3 _9026 = clamp(_8992, vec3(0.0), _9025);\n    vec3 _9034 = min(floor(_9026), max(_8984 - vec3(2.0), vec3(0.0)));\n    vec3 _9038 = _9026 - _9034;\n    vec3 _9049 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8981));\n    int _9054 = int(_8958.y + 0.5);\n    float _9059 = 0.3257350027561187744140625 * n.y;\n    float _9063 = 0.3257350027561187744140625 * n.z;\n    float _9067 = 0.3257350027561187744140625 * n.x;\n    float _9074 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9081 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9090 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9097 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9110 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9117 = 8 + int(_8963.w);\n    float _9144;\n    float _9157;\n    float _9171;\n    for (int k = 0; k < _9117; k++)\n    {\n        float _9130 = float(k & 1);\n        float _9134 = float((k >> 1) & 1);\n        float _9138 = float((k >> 2) & 1);\n        if (_9130 > 0.5)\n        {\n            _9144 = _9038.x;\n        }\n        else\n        {\n            _9144 = 1.0 - _9038.x;\n        }\n        if (_9134 > 0.5)\n        {\n            _9157 = _9038.y;\n        }\n        else\n        {\n            _9157 = 1.0 - _9038.y;\n        }\n        if (_9138 > 0.5)\n        {\n            _9171 = _9038.z;\n        }\n        else\n        {\n            _9171 = 1.0 - _9038.z;\n        }\n        float _9181 = (_9144 * _9157) * _9171;\n        if (!(_9181 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9194 = min(_9034 + vec3(_9130, _9134, _9138), _9025);\n        int _9214 = int(((_8958.x + _9194.x) + (_8953.x * (_9194.y + (_8953.y * _9194.z)))) + 0.5);\n        vec2 _9229 = vec2(float(_9214 % _9054) * 10.0, 1024.0 + (float(_9214 / _9054) * 11.0));\n        vec2 param_4 = _9229 + vec2(9.5, 10.5);\n        vec4 _9237 = fa_gi_fetch(param_4);\n        bool _9240 = _9237.y < 0.5;\n        bool _9249;\n        if (!_9240)\n        {\n            _9249 = _9237.x > _8963.y;\n        }\n        else\n        {\n            _9249 = _9240;\n        }\n        if (_9249)\n        {\n            continue;\n        }\n        vec3 _9261 = _9049 - (_8988 + (_9194 * _8981));\n        float _9264 = length(_9261);\n        vec3 _9270 = _9261 / vec3(max(_9264, 9.9999997473787516355514526367188e-05));\n        float _9280 = max(9.9999997473787516355514526367188e-05, (dot(-_9270, n) + 1.0) * 0.5);\n        float w = _9181 * (_9280 * _9280);\n        vec3 param_5 = _9270;\n        vec2 param_6 = (_9229 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9299 = fa_gi_fetch(param_6);\n        float _9306 = _9264 / max(_8958.z, 9.9999997473787516355514526367188e-05);\n        float _9309 = _9299.x;\n        if (_9306 > _9309)\n        {\n            float _9322 = max(_9299.y - (_9309 * _9309), 0.0);\n            float _9327 = _9306 - _9309;\n            float _9336 = _9322 / max(_9322 + (_9327 * _9327), 9.9999999600419720025001879548654e-13);\n            w *= ((_9336 * _9336) * _9336);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9229 + vec2(0.5, 10.5);\n        vec2 param_8 = _9229 + vec2(1.5, 10.5);\n        vec2 param_9 = _9229 + vec2(2.5, 10.5);\n        vec2 param_10 = _9229 + vec2(3.5, 10.5);\n        vec2 param_11 = _9229 + vec2(4.5, 10.5);\n        vec2 param_12 = _9229 + vec2(5.5, 10.5);\n        vec2 param_13 = _9229 + vec2(6.5, 10.5);\n        vec2 param_14 = _9229 + vec2(7.5, 10.5);\n        vec2 param_15 = _9229 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9059)) + (fa_gi_fetch(param_9).xyz * _9063)) + (fa_gi_fetch(param_10).xyz * _9067)) + (fa_gi_fetch(param_11).xyz * _9074)) + (fa_gi_fetch(param_12).xyz * _9081)) + (fa_gi_fetch(param_13).xyz * _9090)) + (fa_gi_fetch(param_14).xyz * _9097)) + (fa_gi_fetch(param_15).xyz * _9110)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9010 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9460;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9460 = _8963.x;\n    }\n    else\n    {\n        _9460 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8958.w * _9460);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    vec3 _9484 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    int _9489 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9494 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9494) && (k < 8); k++)\n    {\n        int param = _9489 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9484;\n        vec3 _9519 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9524 = param_3 * left;\n        acc += (_9519 * _9524);\n        left -= _9524;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9553 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9553;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9595 = vec4(fa_world_pos, 1.0);\n        vec2 _9614 = vec2(dot(fa_mesh_fs_params[26], _9595), dot(fa_mesh_fs_params[27], _9595)) / vec2(max(dot(fa_mesh_fs_params[28], _9595), 9.9999997473787516355514526367188e-05));\n        float _9623;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9623 = (_9614.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9623 = 0.5 - (_9614.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9614.x * 0.5) + 0.5, _9623) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _6865;\n    if (fa_lm.z > 0.5)\n    {\n        _6865 = 0.0;\n    }\n    else\n    {\n        _6865 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _6876 = _6865 < 1.0;\n    bool _6882;\n    if (_6876)\n    {\n        int param = li;\n        _6882 = fa_light_baked(param);\n    }\n    else\n    {\n        _6882 = _6876;\n    }\n    return _6882 ? _6865 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _881 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _894 = (c - (ru * hx)) - p;\n        vec3 _900 = ru * (2.0 * hx);\n        float _906 = max(dot(_900, _900), 9.9999999392252902907785028219223e-09);\n        float _910 = dot(_894, _900);\n        float t = clamp((-_910) / _906, 0.0, 1.0);\n        if (_881)\n        {\n            float _925 = dot(r, _900);\n            float _931 = _906 - (_925 * _925);\n            if (abs(_931) > (9.9999997473787516355514526367188e-06 * _906))\n            {\n                t = clamp(((dot(r, _894) * _925) - _910) / _931, 0.0, 1.0);\n            }\n        }\n        return (p + _894) + (_900 * t);\n    }\n    vec3 q = p;\n    float _963 = dot(r, axis);\n    bool _971;\n    if (_881)\n    {\n        _971 = abs(_963) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _971 = _881;\n    }\n    if (_971)\n    {\n        float _981 = dot(c - p, axis) / _963;\n        if (_981 > 0.0)\n        {\n            q = p + (r * _981);\n        }\n    }\n    vec3 _994 = q - c;\n    vec2 xy = vec2(dot(_994, ru), dot(_994, uu));\n    if (shape > 0.5)\n    {\n        float _1009 = length(xy);\n        if (_1009 > hx)\n        {\n            xy *= (hx / _1009);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _643 = abs(d);\n    float _645 = _643.x;\n    float _647 = _643.y;\n    bool _648 = _645 >= _647;\n    bool _656;\n    if (_648)\n    {\n        _656 = _645 >= _643.z;\n    }\n    else\n    {\n        _656 = _648;\n    }\n    int _657;\n    if (_656)\n    {\n        _657 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _671;\n        if (_647 >= _643.z)\n        {\n            _671 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _671 = (d.z > 0.0) ? 4 : 5;\n        }\n        _657 = _671;\n    }\n    return _657;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _801 = dot(d, right);\n    float _805 = dot(d, up);\n    float _816;\n    if (((_801 * _801) + (_805 * _805)) > 1.0000000133514319600180897396058e-10)\n    {\n        _816 = atan(_805, _801) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _816 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_816 - floor(_816)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1047 = fa_light_base(param);\n    bool _1051 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1047;\n    vec4 _1055 = fa_light_texel(param_1);\n    int param_2 = _1047 + 1;\n    vec4 _1060 = fa_light_texel(param_2);\n    float _1063 = _1060.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1075 = _1051 && (_1063 > 2.5);\n    fa_light_is_area = _1075;\n    bool _1077 = _1063 < 0.5;\n    vec3 l;\n    if (_1077)\n    {\n        l = normalize(_1055.xyz);\n        if (_1051)\n        {\n            int param_3 = _1047 + 6;\n            vec4 _1091 = fa_light_texel(param_3);\n            if (_1091.z > 0.5)\n            {\n                int param_4 = _1047 + 4;\n                vec4 _1101 = fa_light_texel(param_4);\n                int param_5 = _1047 + 5;\n                vec4 _1106 = fa_light_texel(param_5);\n                vec2 param_6 = _1091.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1101.xyz) * _1101.w, (-dot(world_pos, _1106.xyz)) * _1106.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1136 = _1055.xyz;\n        vec3 _1138 = _1136 - world_pos;\n        vec3 to_light = _1138;\n        float _1141 = length(_1138);\n        float reach = _1141;\n        bool front = true;\n        if (_1075)\n        {\n            int param_8 = _1047 + 7;\n            reach = max(_1141 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1047 + 4;\n            vec4 _1165 = fa_light_texel(param_9);\n            int param_10 = _1047 + 5;\n            vec4 _1170 = fa_light_texel(param_10);\n            int param_11 = _1047 + 6;\n            vec4 _1175 = fa_light_texel(param_11);\n            float _1176 = _1175.w;\n            int param_12 = _1047 + 2;\n            vec3 _1183 = normalize(fa_light_texel(param_12).xyz);\n            bool _1185 = _1176 > 1.5;\n            bool _1193;\n            if (!_1185)\n            {\n                _1193 = dot(_1183, to_light) < 0.0;\n            }\n            else\n            {\n                _1193 = _1185;\n            }\n            front = _1193;\n            vec3 r = vec3(0.0);\n            vec3 _1202 = fa_mesh_fs_params[0].xyz - world_pos;\n            bool _1206 = dot(n, n) > 0.5;\n            bool _1214;\n            if (_1206)\n            {\n                _1214 = dot(_1202, _1202) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1214 = _1206;\n            }\n            if (_1214)\n            {\n                r = reflect(-normalize(_1202), normalize(n));\n            }\n            vec3 param_13 = _1136;\n            vec3 param_14 = _1183;\n            vec3 param_15 = _1165.xyz;\n            vec3 param_16 = _1170.xyz;\n            float param_17 = _1165.w;\n            float param_18 = _1170.w;\n            float param_19 = _1176;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1250 = length(to_light);\n        dist = _1250;\n        l = to_light / vec3(max(_1250, 9.9999997473787516355514526367188e-05));\n        float _1264 = reach / max(_1055.w, 0.001000000047497451305389404296875);\n        float _1270 = clamp(1.0 - (_1264 * _1264), 0.0, 1.0);\n        float _1272;\n        if (front)\n        {\n            _1272 = _1270 * _1270;\n        }\n        else\n        {\n            _1272 = 0.0;\n        }\n        atten = _1272;\n        bool _1283 = _1063 < 2.5;\n        if ((_1063 > 1.5) && _1283)\n        {\n            int param_22 = _1047 + 2;\n            vec4 _1291 = fa_light_texel(param_22);\n            float _1301 = _1291.w;\n            int param_23 = _1047 + 3;\n            vec4 _1306 = fa_light_texel(param_23);\n            float _1307 = _1306.x;\n            float cos_inner = _1307;\n            if (_1307 > 1.5)\n            {\n                cos_inner = mix(_1301, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1301, cos_inner, dot(-l, normalize(_1291.xyz)));\n        }\n        if (_1051 && (_1063 < 1.5))\n        {\n            int param_24 = _1047 + 6;\n            vec4 _1331 = fa_light_texel(param_24);\n            if (_1331.z > 0.5)\n            {\n                vec3 _1339 = -to_light;\n                int param_25 = _1047 + 4;\n                int param_26 = _1047 + 5;\n                vec3 _1353 = fa_light_texel(param_25).xyz;\n                vec3 _1357 = fa_light_texel(param_26).xyz;\n                vec3 _1366 = vec3(dot(_1339, _1353), dot(_1339, _1357), dot(_1339, cross(_1353, _1357)));\n                vec3 param_27 = _1366;\n                int _1370 = fa_cube_face(param_27);\n                int param_28 = _1370;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1397 = vec2(dot(_1366, cross(param_29, param_30)), dot(_1366, param_30)) / vec2(max(dot(_1366, param_29), 9.9999997473787516355514526367188e-05));\n                int _1401 = _1370 / 3;\n                vec2 param_31 = _1331.xy + (vec2(float(_1370 - (_1401 * 3)), float(_1401)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1397.x), 0.5 - (0.5 * _1397.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1047 + 7;\n            vec4 _1431 = fa_light_texel(param_33);\n            if (_1431.z > 0.5)\n            {\n                int param_34 = _1047 + 2;\n                int param_35 = _1047 + 4;\n                int param_36 = _1047 + 5;\n                vec2 param_37 = _1431.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1051 && _1283)\n            {\n                int param_42 = _1047 + 6;\n                vec4 _1478 = fa_light_texel(param_42);\n                int param_43 = _1047 + 7;\n                vec4 _1483 = fa_light_texel(param_43);\n                bool _1486 = _1478.z > 0.5;\n                bool _1493;\n                if (!_1486)\n                {\n                    _1493 = _1483.z > 0.5;\n                }\n                else\n                {\n                    _1493 = _1486;\n                }\n                if (_1493)\n                {\n                    int param_44 = _1047 + 2;\n                    vec4 _1500 = fa_light_texel(param_44);\n                    vec3 _1504 = normalize(_1500.xyz);\n                    int param_45 = _1047 + 4;\n                    vec4 _1509 = fa_light_texel(param_45);\n                    int param_46 = _1047 + 5;\n                    vec4 _1514 = fa_light_texel(param_46);\n                    if (_1486)\n                    {\n                        vec3 _1522 = -to_light;\n                        float _1529 = _1500.w;\n                        float _1545 = 0.5 / max(dot(_1522, _1504) * (sqrt(max(1.0 - (_1529 * _1529), 0.0)) / max(_1529, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1478.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1522, _1509.xyz) * _1545), 0.5 - (dot(_1522, _1514.xyz) * _1545));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1483.z > 0.5)\n                    {\n                        vec2 param_49 = _1483.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1504;\n                        vec3 param_52 = _1509.xyz;\n                        vec3 param_53 = _1514.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10854 = _1060.xyz * atten;\n    if (_1051)\n    {\n        _10854 *= fa_light_tint;\n    }\n    int _1614;\n    if (_1077)\n    {\n        _1614 = 0;\n    }\n    else\n    {\n        _1614 = ((_1063 > 1.5) && (_1063 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10854, atten, 1.0, dist, _1614);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2346;\n    if (i == 0)\n    {\n        _2346 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2362;\n        if (i == 1)\n        {\n            _2362 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2370;\n            if (i == 2)\n            {\n                _2370 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2370 = fa_shadows[24].w;\n            }\n            _2362 = _2370;\n        }\n        _2346 = _2362;\n    }\n    return _2346;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2403 = fa_shadow_depth(param, param_1);\n    float _2407;\n    if (conv.x < 0.5)\n    {\n        _2407 = _2403;\n    }\n    else\n    {\n        _2407 = (conv.y * conv.z) / (conv.z - (_2403 * (conv.z - conv.y)));\n    }\n    return _2407;\n}\n\nfloat fa_shadow_noise()\n{\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy, vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2453 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2459 = vec2(cos(_2453), sin(_2453));\n    vec2 dir = _2459;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2468;\n        if (k < 0.0)\n        {\n            _2468 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2468 = k;\n        }\n        float _2487 = clamp((_2468 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2506 = sqrt((float(i) + 0.5) * 0.0625) * _2487;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2506));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2520 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2520 < (zr - (_2506 * plane)))\n            {\n                sum += _2520;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2548 = sum / cnt;\n        float _2558;\n        if (k < 0.0)\n        {\n            _2558 = (-k) / max(_2548, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2558 = k;\n        }\n        radius = clamp(((max(zr - _2548, 0.0) * unit) * _2558) / texel_m, 1.5, 16.0);\n        dir = _2459;\n    }\n    float lit = 0.0;\n    int _2584 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2584; i_1++)\n    {\n        float _2603 = sqrt((float(i_1) + 0.5) / float(_2584)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2603));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2603 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2584);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2649 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2654 = clamp(dot(n, l), 0.0, 1.0);\n    float _2660 = sqrt(1.0 - (_2654 * _2654));\n    float _2668 = min(_2660 / max(_2654, 0.20000000298023223876953125), 4.0);\n    float _2673;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2673 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2673 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2698 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2673 * _2660)), 1.0);\n    float _2705 = _2698.x;\n    bool _2708 = _2705 < fa_shadows[ci * 1 + 16].x;\n    bool _2717;\n    if (!_2708)\n    {\n        _2717 = _2705 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2717 = _2708;\n    }\n    bool _2726;\n    if (!_2717)\n    {\n        _2726 = _2698.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2726 = _2717;\n    }\n    bool _2735;\n    if (!_2726)\n    {\n        _2735 = _2698.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2735 = _2726;\n    }\n    bool _2742;\n    if (!_2735)\n    {\n        _2742 = _2698.z > 1.0;\n    }\n    else\n    {\n        _2742 = _2735;\n    }\n    if (_2742)\n    {\n        return -1.0;\n    }\n    float _2750;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2750 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2750 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2698.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2698.z - ((_2750 * (1.0 + (0.5 * _2668))) / _2649);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2649;\n    float param_5 = _2649 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2668, 3.0)) * 0.5) / _2649;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3128 = int(fa_shadows[25].x + 0.5);\n    if (_3128 < 1)\n    {\n        return 1.0;\n    }\n    float _3143 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3128 - 1;\n    if (_3143 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3155 = _3128 > 1;\n    bool _3162;\n    if (_3155)\n    {\n        _3162 = _3143 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        ci = 1;\n    }\n    bool _3166 = _3128 > 2;\n    bool _3173;\n    if (_3166)\n    {\n        _3173 = _3143 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3173 = _3166;\n    }\n    if (_3173)\n    {\n        ci = 2;\n    }\n    bool _3177 = _3128 > 3;\n    bool _3184;\n    if (_3177)\n    {\n        _3184 = _3143 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3184 = _3177;\n    }\n    if (_3184)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3195 = min(_3128, 4);\n    float _3236;\n    for (int c = ci; c < _3195; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3215 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3215;\n            break;\n        }\n        if (_3215 < 0.0)\n        {\n            continue;\n        }\n        s = _3215;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3236 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3236 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3255 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3236, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3143 - (fa_shadow_split_at(param_7) - _3255)) / _3255, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3287;\n        if ((ci + 1) < _3128)\n        {\n            _3287 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3287 = 1.0;\n        }\n        s = mix(s, _3287, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _3395 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3401;\n    if (_3395)\n    {\n        _3401 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3401 = _3395;\n    }\n    if (_3401)\n    {\n        float _3415 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3423 = vec4(fa_world_pos, 1.0);\n        float _3429 = dot(fa_mesh_fs_params[28], _3423);\n        if (_3429 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3448 = vec2(dot(fa_mesh_fs_params[26], _3423), dot(fa_mesh_fs_params[27], _3423)) / vec2(_3429);\n            float _3453 = (_3448.x * 0.5) + 0.5;\n            float _3457;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3457 = (_3448.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3457 = 0.5 - (_3448.y * 0.5);\n            }\n            bool _3473 = _3453 >= 0.0;\n            bool _3479;\n            if (_3473)\n            {\n                _3479 = _3453 < 1.0;\n            }\n            else\n            {\n                _3479 = _3473;\n            }\n            bool _3485;\n            if (_3479)\n            {\n                _3485 = _3457 >= 0.0;\n            }\n            else\n            {\n                _3485 = _3479;\n            }\n            bool _3491;\n            if (_3485)\n            {\n                _3491 = _3457 < 1.0;\n            }\n            else\n            {\n                _3491 = _3485;\n            }\n            if (_3491)\n            {\n                vec4 _3516 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3453, _3457) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3519 = _3516.w > 0.5;\n                bool _3535;\n                if (_3519)\n                {\n                    _3535 = abs(_3415 - _3516.x) <= (((0.00200000009499490261077880859375 * _3415) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3535 = _3519;\n                }\n                if (_3535)\n                {\n                    rt_hit = true;\n                    rt_vis = _3516.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3542 = !rt_hit;\n    bool _3549;\n    if (!_3542)\n    {\n        _3549 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3549 = _3542;\n    }\n    if (_3549)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3565;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _3565 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3565 = rt_vis;\n        }\n        return _3565;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _3588 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _3591 = _3588.w > 0.5;\n    bool _3601;\n    if (_3591)\n    {\n        _3601 = abs(d - _3588.x) <= tol;\n    }\n    else\n    {\n        _3601 = _3591;\n    }\n    if (_3601)\n    {\n        best = min(best, mod(floor(_3588.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2808 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2815;\n    if (!_2808)\n    {\n        _2815 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2815 = _2808;\n    }\n    if (_2815)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2828 = fa_light_texel(param);\n    float _2829 = _2828.x;\n    if (_2829 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2838 = int(_2829 + 0.5);\n    int param_1 = _2838;\n    vec4 _2842 = fa_light_texel(param_1);\n    int param_2 = _2838 + 1;\n    vec4 _2847 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2850 = _2842.y;\n    if (_2850 > 0.0)\n    {\n        float _2867 = 1.0 - smoothstep(0.75 * _2850, _2850, length(world - fa_shadows[27].xyz));\n        fade = _2867;\n        if (_2867 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2842.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2891 = (_2838 + 2) + (face * 6);\n    int param_4 = _2891;\n    int param_5 = _2891 + 1;\n    int param_6 = _2891 + 3;\n    vec4 _2905 = fa_light_texel(param_6);\n    int param_7 = _2891 + 4;\n    vec4 _2910 = fa_light_texel(param_7);\n    int param_8 = _2891 + 5;\n    vec4 _2915 = fa_light_texel(param_8);\n    float _2927 = _2915.x * max(dot(_2905, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2932 = clamp(dot(n, l), 0.0, 1.0);\n    float _2955 = clamp(dot(n, _2905.xyz), -1.0, 1.0);\n    float _2974 = min(sqrt(1.0 - (_2955 * _2955)) / max(abs(dot(n, world - lpos)) / max(dot(_2905, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _2977 = _2847.y;\n    float _2979;\n    if (_2977 > 0.0)\n    {\n        _2979 = _2977;\n    }\n    else\n    {\n        _2979 = 1.5 * _2927;\n    }\n    vec4 _2999 = vec4(world + (n * (_2979 * sqrt(1.0 - (_2932 * _2932)))), 1.0);\n    float _3003 = dot(_2905, _2999);\n    float _3006 = _2915.y;\n    if (_3003 < _3006)\n    {\n        return 1.0;\n    }\n    vec2 _3021 = vec2(dot(fa_light_texel(param_4), _2999), dot(fa_light_texel(param_5), _2999)) / vec2(_3003);\n    float _3023 = _3021.x;\n    bool _3026 = _3023 < _2910.x;\n    bool _3035;\n    if (!_3026)\n    {\n        _3035 = _3023 > _2910.z;\n    }\n    else\n    {\n        _3035 = _3026;\n    }\n    bool _3044;\n    if (!_3035)\n    {\n        _3044 = _3021.y < _2910.y;\n    }\n    else\n    {\n        _3044 = _3035;\n    }\n    bool _3053;\n    if (!_3044)\n    {\n        _3053 = _3021.y > _2910.w;\n    }\n    else\n    {\n        _3053 = _3044;\n    }\n    if (_3053)\n    {\n        return 1.0;\n    }\n    float _3059 = _2847.x;\n    float _3061;\n    if (_3059 > 0.0)\n    {\n        _3061 = _3059;\n    }\n    else\n    {\n        _3061 = 1.5 * _2927;\n    }\n    vec2 param_9 = _3021;\n    vec4 param_10 = _2910;\n    float param_11 = _3003 - (_3061 * (1.0 + (0.5 * _2974)));\n    float param_12 = _2927;\n    float param_13 = 1.0;\n    float param_14 = _2915.z * 0.25;\n    float param_15 = (_2927 * min(_2974, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3006, _2915.z);\n    int param_17 = int(_2842.z + 0.5);\n    float param_18 = _2842.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _3621 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3627;\n    if (_3621)\n    {\n        _3627 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3627 = _3621;\n    }\n    bool _3633;\n    if (_3627)\n    {\n        _3633 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3633 = _3627;\n    }\n    if (_3633)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3645 = fa_light_texel(param);\n        float _3646 = _3645.z;\n        if (_3646 > 0.5)\n        {\n            traced = true;\n            float _3659 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3665 = ((0.00200000009499490261077880859375 * _3659) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _3671 = vec4(world, 1.0);\n            float _3676 = dot(fa_mesh_fs_params[28], _3671);\n            if (_3676 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3693 = vec2(dot(fa_mesh_fs_params[26], _3671), dot(fa_mesh_fs_params[27], _3671)) / vec2(_3676);\n                float _3698 = (_3693.x * 0.5) + 0.5;\n                float _3702;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3702 = (_3693.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3702 = 0.5 - (_3693.y * 0.5);\n                }\n                bool _3718 = _3698 >= 0.0;\n                bool _3724;\n                if (_3718)\n                {\n                    _3724 = _3698 < 1.0;\n                }\n                else\n                {\n                    _3724 = _3718;\n                }\n                bool _3730;\n                if (_3724)\n                {\n                    _3730 = _3702 >= 0.0;\n                }\n                else\n                {\n                    _3730 = _3724;\n                }\n                bool _3736;\n                if (_3730)\n                {\n                    _3736 = _3702 < 1.0;\n                }\n                else\n                {\n                    _3736 = _3730;\n                }\n                if (_3736)\n                {\n                    ivec2 _3743 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3754 = clamp(ivec2(vec2(_3698, _3702) * fa_mesh_fs_params[24].zw), ivec2(0), _3743 - ivec2(1));\n                    float _3758;\n                    if (_3646 < 1.5)\n                    {\n                        _3758 = 1.0;\n                    }\n                    else\n                    {\n                        _3758 = (_3646 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3773 = texelFetch(fa_screen_tex_fa_shadow_smp, _3754, 0);\n                    bool _3776 = _3773.w > 0.5;\n                    bool _3786;\n                    if (_3776)\n                    {\n                        _3786 = abs(_3659 - _3773.x) <= _3665;\n                    }\n                    else\n                    {\n                        _3786 = _3776;\n                    }\n                    if (_3786)\n                    {\n                        best = mod(floor(_3773.z / _3758), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3754 + ivec2(-1);\n                        ivec2 param_2 = _3743;\n                        float param_3 = _3659;\n                        float param_4 = _3665;\n                        float param_5 = _3758;\n                        float param_6 = best;\n                        float _3812 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3812;\n                        ivec2 param_7 = _3754 + ivec2(0, -1);\n                        ivec2 param_8 = _3743;\n                        float param_9 = _3659;\n                        float param_10 = _3665;\n                        float param_11 = _3758;\n                        float param_12 = _3812;\n                        float _3827 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3827;\n                        ivec2 param_13 = _3754 + ivec2(1, -1);\n                        ivec2 param_14 = _3743;\n                        float param_15 = _3659;\n                        float param_16 = _3665;\n                        float param_17 = _3758;\n                        float param_18 = _3827;\n                        float _3842 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3842;\n                        ivec2 param_19 = _3754 + ivec2(-1, 0);\n                        ivec2 param_20 = _3743;\n                        float param_21 = _3659;\n                        float param_22 = _3665;\n                        float param_23 = _3758;\n                        float param_24 = _3842;\n                        float _3857 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3857;\n                        ivec2 param_25 = _3754 + ivec2(1, 0);\n                        ivec2 param_26 = _3743;\n                        float param_27 = _3659;\n                        float param_28 = _3665;\n                        float param_29 = _3758;\n                        float param_30 = _3857;\n                        float _3872 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3872;\n                        ivec2 param_31 = _3754 + ivec2(-1, 1);\n                        ivec2 param_32 = _3743;\n                        float param_33 = _3659;\n                        float param_34 = _3665;\n                        float param_35 = _3758;\n                        float param_36 = _3872;\n                        float _3887 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3887;\n                        ivec2 param_37 = _3754 + ivec2(0, 1);\n                        ivec2 param_38 = _3743;\n                        float param_39 = _3659;\n                        float param_40 = _3665;\n                        float param_41 = _3758;\n                        float param_42 = _3887;\n                        float _3902 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _3902;\n                        ivec2 param_43 = _3754 + ivec2(1);\n                        ivec2 param_44 = _3743;\n                        float param_45 = _3659;\n                        float param_46 = _3665;\n                        float param_47 = _3758;\n                        float param_48 = _3902;\n                        float _3917 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _3917;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _3920 = !traced;\n    bool _3927;\n    if (!_3920)\n    {\n        _3927 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _3927 = _3920;\n    }\n    if (_3927)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6079 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6086;\n    if (!_6079)\n    {\n        _6086 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6086 = _6079;\n    }\n    if (_6086)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6099 = fa_light_texel(param);\n    float _6100 = _6099.y;\n    float len = _6100;\n    if (_6100 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6112 = length(world - fa_mesh_fs_params[0].xyz);\n    float _6121 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6112);\n    if (_6121 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6127 = len;\n    float _6130 = min(_6127, 0.89999997615814208984375 * dist);\n    len = _6130;\n    float _6135 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6112);\n    float _6140 = _6135 + (0.5 * _6130);\n    vec3 _6146 = world + (gn * _6135);\n    float _6148 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6209;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6163 = (float(k) + _6148) * 0.083333335816860198974609375;\n        vec3 _6171 = _6146 + (l * (_6163 * len));\n        vec4 _6177 = vec4(_6171, 1.0);\n        float _6182 = dot(fa_mesh_fs_params[28], _6177);\n        if (_6182 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6200 = vec2(dot(fa_mesh_fs_params[26], _6177), dot(fa_mesh_fs_params[27], _6177)) / vec2(_6182);\n        float _6204 = _6200.x * 0.5;\n        float _6205 = _6204 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6209 = (_6200.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6209 = 0.5 - (_6200.y * 0.5);\n        }\n        bool _6225 = _6205 < 0.0;\n        bool _6232;\n        if (!_6225)\n        {\n            _6232 = _6205 >= 1.0;\n        }\n        else\n        {\n            _6232 = _6225;\n        }\n        bool _6239;\n        if (!_6232)\n        {\n            _6239 = _6209 < 0.0;\n        }\n        else\n        {\n            _6239 = _6232;\n        }\n        bool _6246;\n        if (!_6239)\n        {\n            _6246 = _6209 >= 1.0;\n        }\n        else\n        {\n            _6246 = _6239;\n        }\n        if (_6246)\n        {\n            break;\n        }\n        vec4 _6270 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6205, _6209) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6270.w < 0.5)\n        {\n            continue;\n        }\n        float _6288 = (dot(fa_mesh_fs_params[29].xyz, _6171) + fa_mesh_fs_params[29].w) - _6270.x;\n        if ((_6288 > _6135) && (_6288 < _6140))\n        {\n            occ = max(occ, (1.0 - (_6163 * _6163)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6205, 0.5 - _6204), min(_6209, 1.0 - _6209))));\n        }\n    }\n    return 1.0 - (occ * _6121);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _6950 = fa_baked_keep(param);\n    if (_6950 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _6976 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10937 = _6976.color;\n    float _10938 = _6976.attenuation;\n    float _10939 = _6976.shadow;\n    bool _6979 = _6976.type == 0;\n    if (_6979 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _6976.direction;\n        float _6990 = fa_shadow_factor(param_5, param_6);\n        _10939 = _6990;\n        _10937 *= _6990;\n    }\n    else\n    {\n        bool _7001 = _6976.type != 0;\n        bool _7007;\n        if (_7001)\n        {\n            _7007 = _10938 > 0.0;\n        }\n        else\n        {\n            _7007 = _7001;\n        }\n        if (_7007)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _6976.direction;\n            float _7026 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10939 = _7026;\n            _10937 *= _7026;\n        }\n    }\n    bool _7036 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7042;\n    if (_7036)\n    {\n        _7042 = _10938 > 0.0;\n    }\n    else\n    {\n        _7042 = _7036;\n    }\n    if (_7042)\n    {\n        float _7049;\n        if (_6979)\n        {\n            _7049 = 1000000000.0;\n        }\n        else\n        {\n            _7049 = _6976._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _6976.direction;\n        float param_18 = _7049;\n        float _7067 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10939 *= _7067;\n        _10937 *= _7067;\n    }\n    float _7080 = _10938;\n    float _7081 = _7080 * _6950;\n    _10938 = _7081;\n    vec3 _7085 = _10937;\n    vec3 _7086 = _7085 * _6950;\n    _10937 = _7086;\n    return LightSample(_6976.direction, _7086, _7081, _10939, _6976._distance, _6976.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7120 = v - (n * dot(v, n));\n    vec3 t = _7120;\n    float _7124 = dot(_7120, _7120);\n    float l2 = _7124;\n    if (_7124 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7134;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7134 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7134 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7134;\n        l2 = dot(_7134, _7134);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7521;\n    if ((j == 0) || (j == 7))\n    {\n        _7521 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7531;\n        if ((j == 3) || (j == 4))\n        {\n            _7531 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7531 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7521 = _7531;\n    }\n    float _7552;\n    if ((j == 1) || (j == 2))\n    {\n        _7552 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7561;\n        if ((j == 5) || (j == 6))\n        {\n            _7561 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7561 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7552 = _7561;\n    }\n    return (pc + (ex * _7521)) + (ey * _7552);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7169 = dot(a, a);\n    float _7173 = dot(b, b);\n    if ((_7169 < 1.0000000195414813782625560981111e-24) || (_7173 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7187 = a * inversesqrt(_7169);\n    vec3 _7192 = b * inversesqrt(_7173);\n    float _7196 = dot(_7187, _7192);\n    float _7199 = abs(_7196);\n    float g = (((((((((((0.0416471660137176513671875 * _7199) - 0.1924748718738555908203125) * _7199) + 0.4179156124591827392578125) * _7199) - 0.616057217121124267578125) * _7199) + 0.777722418308258056640625) * _7199) - 0.999542415142059326171875) * _7199) + 1.570791721343994140625;\n    if (_7196 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7196 * _7196), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7187, _7192) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7256 = a.z > 0.0;\n    bool _7260 = b.z > 0.0;\n    if (_7256 && _7260)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7256 != _7260)\n        {\n            vec3 _7295 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7295.z = 0.0;\n            if (_7256)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7295;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7295;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7295;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7295;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7344 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7370 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7396 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7422 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7344;\n    vec3 param_1 = _7370;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7370;\n    vec3 param_7 = _7396;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7396;\n    vec3 param_13 = _7422;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7422;\n    vec3 param_19 = _7344;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7590 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7608;\n    for (int k = 0; k < (2 * _7590); k++)\n    {\n        bool _7605 = k >= _7590;\n        if (_7605)\n        {\n            _7608 = k - _7590;\n        }\n        else\n        {\n            _7608 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7590 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7654 = 2 * _7608;\n            int param_4 = _7654 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7654 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7654 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7691 = bvec4(_7605);\n        vec4 param_16 = vec4(_7691.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7691.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7691.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7691.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7702 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7605)\n        {\n            vec2 _11207 = sum;\n            _11207.y = _11207.y + _7702;\n            sum = _11207;\n        }\n        else\n        {\n            vec2 _11210 = sum;\n            _11210.x = _11210.x + _7702;\n            sum = _11210;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7726 = fa_light_base(param);\n    int param_1 = _7726;\n    int param_2 = _7726 + 1;\n    int param_3 = _7726 + 2;\n    int param_4 = _7726 + 4;\n    vec4 _7748 = fa_light_texel(param_4);\n    int param_5 = _7726 + 5;\n    vec4 _7753 = fa_light_texel(param_5);\n    int param_6 = _7726 + 6;\n    vec4 _7758 = fa_light_texel(param_6);\n    float _7759 = _7758.w;\n    vec3 _7764 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7766 = _7759 < 1.5;\n    bool _7773;\n    if (_7766)\n    {\n        _7773 = dot(normalize(fa_light_texel(param_3).xyz), _7764) >= 0.0;\n    }\n    else\n    {\n        _7773 = _7766;\n    }\n    if (_7773)\n    {\n        return vec3(0.0);\n    }\n    bool _7782 = (_7759 > 0.5) && _7766;\n    float _7786 = _7782 ? 1.0539000034332275390625 : 1.0;\n    vec3 _7789 = _7748.xyz;\n    float _7791 = _7748.w;\n    vec3 _7797 = _7753.xyz;\n    float _7799 = _7753.w;\n    vec3 up = _7797 * (_7799 * _7786);\n    float _7805;\n    if (_7782)\n    {\n        _7805 = (3.1415927410125732421875 * _7791) * _7791;\n    }\n    else\n    {\n        _7805 = (4.0 * _7791) * _7799;\n    }\n    if (_7759 > 1.5)\n    {\n        vec3 _7831 = cross(_7789, -_7764);\n        vec3 perp = _7831;\n        float _7835 = dot(_7831, _7831);\n        vec3 _7838;\n        if (_7835 > 1.0000000133514319600180897396058e-10)\n        {\n            _7838 = perp * inversesqrt(_7835);\n        }\n        else\n        {\n            _7838 = _7797;\n        }\n        perp = _7838;\n        up = _7838 * _7799;\n    }\n    float _7859 = max(_7805, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _7869 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _7869;\n    vec3 param_10 = n;\n    vec3 param_11 = _7764;\n    vec3 param_12 = _7869;\n    vec3 param_13 = n;\n    vec3 param_14 = _7789 * (_7791 * _7786);\n    vec3 param_15 = _7869;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _7900 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _7900;\n    vec2 param_21 = _7900 + vec2(64.0, 0.0);\n    vec4 _7910 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7759;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _7922 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _7922.x) + (((f0 * _7910.x) + ((vec3(f90) - f0) * _7910.y)) * _7922.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7764, _7764)) + _7859) / _7859) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5690 = 1.0 / alpha;\n    return ((2.0 + _5690) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5690)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5725 = max(dot(L.nc, l), 0.0);\n    float _5731 = max(dot(L.nc, h), 0.0);\n    float _5740 = ((_5731 * _5731) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5740) * _5740)) * (0.5 / max(mix((2.0 * _5725) * L.coat_ndv, _5725 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5725)) * _5725;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _7959;\n    if (L.sheen_on)\n    {\n        _7959 = L.sheen_scale;\n    }\n    else\n    {\n        _7959 = 1.0;\n    }\n    vec3 result = base * (L.keep * _7959);\n    vec3 _7972 = normalize(l + v);\n    int param = li;\n    vec3 _7983 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _7992 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _7972), 0.0);\n        float param_3 = _7992;\n        float param_4 = ndv;\n        result += ((L.sheen * _7983) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _7992)) * _7992) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _7972;\n        float param_8 = max(dot(v, _7972), 0.0);\n        result += (_7983 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5593 = tdh / at;\n    float _5597 = bdh / ab;\n    float _5609 = ((_5593 * _5593) + (_5597 * _5597)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5609) * _5609);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5793 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5797 = max(_5793 * 0.25, 1.0);\n    float _5819 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5823 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5819) * pow(sqrt(max(1.0 - (_5819 * _5819), 0.0)), _5793)) * (_5793 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5823) * pow(sqrt(max(1.0 - (_5823 * _5823), 0.0)), _5797)) * (_5797 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _5870 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _5883 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _5949 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _5949) * _5949);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_5883 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5870);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _5883;\n        float param_17 = a2;\n        base = diffuse_color + mix((_5883 * ((d_ggx * vis) * 3.1415927410125732421875)) * _5870, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _5870));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _4855 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _4858 = _4855.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_4858 * _4858, exp2((-9.27999973297119140625) * ndv)) * _4858) + _4855.y)) + _4855.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4286 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4293 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4300 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4306 = dot(bx.xyz, d);\n    float _4310 = dot(by.xyz, d);\n    float _4314 = dot(bz.xyz, d);\n    float _4320;\n    if (_4306 > 9.9999999747524270787835121154785e-07)\n    {\n        _4320 = (1.0 - _4286) / _4306;\n    }\n    else\n    {\n        float _4334;\n        if (_4306 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4334 = ((-1.0) - _4286) / _4306;\n        }\n        else\n        {\n            _4334 = 1000000015047466219876688855040.0;\n        }\n        _4320 = _4334;\n    }\n    float tx = _4320;\n    float _4351;\n    if (_4310 > 9.9999999747524270787835121154785e-07)\n    {\n        _4351 = (1.0 - _4293) / _4310;\n    }\n    else\n    {\n        float _4364;\n        if (_4310 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4364 = ((-1.0) - _4293) / _4310;\n        }\n        else\n        {\n            _4364 = 1000000015047466219876688855040.0;\n        }\n        _4351 = _4364;\n    }\n    float ty = _4351;\n    float _4380;\n    if (_4314 > 9.9999999747524270787835121154785e-07)\n    {\n        _4380 = (1.0 - _4300) / _4314;\n    }\n    else\n    {\n        float _4393;\n        if (_4314 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4393 = ((-1.0) - _4300) / _4314;\n        }\n        else\n        {\n            _4393 = 1000000015047466219876688855040.0;\n        }\n        _4380 = _4393;\n    }\n    float _4405 = tx;\n    float _4408 = (_4405 > 0.0) ? _4405 : 1000000015047466219876688855040.0;\n    tx = _4408;\n    float _4409 = ty;\n    float _4412 = (_4409 > 0.0) ? _4409 : 1000000015047466219876688855040.0;\n    ty = _4412;\n    float _4422 = min(_4408, min(_4412, (_4380 > 0.0) ? _4380 : 1000000015047466219876688855040.0));\n    if (_4422 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4438 = (fa_world_pos + (d * _4422)) - posw.xyz;\n    vec3 _4443;\n    if (dot(_4438, _4438) > 1.0000000133514319600180897396058e-10)\n    {\n        _4443 = normalize(_4438);\n    }\n    else\n    {\n        _4443 = d;\n    }\n    return _4443;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4118;\n    if (lv == 0)\n    {\n        _4118 = 0.0;\n    }\n    else\n    {\n        _4118 = res + 2.0;\n    }\n    float _4128;\n    if (lv == 0)\n    {\n        _4128 = 0.0;\n    }\n    else\n    {\n        _4128 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4118, _4128)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4174;\n    if (res > 64.5)\n    {\n        _4174 = 5.0;\n    }\n    else\n    {\n        _4174 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4189 = clamp(rough, 0.0, 1.0) * (_4174 - 1.0);\n    int _4196 = int(min(floor(_4189), _4174 - 2.0));\n    float _4201 = _4189 - float(_4196);\n    vec3 param = d;\n    vec2 _4205 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4196;\n    vec2 param_4 = _4205;\n    vec3 _4215 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4201 < 0.00200000009499490261077880859375)\n    {\n        return _4215;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4196 + 1;\n    vec2 param_8 = _4205;\n    return mix(_4215, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4201));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4469 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4473 = _4469 > 0.0005000000237487256526947021484375;\n    bool _4480;\n    if (_4473)\n    {\n        _4480 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4480 = _4473;\n    }\n    if (_4480)\n    {\n        float _4486 = rough * rough;\n        float _4517 = 0.60000002384185791015625 * _4486;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4486)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4517, 0.0500000007450580596923828125 + _4517, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4486 * 0.60000002384185791015625)) * _4469;\n    }\n    vec4 _4581;\n    vec4 _4602;\n    vec4 _4616;\n    vec4 _4630;\n    vec4 _4644;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4469;\n        bool _4571;\n        if (_4473)\n        {\n            _4571 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4571 = _4473;\n        }\n        bool run = _4571;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4581 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4581 = fa_mesh_fs_params[47];\n            }\n            origin = _4581.xy;\n            res = _4581.z;\n            wgt = _4581.w;\n            run = _4581.w > 0.0;\n            if (t == 1)\n            {\n                _4602 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4602 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4616 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4616 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4630 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4630 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4644 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4644 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4602;\n                vec4 param_2 = _4616;\n                vec4 param_3 = _4630;\n                vec4 param_4 = _4644;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5413 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5413, _5413) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5413), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5441;\n            if (L.aniso >= 0.0)\n            {\n                _5441 = L.b;\n            }\n            else\n            {\n                _5441 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5441, v), _5441), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5472 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5472.x) + (vec3(L.f90) * _5472.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5542 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5542.x) + _5542.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6392 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6396 = fa_xm_origin(param_1);\n    vec2 _6402 = (uv * _6392) - vec2(0.5);\n    vec2 _6405 = fract(_6402);\n    vec2 _6408 = floor(_6402);\n    vec2 param_2 = _6392;\n    vec2 param_3 = _6396;\n    vec2 param_4 = _6408;\n    vec2 param_5 = _6392;\n    vec2 param_6 = _6396;\n    vec2 param_7 = _6408 + vec2(1.0, 0.0);\n    vec2 param_8 = _6392;\n    vec2 param_9 = _6396;\n    vec2 param_10 = _6408 + vec2(0.0, 1.0);\n    vec2 param_11 = _6392;\n    vec2 param_12 = _6396;\n    vec2 param_13 = _6408 + vec2(1.0);\n    vec3 _6450 = vec3(_6405.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6450), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6450), vec3(_6405.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6469 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6473 = clamp(lod, 0.0, _6469);\n    int _6477 = int(floor(_6473));\n    int param = _6477;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6487 = float(_6477);\n    float _6488 = _6473 - _6487;\n    bool _6490 = _6488 > 0.001000000047497451305389404296875;\n    bool _6497;\n    if (_6490)\n    {\n        _6497 = _6487 < _6469;\n    }\n    else\n    {\n        _6497 = _6490;\n    }\n    if (_6497)\n    {\n        int param_2 = _6477 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6488));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6523 = fa_env_brdf(param, param_1);\n    vec3 _6547 = ((vec3(1.0) - clamp((f0 * _6523.x) + (vec3(f90) * _6523.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6547;\n    float _6553 = max(s.thickness, 0.0);\n    bool _6558 = _6553 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6558)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6553);\n    }\n    bool _6583 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6589;\n    if (_6583)\n    {\n        _6589 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6589 = _6583;\n    }\n    bool _6596;\n    if (!_6589)\n    {\n        _6596 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6596 = _6589;\n    }\n    if (_6596)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6611 = vec4(fa_world_pos, 1.0);\n    float _6616 = dot(fa_mesh_fs_params[28], _6611);\n    vec2 uv0 = vec2(0.5);\n    if (_6616 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6634 = vec2(dot(fa_mesh_fs_params[26], _6611), dot(fa_mesh_fs_params[27], _6611)) / vec2(_6616);\n        float _6642;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6642 = (_6634.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6642 = 0.5 - (_6634.y * 0.5);\n        }\n        uv0 = vec2((_6634.x * 0.5) + 0.5, _6642);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6663 = fa_xm_size(param_2);\n        vec2 _6671 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6663);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6671), 0).w > 0.5)\n        {\n            int _6691 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6714 = abs(dx) > _6691;\n                    bool _6722;\n                    if (!_6714)\n                    {\n                        _6722 = abs(dy) > _6691;\n                    }\n                    else\n                    {\n                        _6722 = _6714;\n                    }\n                    if (_6722)\n                    {\n                        continue;\n                    }\n                    vec4 _6743 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6671 + vec2(float(dx), float(dy)), vec2(0.0), _6663 - vec2(1.0))), 0);\n                    if (_6743.w > 0.5)\n                    {\n                        acc += _6743.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6547 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6558)\n    {\n        vec4 _6791 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6553), 1.0);\n        float _6796 = dot(fa_mesh_fs_params[28], _6791);\n        uv = vec2(0.5);\n        if (_6796 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6813 = vec2(dot(fa_mesh_fs_params[26], _6791), dot(fa_mesh_fs_params[27], _6791)) / vec2(_6796);\n            float _6821;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6821 = (_6813.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6821 = 0.5 - (_6813.y * 0.5);\n            }\n            uv = vec2((_6813.x * 0.5) + 0.5, _6821);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3315 = int(fa_shadows[25].x + 0.5);\n    float _3325 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _3330 = _3315 > 0;\n    bool _3339;\n    if (_3330)\n    {\n        int param = _3315 - 1;\n        _3339 = _3325 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3339 = _3330;\n    }\n    if (_3339)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3345 = _3315 > 1;\n        bool _3352;\n        if (_3345)\n        {\n            _3352 = _3325 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3352 = _3345;\n        }\n        if (_3352)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3358 = _3315 > 2;\n        bool _3365;\n        if (_3358)\n        {\n            _3365 = _3325 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3365 = _3358;\n        }\n        if (_3365)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3371 = _3315 > 3;\n        bool _3378;\n        if (_3371)\n        {\n            _3378 = _3325 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3378 = _3371;\n        }\n        if (_3378)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8144 = ivec2(frag) & ivec2(3);\n    int _8147 = _8144.x;\n    int _8150 = _8144.y;\n    int _8151 = _8150 & 1;\n    int _8164 = _8150 >> 1;\n    return (float((4 * ((2 * ((_8147 & 1) ^ _8151)) + _8151)) + ((2 * ((_8147 >> 1) ^ _8164)) + _8164)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8187 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8187)\n    {\n        vec3 param = c;\n        vec3 _8192 = fa_linear_to_srgb(param);\n        c = _8192;\n    }\n    float _8197 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8202;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        vec2 param_1 = gl_FragCoord.xy;\n        _8202 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8202 = 0.5;\n    }\n    c = floor((c * _8197) + vec3(_8202)) / vec3(_8197);\n    if (_8187)\n    {\n        vec3 param_2 = c;\n        vec3 _8228 = fa_srgb_to_linear(param_2);\n        c = _8228;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_inst_load();\n    vec3 _10458 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10458 = -_10458;\n    }\n    vec2 param = fa_uv;\n    vec2 _9728 = fa_retro_uv(param);\n    vec3 _9738 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing);\n    Surface _9746 = fa_standard_surface(param_2);\n    vec3 _10489 = _9746.albedo;\n    float _10490 = _9746.alpha;\n    vec3 _10491 = _9746.normal;\n    float _10492 = _9746.metallic;\n    float _10493 = _9746.roughness;\n    float _10494 = _9746.occlusion;\n    vec3 _10495 = _9746.emission;\n    float _10496 = _9746.clearcoat;\n    float _10497 = _9746.clearcoat_roughness;\n    vec3 _10498 = _9746.sheen_color;\n    float _10499 = _9746.sheen_roughness;\n    float _10500 = _9746.anisotropy;\n    float _10501 = _9746.anisotropy_rotation;\n    float _10502 = _9746.specular;\n    float _10503 = _9746.ior;\n    vec3 _10504 = _9746.specular_color;\n    float _10505 = _9746.transmission;\n    float _10506 = _9746.thickness;\n    vec3 _10507 = _9746.attenuation_color;\n    float _10508 = _9746.attenuation_distance;\n    float _10509 = _9746.hair;\n    float _10510 = _9746.hair_shift;\n    float _10511 = _9746.hair_secondary_shift;\n    vec3 _10512 = _9746.hair_secondary_color;\n    float _10513 = _9746.hair_wrap;\n    vec2 _10514 = _9746.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing);\n    Surface param_4 = _9746;\n    surface(param_3, param_4);\n    _10489 = param_4.albedo;\n    _10490 = param_4.alpha;\n    _10491 = param_4.normal;\n    _10492 = param_4.metallic;\n    _10493 = param_4.roughness;\n    _10494 = param_4.occlusion;\n    _10495 = param_4.emission;\n    _10496 = param_4.clearcoat;\n    _10497 = param_4.clearcoat_roughness;\n    _10498 = param_4.sheen_color;\n    _10499 = param_4.sheen_roughness;\n    _10500 = param_4.anisotropy;\n    _10501 = param_4.anisotropy_rotation;\n    _10502 = param_4.specular;\n    _10503 = param_4.ior;\n    _10504 = param_4.specular_color;\n    _10505 = param_4.transmission;\n    _10506 = param_4.thickness;\n    _10507 = param_4.attenuation_color;\n    _10508 = param_4.attenuation_distance;\n    _10509 = param_4.hair;\n    _10510 = param_4.hair_shift;\n    _10511 = param_4.hair_secondary_shift;\n    _10512 = param_4.hair_secondary_color;\n    _10513 = param_4.hair_wrap;\n    _10514 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10458;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10489 = param_7;\n    _10491 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514);\n        vec3 param_10 = _10458;\n        fa_apply_weather(param_9, param_10);\n        _10489 = param_9.albedo;\n        _10490 = param_9.alpha;\n        _10491 = param_9.normal;\n        _10492 = param_9.metallic;\n        _10493 = param_9.roughness;\n        _10494 = param_9.occlusion;\n        _10495 = param_9.emission;\n        _10496 = param_9.clearcoat;\n        _10497 = param_9.clearcoat_roughness;\n        _10498 = param_9.sheen_color;\n        _10499 = param_9.sheen_roughness;\n        _10500 = param_9.anisotropy;\n        _10501 = param_9.anisotropy_rotation;\n        _10502 = param_9.specular;\n        _10503 = param_9.ior;\n        _10504 = param_9.specular_color;\n        _10505 = param_9.transmission;\n        _10506 = param_9.thickness;\n        _10507 = param_9.attenuation_color;\n        _10508 = param_9.attenuation_distance;\n        _10509 = param_9.hair;\n        _10510 = param_9.hair_shift;\n        _10511 = param_9.hair_secondary_shift;\n        _10512 = param_9.hair_secondary_color;\n        _10513 = param_9.hair_wrap;\n        _10514 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10489;\n    }\n    else\n    {\n        vec3 _9798 = normalize(_10491);\n        float _9805 = clamp(_10492, 0.0, 1.0);\n        float _9809 = clamp(_10493, 0.0500000007450580596923828125, 1.0);\n        float _9813 = _9809 * _9809;\n        float _9817 = _9813 * _9813;\n        float _9822 = max(dot(_9798, _9738), 9.9999997473787516355514526367188e-05);\n        float _9828 = 1.0 - _9805;\n        float _9829 = clamp(_10505, 0.0, 1.0) * _9828;\n        vec3 _9838 = (_10489 * _9828) * (1.0 - _9829);\n        vec3 _9845 = mix(vec3(0.039999999105930328369140625), _10489, vec3(_9805));\n        vec3 f0 = _9845;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _10458, fa_world_tangent, _9728, fa_vertex_color, _9738, gl_FrontFacing);\n        Surface param_12 = Surface(_10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514);\n        vec3 param_13 = _9798;\n        vec3 param_14 = _9738;\n        float param_15 = _9805;\n        float param_16 = _9809;\n        vec3 param_17 = _9845;\n        FaLayers _9861 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _9798;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _9838) * _10494;\n        if (_9861.on)\n        {\n            lit *= _9861.base_scale;\n        }\n        int _9883 = fa_cl_ndir + fa_cl_local;\n        float _9948;\n        for (int ln = 0; ln < _9883; ln++)\n        {\n            int param_19 = ln;\n            int _9896 = fa_cl_light(param_19);\n            int param_20 = _9896;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            int param_21 = _9896;\n            vec3 param_22 = fa_world_pos;\n            vec3 param_23 = _10458;\n            LightSample _9912 = fa_light_shadowed(param_21, param_22, param_23);\n            float _9920 = max(dot(_9798, _9912.direction), 0.0);\n            float _9926 = _9912.attenuation * _9912.shadow;\n            vec3 _9931 = normalize(_9912.direction + _9738);\n            float _9936 = max(dot(_9798, _9931), 0.0);\n            float _9941 = max(dot(_9738, _9931), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_9861.on)\n                {\n                    _9948 = _9861.f90;\n                }\n                else\n                {\n                    _9948 = 1.0;\n                }\n                int param_24 = _9896;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _9798;\n                vec3 param_27 = _9738;\n                vec3 param_28 = _9838;\n                vec3 param_29 = f0;\n                float param_30 = _9948;\n                float param_31 = _9809;\n                float param_32 = _9822;\n                float param_33 = _9926;\n                vec3 area = fa_area_shade(param_24, param_25, param_26, param_27, param_28, param_29, param_30, param_31, param_32, param_33);\n                if (_9861.on)\n                {\n                    FaLayers param_34 = _9861;\n                    vec3 param_35 = area;\n                    int param_36 = _9896;\n                    vec3 param_37 = _9798;\n                    vec3 param_38 = _9738;\n                    vec3 param_39 = _9912.direction;\n                    float param_40 = _9822;\n                    float param_41 = _9926;\n                    area = fa_area_layers(param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_9861.on)\n                {\n                    FaLayers param_42 = _9861;\n                    vec3 param_43 = _9838;\n                    vec3 param_44 = f0;\n                    vec3 param_45 = _9798;\n                    vec3 param_46 = _9738;\n                    vec3 param_47 = _9912.direction;\n                    vec3 param_48 = _9931;\n                    float param_49 = _9920;\n                    float param_50 = _9822;\n                    float param_51 = _9936;\n                    float param_52 = _9941;\n                    float param_53 = _9813;\n                    float param_54 = _9817;\n                    int param_55 = _9896;\n                    lit += (fa_layers_light(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54) * ((fa_light_rgb(param_55) * fa_light_tint) * _9926));\n                }\n                else\n                {\n                    float _10050 = ((_9936 * _9936) * (_9817 - 1.0)) + 1.0;\n                    int param_56 = _9896;\n                    lit += (((_9838 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _9941, 5.0))) * (((_9817 / ((3.1415927410125732421875 * _10050) * _10050)) * (0.5 / max(mix((2.0 * _9920) * _9822, _9920 + _9822, _9813), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _9920))) * (fa_light_rgb(param_56) * fa_light_tint)) * (_9920 * _9926));\n                }\n            }\n        }\n        FaLayers param_57 = _9861;\n        vec3 param_58 = _9798;\n        vec3 param_59 = _9738;\n        vec3 param_60 = f0;\n        float param_61 = _9809;\n        float param_62 = _10494;\n        lit += fa_layers_ibl(param_57, param_58, param_59, param_60, param_61, param_62);\n        if (_9829 > 0.0)\n        {\n            float _10129;\n            if (_9861.on)\n            {\n                _10129 = _9861.f90;\n            }\n            else\n            {\n                _10129 = 1.0;\n            }\n            float _10137;\n            if (_9861.on)\n            {\n                _10137 = _9861.base_scale;\n            }\n            else\n            {\n                _10137 = 1.0;\n            }\n            Surface param_63 = Surface(_10489, _10490, _10491, _10492, _10493, _10494, _10495, _10496, _10497, _10498, _10499, _10500, _10501, _10502, _10503, _10504, _10505, _10506, _10507, _10508, _10509, _10510, _10511, _10512, _10513, _10514);\n            vec3 param_64 = _9798;\n            vec3 param_65 = _9738;\n            float param_66 = _9809;\n            vec3 param_67 = f0;\n            float param_68 = _10129;\n            float param_69 = _10137;\n            float param_70 = _9829;\n            float param_71 = fa_tr_blend;\n            vec3 _10161 = fa_transmitted(param_63, param_64, param_65, param_66, param_67, param_68, param_69, param_70, param_71);\n            fa_tr_blend = param_71;\n            lit += _10161;\n        }\n        result = lit;\n    }\n    vec3 _10168 = result;\n    vec3 _10169 = _10168 + _10495;\n    result = _10169;\n    vec3 param_72 = _10169;\n    vec3 param_73 = fa_world_pos;\n    result = fa_shadow_debug(param_72, param_73);\n    bool _10178 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10185;\n    if (!_10178)\n    {\n        _10185 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10185 = _10178;\n    }\n    if (_10185)\n    {\n        vec3 _10194 = fa_world_pos - fa_mesh_fs_params[0].xyz;\n        float _10200 = dot(_10194, fa_mesh_fs_params[9].xyz);\n        bool _10204 = fa_mesh_fs_params[9].w > 0.5;\n        float _10205;\n        if (_10204)\n        {\n            _10205 = _10200;\n        }\n        else\n        {\n            _10205 = length(_10194);\n        }\n        float _10217 = _10205 - fa_mesh_fs_params[8].x;\n        if (_10217 > 0.0)\n        {\n            float _10226 = fa_mesh_fs_params[7].w * _10217;\n            float tau = _10226 * _10226;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10242;\n                if (_10204)\n                {\n                    _10242 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10200);\n                }\n                else\n                {\n                    _10242 = fa_mesh_fs_params[0].y;\n                }\n                float _10263 = mix(_10242, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10205, 0.0, 1.0));\n                float _10267 = fa_world_pos.y - _10263;\n                float _10272 = _10263 - fa_mesh_fs_params[8].z;\n                float _10277 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10280 = _10272 <= 0.0;\n                bool _10281 = !_10280;\n                bool _10287;\n                if (_10281)\n                {\n                    _10287 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10287 = _10280;\n                }\n                float _10288;\n                if (_10287)\n                {\n                    _10288 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10288 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10272, 80.0));\n                }\n                bool _10315;\n                if (_10281)\n                {\n                    _10315 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10315 = _10280;\n                }\n                float _10316;\n                if (_10315)\n                {\n                    _10316 = fa_mesh_fs_params[8].y * _10272;\n                }\n                else\n                {\n                    _10316 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10272, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10341 = _10277 <= 0.0;\n                bool _10348;\n                if (!_10341)\n                {\n                    _10348 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10348 = _10341;\n                }\n                float _10349;\n                if (_10348)\n                {\n                    _10349 = fa_mesh_fs_params[8].y * _10277;\n                }\n                else\n                {\n                    _10349 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10277, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _10376;\n                if (abs(_10267) < 0.001000000047497451305389404296875)\n                {\n                    _10376 = _10288;\n                }\n                else\n                {\n                    _10376 = (_10349 - _10316) / _10267;\n                }\n                tau += (_10217 * max(_10376, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10205 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _10429 = 1.0 - fa_tr_blend;\n        result /= vec3(_10429);\n        _10490 *= _10429;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_74 = result;\n        vec3 _10446 = fa_retro_depth(param_74);\n        result = _10446;\n    }\n    fa_frag_color = vec4(result, _10490);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_68",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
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
            "inst_name": "_2356",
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
            "inst_name": "_8060",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _353 = int(fa_skin[0].y);\n    if (_353 < 0)\n    {\n        return;\n    }\n    int param = _353;\n    vec4 _362 = fa_pal_texel(param);\n    int _368 = min(int(_362.x), 64);\n    int _372 = int(_362.y);\n    int _377 = max(int(_362.z), 1);\n    int _381 = int(_362.w);\n    int _384 = _381 & 1;\n    int _385 = 1 + _384;\n    int _389 = _385 + ((_381 >> 1) & 1);\n    if (gl_VertexID >= _372)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _429;\n    for (int i = 0; i < _368; i++)\n    {\n        int param_1 = (_353 + 1) + (i >> 1);\n        vec4 _424 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _429 = _424.xy;\n        }\n        else\n        {\n            _429 = _424.zw;\n        }\n        int _447 = ((int(_429.x) * _372) + gl_VertexID) * _389;\n        int param_2 = _447;\n        int param_3 = _377;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _429.y);\n        if (shading)\n        {\n            if (_384 != 0)\n            {\n                int param_4 = _447 + 1;\n                int param_5 = _377;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _429.y);\n            }\n            if ((_381 & 2) != 0)\n            {\n                int param_6 = _447 + _385;\n                int param_7 = _377;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _429.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _506 = tangent;\n    vec3 _508 = _506.xyz + dt;\n    tangent.x = _508.x;\n    tangent.y = _508.y;\n    tangent.z = _508.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _540 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _712 = _540.uv;\n    VertexData param_6 = _540;\n    vertex(param_6);\n    _712 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _573 = fa_retro_snap(param_7);\n    vec2 param_8 = _712;\n    vec4 param_9 = _573;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _573;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_350",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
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
            "inst_name": "_2356",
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
            "inst_name": "_8060",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _160 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_160 >> 16) & 255), float((_160 >> 8) & 255), float(_160 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _360 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _360;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _360 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _360 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _221 = cross(model[1].xyz, model[2].xyz);\n    float _225 = (dot(model[0].xyz, _221) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_221 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _225, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _225), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _454 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _622 = _454.uv;\n    VertexData param_6 = _454;\n    vertex(param_6);\n    _622 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _487 = fa_retro_snap(param_7);\n    vec2 param_8 = _622;\n    vec4 param_9 = _487;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _487;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _580 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _580;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 3,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_skin",
            "inst_name": "_331",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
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
            "inst_name": "_2356",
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
            "inst_name": "_8060",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 7) out vec3 fa_lm;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _179 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_179 >> 16) & 255), float((_179 >> 8) & 255), float(_179 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _478 = int(fa_skin[0].y);\n    if (_478 < 0)\n    {\n        return;\n    }\n    int param = _478;\n    vec4 _487 = fa_pal_texel(param);\n    int _493 = min(int(_487.x), 64);\n    int _497 = int(_487.y);\n    int _502 = max(int(_487.z), 1);\n    int _506 = int(_487.w);\n    int _509 = _506 & 1;\n    int _510 = 1 + _509;\n    int _514 = _510 + ((_506 >> 1) & 1);\n    if (gl_VertexID >= _497)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _554;\n    for (int i = 0; i < _493; i++)\n    {\n        int param_1 = (_478 + 1) + (i >> 1);\n        vec4 _549 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _554 = _549.xy;\n        }\n        else\n        {\n            _554 = _549.zw;\n        }\n        int _572 = ((int(_554.x) * _497) + gl_VertexID) * _514;\n        int param_2 = _572;\n        int param_3 = _502;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _554.y);\n        if (shading)\n        {\n            if (_509 != 0)\n            {\n                int param_4 = _572 + 1;\n                int param_5 = _502;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _554.y);\n            }\n            if ((_506 & 2) != 0)\n            {\n                int param_6 = _572 + _510;\n                int param_7 = _502;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _554.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _631 = tangent;\n    vec3 _633 = _631.xyz + dt;\n    tangent.x = _633.x;\n    tangent.y = _633.y;\n    tangent.z = _633.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _379 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _379;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _379 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _379 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _107 = fa_mesh_vs_params[11].x > 0.0;\n    bool _114;\n    if (_107)\n    {\n        _114 = p.w > 0.0;\n    }\n    else\n    {\n        _114 = _107;\n    }\n    if (_114)\n    {\n        vec2 _128 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _129 = p;\n        float _132 = p.w;\n        float _143 = p.w;\n        vec2 _144 = (floor(((_129.xy / vec2(_132)) * _128) + vec2(0.5)) / _128) * _143;\n        p.x = _144.x;\n        p.y = _144.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _156;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _156 = uv * p.w;\n    }\n    else\n    {\n        _156 = uv;\n    }\n    return _156;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _665 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _848 = _665.uv;\n    VertexData param_6 = _665;\n    vertex(param_6);\n    _848 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 _698 = fa_retro_snap(param_7);\n    vec2 param_8 = _848;\n    vec4 param_9 = _698;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = _698;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _811 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _811;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_350",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_694",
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
            "inst_name": "_2356",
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
            "inst_name": "_8060",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _646 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _646 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 _419 = fa_retro_snap(param_7);\n    vec2 param_8 = _646;\n    vec4 param_9 = _419;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = _419;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[60];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _239;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _239 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _239 = uv;\n    }\n    return _239;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _217 = fa_linear_to_srgb(param);\n        c = _217;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _226 = fa_srgb_to_linear(param_1);\n            c = _226;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _68;\n    if (i.front_facing)\n    {\n        _68 = i.world_normal;\n    }\n    else\n    {\n        _68 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_68 * dot(_68, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_68, _92) * i.world_tangent.w) * m.y)) + (_68 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _291 = fa_tex_fix(param_2, param_3);\n    vec4 _972 = base_t;\n    _972.x = _291.x;\n    _972.y = _291.y;\n    _972.z = _291.z;\n    base_t = _972;\n    vec4 _307 = (_972 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _915 = i.world_normal;\n    vec2 _938 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _345 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_345 * 2.0) - vec3(1.0);\n        bool _353 = fa_mesh_fs_params[57].w > 0.5;\n        bool _360;\n        if (_353)\n        {\n            _360 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _360 = _353;\n        }\n        if (_360)\n        {\n            _938 = m.xy;\n        }\n        else\n        {\n            vec3 _369 = m;\n            vec2 _371 = _369.xy * fa_mesh_fs_params[6].x;\n            vec3 _980 = _369;\n            _980.x = _371.x;\n            _980.y = _371.y;\n            m = _980;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _980;\n            _915 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _402 = fa_tex_fix(param_12, param_13);\n    vec4 _983 = mrt;\n    _983.x = _402.x;\n    _983.y = _402.y;\n    _983.z = _402.z;\n    mrt = _983;\n    vec4 _434 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _434.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _446 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _478 = fa_tex_fix(param_20, param_21);\n    float _920 = fa_mesh_fs_params[20].x;\n    float _921 = fa_mesh_fs_params[20].y;\n    float _924 = fa_mesh_fs_params[20].z;\n    float _923 = fa_mesh_fs_params[21].w;\n    float _926 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _920 *= _446.y;\n            _921 *= _446.z;\n            _923 *= _434.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _924 *= mrt.x;\n            _926 *= mrt.w;\n        }\n    }\n    return Surface(_307.xyz, _307.w, _915, clamp(fa_mesh_fs_params[5].x * _402.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _402.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_446.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _478), _920, _921, fa_mesh_fs_params[21].xyz, _923, _924, fa_mesh_fs_params[20].w, _926, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _938);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_inst_load();\n    vec3 _786 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _786 = -_786;\n    }\n    vec2 param = fa_uv;\n    vec2 _638 = fa_retro_uv(param);\n    vec3 _648 = normalize(fa_mesh_fs_params[0].xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _786, fa_world_tangent, _638, fa_vertex_color, _648, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _663 = normalize(param_3.normal);\n    vec3 _678 = normalize(vec3(dot(fa_pre_r0, _663), dot(fa_pre_r1, _663), dot(fa_pre_r2, _663)));\n    float _690 = _678.z;\n    vec2 e = _678.xy / vec2((abs(_678.x) + abs(_678.y)) + abs(_690));\n    if (_690 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _733 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _740;\n    if (_733)\n    {\n        _740 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _740 = _733;\n    }\n    if (_740)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_86",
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
            "inst_name": "_147",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _378 = int(fa_skin[0].y);\n    if (_378 < 0)\n    {\n        return;\n    }\n    int param = _378;\n    vec4 _387 = fa_pal_texel(param);\n    int _393 = min(int(_387.x), 64);\n    int _397 = int(_387.y);\n    int _402 = max(int(_387.z), 1);\n    int _406 = int(_387.w);\n    int _409 = _406 & 1;\n    int _410 = 1 + _409;\n    int _414 = _410 + ((_406 >> 1) & 1);\n    if (gl_VertexID >= _397)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _454;\n    for (int i = 0; i < _393; i++)\n    {\n        int param_1 = (_378 + 1) + (i >> 1);\n        vec4 _449 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _454 = _449.xy;\n        }\n        else\n        {\n            _454 = _449.zw;\n        }\n        int _472 = ((int(_454.x) * _397) + gl_VertexID) * _414;\n        int param_2 = _472;\n        int param_3 = _402;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _454.y);\n        if (shading)\n        {\n            if (_409 != 0)\n            {\n                int param_4 = _472 + 1;\n                int param_5 = _402;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _454.y);\n            }\n            if ((_406 & 2) != 0)\n            {\n                int param_6 = _472 + _410;\n                int param_7 = _402;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _454.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _531 = tangent;\n    vec3 _533 = _531.xyz + dt;\n    tangent.x = _533.x;\n    tangent.y = _533.y;\n    tangent.z = _533.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _560 = fa_pal_texel(param);\n    int _565 = min(int(_560.x), 64);\n    int _569 = int(_560.y);\n    int _574 = max(int(_560.z), 1);\n    int _578 = int(_560.w);\n    int _586 = (1 + (_578 & 1)) + ((_578 >> 1) & 1);\n    if (gl_VertexID >= _569)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _617;\n    for (int i = 0; i < _565; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _612 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _617 = _612.xy;\n        }\n        else\n        {\n            _617 = _612.zw;\n        }\n        int param_2 = ((int(_617.x) * _569) + gl_VertexID) * _586;\n        int param_3 = _574;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _617.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _653 = int(fa_skin[0].z);\n    if (_653 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _653;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _763;\n    if (has_prev)\n    {\n        _763 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _763 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _778 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1057 = _778.uv;\n    VertexData param_6 = _778;\n    vertex(param_6);\n    _1057 = param_6.uv;\n    mat4 _786 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _793 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _793;\n    vec4 _814 = fa_retro_snap(param_7);\n    vec2 param_8 = _1057;\n    vec4 param_9 = _814;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_786 * _793).z;\n    fa_pre_r0 = vec3(_786[0].x, _786[1].x, _786[2].x);\n    fa_pre_r1 = vec3(_786[0].y, _786[1].y, _786[2].y);\n    fa_pre_r2 = vec3(_786[0].z, _786[1].z, _786[2].z);\n    gl_Position = _814;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_763)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _793).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_116",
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
            "inst_name": "_375",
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
            "inst_name": "_759",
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
            "inst_name": "_147",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _185 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_185 >> 16) & 255), float((_185 >> 8) & 255), float(_185 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _387 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _387;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _387 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _387 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _113 = fa_mesh_vs_params[11].x > 0.0;\n    bool _120;\n    if (_113)\n    {\n        _120 = p.w > 0.0;\n    }\n    else\n    {\n        _120 = _113;\n    }\n    if (_120)\n    {\n        vec2 _134 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _135 = p;\n        float _138 = p.w;\n        float _149 = p.w;\n        vec2 _150 = (floor(((_135.xy / vec2(_138)) * _134) + vec2(0.5)) / _134) * _149;\n        p.x = _150.x;\n        p.y = _150.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _162;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _162 = uv * p.w;\n    }\n    else\n    {\n        _162 = uv;\n    }\n    return _162;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _507 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _507;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _507 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _507 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _847 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _847;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _649;\n    if (has_prev)\n    {\n        _649 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _649 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _664 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _952 = _664.uv;\n    VertexData param_6 = _664;\n    vertex(param_6);\n    _952 = param_6.uv;\n    mat4 _672 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _679 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _679;\n    vec4 _700 = fa_retro_snap(param_7);\n    vec2 param_8 = _952;\n    vec4 param_9 = _700;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_672 * _679).z;\n    fa_pre_r0 = vec3(_672[0].x, _672[1].x, _672[2].x);\n    fa_pre_r1 = vec3(_672[0].y, _672[1].y, _672[2].y);\n    fa_pre_r2 = vec3(_672[0].z, _672[1].z, _672[2].z);\n    gl_Position = _700;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_649)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _679).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _907 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _907;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_106",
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
            "inst_name": "_359",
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
            "inst_name": "_645",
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
            "inst_name": "_147",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in vec4 fa_joints;\nlayout(location = 10) in vec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _209 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_209 >> 16) & 255), float((_209 >> 8) & 255), float(_209 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _630 = int(fa_skin[0].y);\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    vec4 _639 = fa_pal_texel(param);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (gl_VertexID >= _649)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + gl_VertexID) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _783 = tangent;\n    vec3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _411 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _411;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _411 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _411 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _137 = fa_mesh_vs_params[11].x > 0.0;\n    bool _144;\n    if (_137)\n    {\n        _144 = p.w > 0.0;\n    }\n    else\n    {\n        _144 = _137;\n    }\n    if (_144)\n    {\n        vec2 _158 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _159 = p;\n        float _162 = p.w;\n        float _173 = p.w;\n        vec2 _174 = (floor(((_159.xy / vec2(_162)) * _158) + vec2(0.5)) / _158) * _173;\n        p.x = _174.x;\n        p.y = _174.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _186;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _186 = uv * p.w;\n    }\n    else\n    {\n        _186 = uv;\n    }\n    return _186;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _531 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _531;\n        r0 += (fa_prev_pal_texel(param) * weights[i]);\n        int param_1 = _531 + 1;\n        r1 += (fa_prev_pal_texel(param_1) * weights[i]);\n        int param_2 = _531 + 2;\n        r2 += (fa_prev_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _812 = fa_pal_texel(param);\n    int _817 = min(int(_812.x), 64);\n    int _821 = int(_812.y);\n    int _826 = max(int(_812.z), 1);\n    int _830 = int(_812.w);\n    int _838 = (1 + (_830 & 1)) + ((_830 >> 1) & 1);\n    if (gl_VertexID >= _821)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _869;\n    for (int i = 0; i < _817; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _864 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _869 = _864.xy;\n        }\n        else\n        {\n            _869 = _864.zw;\n        }\n        int param_2 = ((int(_869.x) * _821) + gl_VertexID) * _838;\n        int param_3 = _826;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _869.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _905 = int(fa_skin[0].z);\n    if (_905 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = _905;\n    int param_1 = int(fa_skin[0].y);\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1207 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1207) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1010;\n    if (has_prev)\n    {\n        _1010 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1010 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1025 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1330 = _1025.uv;\n    VertexData param_6 = _1025;\n    vertex(param_6);\n    _1330 = param_6.uv;\n    mat4 _1033 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1040 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 param_7 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1040;\n    vec4 _1061 = fa_retro_snap(param_7);\n    vec2 param_8 = _1330;\n    vec4 param_9 = _1061;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1033 * _1040).z;\n    fa_pre_r0 = vec3(_1033[0].x, _1033[1].x, _1033[2].x);\n    fa_pre_r1 = vec3(_1033[0].y, _1033[1].y, _1033[2].y);\n    fa_pre_r2 = vec3(_1033[0].z, _1033[1].z, _1033[2].z);\n    gl_Position = _1061;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1010)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1040).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    vec4 param_3 = fa_joints;\n    vec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1289 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1289;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_130",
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
            "inst_name": "_383",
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
            "inst_name": "_1006",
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
            "inst_name": "_147",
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
            "size": 960,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_234",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _62 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_62 >> 16) & 255), float((_62 >> 8) & 255), float(_62 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _126 = cross(model[1].xyz, model[2].xyz);\n    float _131 = (dot(model[0].xyz, _126) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_126 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _131, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _131), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_184",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _276 = int(fa_skin[0].y);\n    if (_276 < 0)\n    {\n        return;\n    }\n    int param = _276;\n    vec4 _285 = fa_pal_texel(param);\n    int _291 = min(int(_285.x), 64);\n    int _295 = int(_285.y);\n    int _300 = max(int(_285.z), 1);\n    int _304 = int(_285.w);\n    int _307 = _304 & 1;\n    int _308 = 1 + _307;\n    int _312 = _308 + ((_304 >> 1) & 1);\n    if (gl_VertexID >= _295)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _352;\n    for (int i = 0; i < _291; i++)\n    {\n        int param_1 = (_276 + 1) + (i >> 1);\n        vec4 _347 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _352 = _347.xy;\n        }\n        else\n        {\n            _352 = _347.zw;\n        }\n        int _370 = ((int(_352.x) * _295) + gl_VertexID) * _312;\n        int param_2 = _370;\n        int param_3 = _300;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _352.y);\n        if (shading)\n        {\n            if (_307 != 0)\n            {\n                int param_4 = _370 + 1;\n                int param_5 = _300;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _352.y);\n            }\n            if ((_304 & 2) != 0)\n            {\n                int param_6 = _370 + _308;\n                int param_7 = _300;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _352.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _429 = tangent;\n    vec3 _431 = _429.xyz + dt;\n    tangent.x = _431.x;\n    tangent.y = _431.y;\n    tangent.z = _431.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_207",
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
            "inst_name": "_272",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _283 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _283;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _283 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _283 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _72 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_72 >> 16) & 255), float((_72 >> 8) & 255), float(_72 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _136 = cross(model[1].xyz, model[2].xyz);\n    float _141 = (dot(model[0].xyz, _136) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_136 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _141, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _141), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _438 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _438;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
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
            "inst_name": "_253",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[14];\nuniform vec4 fa_skin[1];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_inst_d0;\nlayout(location = 12) in vec4 fa_inst_d1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in vec4 fa_joints;\nlayout(location = 6) in vec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nfloat raise;\nvec4 tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_skin_matrix(vec4 joints, vec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    for (int i = 0; i < 4; i++)\n    {\n        int _302 = base + (min(int((joints[i] * 255.0) + 0.5), 127) * 3);\n        int param = _302;\n        r0 += (fa_pal_texel(param) * weights[i]);\n        int param_1 = _302 + 1;\n        r1 += (fa_pal_texel(param_1) * weights[i]);\n        int param_2 = _302 + 2;\n        r2 += (fa_pal_texel(param_2) * weights[i]);\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _91 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_91 >> 16) & 255), float((_91 >> 8) & 255), float(_91 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _401 = int(fa_skin[0].y);\n    if (_401 < 0)\n    {\n        return;\n    }\n    int param = _401;\n    vec4 _410 = fa_pal_texel(param);\n    int _416 = min(int(_410.x), 64);\n    int _420 = int(_410.y);\n    int _425 = max(int(_410.z), 1);\n    int _429 = int(_410.w);\n    int _432 = _429 & 1;\n    int _433 = 1 + _432;\n    int _437 = _433 + ((_429 >> 1) & 1);\n    if (gl_VertexID >= _420)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _477;\n    for (int i = 0; i < _416; i++)\n    {\n        int param_1 = (_401 + 1) + (i >> 1);\n        vec4 _472 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _477 = _472.xy;\n        }\n        else\n        {\n            _477 = _472.zw;\n        }\n        int _495 = ((int(_477.x) * _420) + gl_VertexID) * _437;\n        int param_2 = _495;\n        int param_3 = _425;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _477.y);\n        if (shading)\n        {\n            if (_432 != 0)\n            {\n                int param_4 = _495 + 1;\n                int param_5 = _425;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _477.y);\n            }\n            if ((_429 & 2) != 0)\n            {\n                int param_6 = _495 + _433;\n                int param_7 = _425;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _477.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _554 = tangent;\n    vec3 _556 = _554.xyz + dt;\n    tangent.x = _556.x;\n    tangent.y = _556.y;\n    tangent.z = _556.z;\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _155 = cross(model[1].xyz, model[2].xyz);\n    float _160 = (dot(model[0].xyz, _155) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_155 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _160, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _160), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    vec4 param = fa_joints;\n    vec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _649 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _649;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "size": 224,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_213",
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
            "inst_name": "_272",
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
