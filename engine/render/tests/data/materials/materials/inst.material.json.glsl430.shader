{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "17255c20d05f4c6c86153eb367504a5db811b03f6b1f83d61602e4592ec0f44a",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5697[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8910;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8910 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8910 = uv;\n    }\n    return _8910;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1702 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1709;\n    if (!_1702)\n    {\n        _1709 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1709 = _1702;\n    }\n    bool _1717;\n    if (!_1709)\n    {\n        _1717 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1717 = _1709;\n    }\n    bool _1724;\n    if (!_1717)\n    {\n        _1724 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1724 = _1717;\n    }\n    bool _1731;\n    if (!_1724)\n    {\n        _1731 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1731 = _1724;\n    }\n    if (_1731)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1741 = vec4(world_pos, 1.0);\n    float _1747 = dot(fa_mesh_fs_params[16], _1741);\n    if (!(_1747 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1769 = vec2(dot(fa_mesh_fs_params[14], _1741), dot(fa_mesh_fs_params[15], _1741)) / vec2(_1747);\n    int _1773 = int(fa_mesh_fs_params[18].x);\n    int _1777 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1777) + clamp(int(floor(((_1769.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1777 - 1)) * _1773)) + clamp(int(floor(((_1769.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1773 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1853 = fa_cluster_texel(param);\n    return ivec2(int(_1853.x), int(_1853.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7641 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7644 = fwidth(_7641);\n    bool _7647 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7654;\n    if (!_7647)\n    {\n        _7654 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7654 = _7647;\n    }\n    if (_7654)\n    {\n        fa_rt_slope = min(1.5 * _7644, 0.100000001490116119384765625 * _7641);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7669 = fa_cluster_lookup(param);\n    fa_cl_slot = _7669.x;\n    fa_cl_local = _7669.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8894 = fa_linear_to_srgb(param);\n        c = _8894;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8902 = fa_srgb_to_linear(param_1);\n            c = _8902;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _624;\n    if (i.front_facing)\n    {\n        _624 = i.world_normal;\n    }\n    else\n    {\n        _624 = -i.world_normal;\n    }\n    vec3 _648 = normalize(i.world_tangent.xyz - (_624 * dot(_624, i.world_tangent.xyz)));\n    vec3 _675 = normalize(((_648 * m.x) + ((cross(_624, _648) * i.world_tangent.w) * m.y)) + (_624 * m.z));\n    vec3 _678;\n    if (i.front_facing)\n    {\n        _678 = _675;\n    }\n    else\n    {\n        _678 = -_675;\n    }\n    return _678;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9056 = fa_tex_fix(param_2, param_3);\n    vec4 _12489 = base_t;\n    _12489.x = _9056.x;\n    _12489.y = _9056.y;\n    _12489.z = _9056.z;\n    base_t = _12489;\n    vec4 _9070 = (_12489 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12196 = i.world_normal;\n    vec2 _12219 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9105 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9105 * 2.0) - vec3(1.0);\n        bool _9112 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9119;\n        if (_9112)\n        {\n            _9119 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9119 = _9112;\n        }\n        if (_9119)\n        {\n            _12219 = m.xy;\n        }\n        else\n        {\n            vec3 _9128 = m;\n            vec2 _9130 = _9128.xy * fa_mesh_fs_params[6].x;\n            vec3 _12497 = _9128;\n            _12497.x = _9130.x;\n            _12497.y = _9130.y;\n            m = _12497;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12497;\n            _12196 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9160 = fa_tex_fix(param_12, param_13);\n    vec4 _12500 = mrt;\n    _12500.x = _9160.x;\n    _12500.y = _9160.y;\n    _12500.z = _9160.z;\n    mrt = _12500;\n    vec4 _9190 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9190.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9201 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9233 = fa_tex_fix(param_20, param_21);\n    float _12201 = fa_mesh_fs_params[20].x;\n    float _12202 = fa_mesh_fs_params[20].y;\n    float _12205 = fa_mesh_fs_params[20].z;\n    float _12204 = fa_mesh_fs_params[21].w;\n    float _12207 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12201 *= _9201.y;\n            _12202 *= _9201.z;\n            _12204 *= _9190.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12205 *= mrt.x;\n            _12207 *= mrt.w;\n        }\n    }\n    return Surface(_9070.xyz, _9070.w, _12196, clamp(fa_mesh_fs_params[5].x * _9160.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9160.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9201.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9233), _12201, _12202, fa_mesh_fs_params[21].xyz, _12204, _12205, fa_mesh_fs_params[20].w, _12207, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12219);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1933 = rect.zw - rect.xy;\n    vec2 _1937 = _1933 * atlas;\n    vec2 _1941 = ddx * _1937;\n    vec2 _1945 = ddy * _1937;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1933), clamp(0.5 * log2(max(max(dot(_1941, _1941), dot(_1945, _1945)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1978 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1985;\n    if (!_1978)\n    {\n        _1985 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1985 = _1978;\n    }\n    if (_1985)\n    {\n        return;\n    }\n    vec3 _1991 = dFdx(world_pos);\n    vec3 _1994 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1998 = fa_cluster_texel(param);\n    int _2002 = int(_1998.w);\n    if (_2002 < 1)\n    {\n        return;\n    }\n    int _2012 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2012;\n    vec4 _2016 = fa_light_texel(param_1);\n    vec2 _2019 = _2016.yz;\n    int _2023 = int(_2016.w);\n    int param_2 = _2012 + 1;\n    vec4 _2028 = fa_light_texel(param_2);\n    float _2029 = _2028.x;\n    int _2035 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2039 = int(_1998.z);\n    vec3 _2304;\n    for (int k = 0; k < _2002; k++)\n    {\n        int _2052 = _2039 + k;\n        int param_3 = _2023 + (_2052 >> 2);\n        int _2069 = (_2012 + 2) + (int(fa_light_texel(param_3)[_2052 & 3]) * 7);\n        int param_4 = _2069 + 6;\n        vec4 _2074 = fa_light_texel(param_4);\n        if (((int(_2074.w + 0.5) >> _2035) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2069;\n        vec4 _2089 = fa_light_texel(param_5);\n        int param_6 = _2069 + 1;\n        vec4 _2094 = fa_light_texel(param_6);\n        int param_7 = _2069 + 2;\n        vec4 _2099 = fa_light_texel(param_7);\n        vec3 _2102 = _2089.xyz;\n        float _2107 = dot(_2102, world_pos) + _2089.w;\n        vec3 _2109 = _2094.xyz;\n        float _2114 = dot(_2109, world_pos) + _2094.w;\n        vec3 _2116 = _2099.xyz;\n        float _2121 = dot(_2116, world_pos) + _2099.w;\n        bool _2126 = abs(_2107) > 0.5;\n        bool _2134;\n        if (!_2126)\n        {\n            _2134 = abs(_2114) > 0.5;\n        }\n        else\n        {\n            _2134 = _2126;\n        }\n        bool _2142;\n        if (!_2134)\n        {\n            _2142 = abs(_2121) > 0.5;\n        }\n        else\n        {\n            _2142 = _2134;\n        }\n        if (_2142)\n        {\n            continue;\n        }\n        float _2157 = clamp(dot(geo_normal, normalize(_2116)) * _2074.z, 0.0, 1.0);\n        if (_2157 <= 0.0)\n        {\n            continue;\n        }\n        float _2177 = (clamp((0.5 - abs(_2121)) * 10.0, 0.0, 1.0) * _2157) * _2074.x;\n        vec2 _2185 = vec2(_2107 + 0.5, 0.5 - _2114);\n        vec2 _2195 = vec2(dot(_2102, _1991), dot(_2109, _1991));\n        vec2 _2205 = vec2(dot(_2102, _1994), dot(_2109, _1994));\n        int param_8 = _2069 + 5;\n        vec4 _2210 = fa_light_texel(param_8);\n        int param_9 = _2069 + 3;\n        vec4 _2215 = fa_light_texel(param_9);\n        int param_10 = _2069 + 4;\n        vec4 _2220 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2210.xyz;\n        bool _2230 = _2215.z > _2215.x;\n        if (_2230)\n        {\n            vec4 param_11 = _2215;\n            vec2 param_12 = _2185;\n            vec2 param_13 = _2019;\n            vec2 param_14 = _2195;\n            vec2 param_15 = _2205;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2029 > 0.5) && (_2029 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2256 = fa_dc_to_linear(param_16);\n                vec4 _12297 = tx;\n                _12297.x = _2256.x;\n                _12297.y = _2256.y;\n                _12297.z = _2256.z;\n                tx = _12297;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2177 * tex_a) * _2210.w, 0.0, 1.0)));\n        if (_2220.z > _2220.x)\n        {\n            vec4 param_17 = _2220;\n            vec2 param_18 = _2185;\n            vec2 param_19 = _2019;\n            vec2 param_20 = _2195;\n            vec2 param_21 = _2205;\n            vec4 _2300 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2029 > 1.5)\n            {\n                vec3 param_22 = _2300.xyz;\n                vec3 _2310 = fa_dc_to_srgb(param_22);\n                _2304 = _2310;\n            }\n            else\n            {\n                _2304 = _2300.xyz;\n            }\n            vec3 _2319 = (_2304 * 2.0) - vec3(1.0);\n            vec2 _2324 = _2319.xy * _2074.y;\n            vec3 _2346 = (normalize(_2102) * _2324.x) + (normalize(_2109) * _2324.y);\n            vec3 _2349 = normalize(normal);\n            normal = normalize(mix(_2349, normalize((_2349 * max(_2319.z, 0.0500000007450580596923828125)) + (_2346 - (_2349 * dot(_2349, _2346)))), vec3(clamp(_2177 * (_2230 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9562 = ix < org.x;\n    bool _9571;\n    if (!_9562)\n    {\n        _9571 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9571 = _9562;\n    }\n    bool _9579;\n    if (!_9571)\n    {\n        _9579 = iz < org.y;\n    }\n    else\n    {\n        _9579 = _9571;\n    }\n    bool _9588;\n    if (!_9579)\n    {\n        _9588 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9588 = _9579;\n    }\n    if (_9588)\n    {\n        return 0.0;\n    }\n    int _9598 = ((ix & 31) * 32) + (iz & 31);\n    int _9603 = base + (_9598 >> 2);\n    vec4 _9614 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9603 & 1023, _9603 >> 10), 0);\n    int _9617 = _9598 & 3;\n    float _9621;\n    if (_9617 == 0)\n    {\n        _9621 = _9614.x;\n    }\n    else\n    {\n        float _9629;\n        if (_9617 == 1)\n        {\n            _9629 = _9614.y;\n        }\n        else\n        {\n            float _9637;\n            if (_9617 == 2)\n            {\n                _9637 = _9614.z;\n            }\n            else\n            {\n                _9637 = _9614.w;\n            }\n            _9629 = _9637;\n        }\n        _9621 = _9629;\n    }\n    return float(y < (_9621 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9667 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9672 = _9667.xz - vec2(0.5);\n    vec2 _9675 = floor(_9672);\n    vec2 _9679 = _9672 - _9675;\n    int _9683 = int(_9675.x);\n    int _9687 = int(_9675.y);\n    int _9691 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9699 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9683;\n    int param_1 = _9687;\n    float _9707 = _9667.y;\n    float param_2 = _9707;\n    int param_3 = _9691;\n    ivec2 param_4 = _9699;\n    int _9715 = _9683 + 1;\n    int param_5 = _9715;\n    int param_6 = _9687;\n    float param_7 = _9707;\n    int param_8 = _9691;\n    ivec2 param_9 = _9699;\n    int _9729 = _9687 + 1;\n    int param_10 = _9683;\n    int param_11 = _9729;\n    float param_12 = _9707;\n    int param_13 = _9691;\n    ivec2 param_14 = _9699;\n    int param_15 = _9715;\n    int param_16 = _9729;\n    float param_17 = _9707;\n    int param_18 = _9691;\n    ivec2 param_19 = _9699;\n    float _9759 = _9679.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9759), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9759), _9679.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9349 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9359 = _9349 + vec3(dot(_9349, _9349.yzx + vec3(33.3300018310546875)));\n    return fract((_9359.x + _9359.y) * _9359.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9373 = floor(p);\n    vec2 _9376 = fract(p);\n    vec2 _9384 = (_9376 * _9376) * (vec2(3.0) - (_9376 * 2.0));\n    vec2 _9389 = mod(_9373, vec2(period));\n    vec2 _9396 = mod(_9373 + vec2(1.0), vec2(period));\n    vec2 param = _9389;\n    vec2 param_1 = vec2(_9396.x, _9389.y);\n    float _9408 = _9384.x;\n    vec2 param_2 = vec2(_9389.x, _9396.y);\n    vec2 param_3 = _9396;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9408), mix(fa_hash21(param_2), fa_hash21(param_3), _9408), _9384.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9451 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9451 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9459 = xz * 3.0;\n    vec2 _9465 = mod(floor(_9459), vec2(3840.0));\n    vec2 param = _9465 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9483 = fract(_9459) - vec2(0.5);\n    vec2 param_1 = _9465 + vec2(3.0);\n    vec2 param_2 = _9465 + vec2(29.0);\n    vec2 _9501 = _9483 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9465 + vec2(17.0);\n    float _9513 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9516 = length(_9501);\n    float _9521 = _9516 - (_9513 * 0.3499999940395355224609375);\n    return (_9501 / vec2(max(_9516, 9.9999997473787516355514526367188e-05))) * ((sin(_9521 * 70.0) * (((1.0 - _9513) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9521)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9483.x), abs(_9483.y))))) * _9451);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9775 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9775;\n    float _9779 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9779;\n    float _9783 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9783;\n    if (((_9775 <= 0.0) && (_9779 <= 0.0)) && (_9783 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9801 = 1.0 - fa_shelter(param);\n    float _9803 = wet;\n    float _9804 = _9803 * _9801;\n    wet = _9804;\n    float _9806 = snow;\n    float _9807 = _9806 * _9801;\n    snow = _9807;\n    float _9809 = pud;\n    float _9810 = _9809 * _9801;\n    pud = _9810;\n    if (((_9804 <= 0.0) && (_9807 <= 0.0)) && (_9810 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9825 = s.normal;\n    float _9829 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9825).y);\n    float _9832 = s.metallic;\n    float _9834 = 1.0 - clamp(_9832, 0.0, 1.0);\n    float _9838 = 1.0 - _9829;\n    float _9839 = wet * _9838;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9839) * _9834));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9839);\n    float _9862 = (0.300000011920928955078125 * _9839) * _9834;\n    if (_9862 > s.clearcoat)\n    {\n        s.clearcoat = _9862;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9875;\n    if (pud > 0.0)\n    {\n        _9875 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9875 = 0.0;\n    }\n    if (_9875 > 0.0)\n    {\n        vec2 _9893 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9893 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9893 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9926 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9875) * _9838;\n        if (_9926 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9926));\n            float _9941 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9941 > 0.0)\n            {\n                vec2 param_5 = _9893;\n                float param_6 = _9941;\n                float param_7 = fa_footprint;\n                vec2 _9953 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9953.x, 0.0, _9953.y) * _9926);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9926));\n            s.metallic *= (1.0 - _9926);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9926);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9926);\n            s.clearcoat = max(s.clearcoat, _9926);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9829 * 0.949999988079071044921875));\n    s.metallic *= _9838;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9829);\n    s.clearcoat *= _9838;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5622 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5630 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5633 = int(_5622);\n    int _5636 = int(_5630);\n    float _5646 = _5630 - float(_5636);\n    int _5701 = (_5633 * 9) + _5636;\n    int _5721 = ((_5633 + 1) * 9) + _5636;\n    return mix(mix(_5697[_5701], _5697[_5701 + 1], _5646), mix(_5697[_5721], _5697[_5721 + 1], _5646), _5622 - float(_5633));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12105 = false;\n    float _12106 = 1.0;\n    float _12107 = 1.0;\n    float _12108 = 1.0;\n    float _12109 = 0.0;\n    float _12110 = 0.0;\n    float _12111 = 0.0;\n    float _12112 = 0.0;\n    float _12114 = 1.0;\n    bool _12115 = false;\n    vec3 _12116 = vec3(0.0);\n    float _12117 = 1.0;\n    float _12118 = 1.0;\n    float _12119 = 1.0;\n    float _12120 = 0.0;\n    float _12121 = 0.0;\n    vec3 _12122 = vec3(1.0, 0.0, 0.0);\n    vec3 _12123 = vec3(0.0, 0.0, 1.0);\n    float _12124 = 1.0;\n    float _12125 = 1.0;\n    bool _12126 = false;\n    float _12127 = 0.0;\n    vec3 _12128 = vec3(1.0, 0.0, 0.0);\n    float _12129 = 0.0;\n    float _12130 = 0.0;\n    vec3 _12131 = vec3(1.0);\n    float _12132 = 0.0;\n    float _5780 = clamp(s.specular, 0.0, 1.0);\n    float _5784 = clamp(s.ior, 1.0, 3.0);\n    bool _5789 = (_5780 != 1.0) || (_5784 != 1.5);\n    bool _5797;\n    if (!_5789)\n    {\n        _5797 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5797 = _5789;\n    }\n    if (_5797)\n    {\n        float _5805 = (_5784 - 1.0) / (_5784 + 1.0);\n        f0 = mix(min(vec3(_5805 * _5805) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5780, s.albedo, vec3(metallic));\n        _12106 = mix(_5780, 1.0, metallic);\n        _12105 = true;\n    }\n    float _5832 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5832 > 0.0)\n    {\n        float _5840 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12109 = _5832;\n        _12110 = _5840;\n        float _5847 = _5840 * _5840;\n        _12111 = _5847;\n        _12112 = _5847 * _5847;\n        float _5859 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12114 = _5859;\n        _12107 = 1.0 - (_5832 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5859, 0.0, 1.0), 5.0))));\n        _12105 = true;\n    }\n    vec3 _5878 = max(s.sheen_color, vec3(0.0));\n    float _5887 = max(_5878.x, max(_5878.y, _5878.z));\n    if (_5887 > 0.0)\n    {\n        float _5895 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12115 = true;\n        _12116 = _5878;\n        _12117 = _5895;\n        _12118 = _5895 * _5895;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5895;\n        float _5912 = fa_sheen_albedo(param, param_1);\n        _12120 = _5912;\n        _12119 = 1.0 - min(_5887 * _5912, 1.0);\n        _12105 = true;\n    }\n    _12108 = _12107 * _12119;\n    float _5931 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5931 != 0.0)\n    {\n        vec3 _5946 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5946;\n        if (dot(_5946, _5946) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5958 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5958.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5958.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5958.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5962 = t;\n        vec3 _5963 = normalize(_5962);\n        t = _5963;\n        vec3 _5988 = normalize((_5963 * cos(s.anisotropy_rotation)) + ((cross(n, _5963) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12122 = _5988;\n        _12123 = cross(n, _5988);\n        float _5998 = roughness * roughness;\n        float _6004 = mix(_5998, 1.0, _5931 * _5931);\n        bool _6006 = _5931 > 0.0;\n        _12124 = _6006 ? _6004 : _5998;\n        _12125 = _6006 ? _5998 : _6004;\n        _12121 = _5931;\n        _12105 = true;\n    }\n    float _6023 = clamp(s.hair, 0.0, 1.0);\n    if (_6023 > 0.0)\n    {\n        vec3 _6038 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6038;\n        if (dot(_6038, _6038) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6049 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6049.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6049.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6049.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6053 = t_1;\n        vec3 _6054 = normalize(_6053);\n        t_1 = _6054;\n        vec3 _6063 = cross(n, _6054) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12128 = normalize((t_1 * s.hair_flow.x) + (_6063 * s.hair_flow.y));\n        }\n        else\n        {\n            _12128 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6063 * sin(s.anisotropy_rotation)));\n        }\n        _12126 = true;\n        _12127 = _6023;\n        _12129 = clamp(s.hair_shift, -1.0, 1.0);\n        _12130 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12131 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12132 = clamp(s.hair_wrap, 0.0, 1.0) * _6023;\n        _12105 = true;\n    }\n    return FaLayers(_12105, _12106, _12107, _12108, _12109, _12110, _12111, _12112, i.world_normal, _12114, _12115, _12116, _12117, _12118, _12119, _12120, _12121, _12122, _12123, _12124, _12125, _12126, _12127, _12128, _12129, _12130, _12131, _12132);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4780 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4780;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5433 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5438 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5433 > 0.0005000000237487256526947021484375)\n    {\n        if (_5438)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5433;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5433;\n        }\n    }\n    bool _5489 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5489)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5520 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5520)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5438 || _5489) || _5520)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4800 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4803 = _4800.x;\n    float _4805 = _4800.z;\n    vec2 e = vec2(_4803, _4805);\n    if (_4800.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4805)) * ((_4803 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4803)) * ((_4805 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10041 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10046 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10051 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10056 = fa_light_texel(param_3);\n    bool _10059 = _10056.z < 0.5;\n    bool _10067;\n    if (!_10059)\n    {\n        _10067 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10067 = _10059;\n    }\n    if (_10067)\n    {\n        return vec3(0.0);\n    }\n    float _10074 = max(_10041.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10077 = _10046.xyz;\n    vec3 _10081 = _10041.xyz;\n    vec3 _10085 = (fa_world_pos - _10081) / vec3(_10074);\n    vec3 _10094 = min(_10085 + vec3(0.5), (_10077 - vec3(0.5)) - _10085);\n    float _10103 = min(_10094.x, min(_10094.y, _10094.z));\n    if (!(_10103 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10118 = _10077 - vec3(1.0);\n    vec3 _10119 = clamp(_10085, vec3(0.0), _10118);\n    vec3 _10127 = min(floor(_10119), max(_10077 - vec3(2.0), vec3(0.0)));\n    vec3 _10131 = _10119 - _10127;\n    vec3 _10142 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10074));\n    int _10147 = int(_10051.y + 0.5);\n    float _10152 = 0.3257350027561187744140625 * n.y;\n    float _10156 = 0.3257350027561187744140625 * n.z;\n    float _10160 = 0.3257350027561187744140625 * n.x;\n    float _10167 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10174 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10183 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10190 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10203 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10210 = 8 + int(_10056.w);\n    float _10237;\n    float _10250;\n    float _10264;\n    for (int k = 0; k < _10210; k++)\n    {\n        float _10223 = float(k & 1);\n        float _10227 = float((k >> 1) & 1);\n        float _10231 = float((k >> 2) & 1);\n        if (_10223 > 0.5)\n        {\n            _10237 = _10131.x;\n        }\n        else\n        {\n            _10237 = 1.0 - _10131.x;\n        }\n        if (_10227 > 0.5)\n        {\n            _10250 = _10131.y;\n        }\n        else\n        {\n            _10250 = 1.0 - _10131.y;\n        }\n        if (_10231 > 0.5)\n        {\n            _10264 = _10131.z;\n        }\n        else\n        {\n            _10264 = 1.0 - _10131.z;\n        }\n        float _10274 = (_10237 * _10250) * _10264;\n        if (!(_10274 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10287 = min(_10127 + vec3(_10223, _10227, _10231), _10118);\n        int _10307 = int(((_10051.x + _10287.x) + (_10046.x * (_10287.y + (_10046.y * _10287.z)))) + 0.5);\n        vec2 _10321 = vec2(float(_10307 % _10147) * 10.0, 1024.0 + (float(_10307 / _10147) * 11.0));\n        vec2 param_4 = _10321 + vec2(9.5, 10.5);\n        vec4 _10329 = fa_gi_fetch(param_4);\n        bool _10332 = _10329.y < 0.5;\n        bool _10341;\n        if (!_10332)\n        {\n            _10341 = _10329.x > _10056.y;\n        }\n        else\n        {\n            _10341 = _10332;\n        }\n        if (_10341)\n        {\n            continue;\n        }\n        vec3 _10353 = _10142 - (_10081 + (_10287 * _10074));\n        float _10356 = length(_10353);\n        vec3 _10362 = _10353 / vec3(max(_10356, 9.9999997473787516355514526367188e-05));\n        float _10372 = max(9.9999997473787516355514526367188e-05, (dot(-_10362, n) + 1.0) * 0.5);\n        float w = _10274 * (_10372 * _10372);\n        vec3 param_5 = _10362;\n        vec2 param_6 = (_10321 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10391 = fa_gi_fetch(param_6);\n        float _10398 = _10356 / max(_10051.z, 9.9999997473787516355514526367188e-05);\n        float _10401 = _10391.x;\n        if (_10398 > _10401)\n        {\n            float _10414 = max(_10391.y - (_10401 * _10401), 0.0);\n            float _10419 = _10398 - _10401;\n            float _10428 = _10414 / max(_10414 + (_10419 * _10419), 9.9999999600419720025001879548654e-13);\n            w *= ((_10428 * _10428) * _10428);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10321 + vec2(0.5, 10.5);\n        vec2 param_8 = _10321 + vec2(1.5, 10.5);\n        vec2 param_9 = _10321 + vec2(2.5, 10.5);\n        vec2 param_10 = _10321 + vec2(3.5, 10.5);\n        vec2 param_11 = _10321 + vec2(4.5, 10.5);\n        vec2 param_12 = _10321 + vec2(5.5, 10.5);\n        vec2 param_13 = _10321 + vec2(6.5, 10.5);\n        vec2 param_14 = _10321 + vec2(7.5, 10.5);\n        vec2 param_15 = _10321 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10152)) + (fa_gi_fetch(param_9).xyz * _10156)) + (fa_gi_fetch(param_10).xyz * _10160)) + (fa_gi_fetch(param_11).xyz * _10167)) + (fa_gi_fetch(param_12).xyz * _10174)) + (fa_gi_fetch(param_13).xyz * _10183)) + (fa_gi_fetch(param_14).xyz * _10190)) + (fa_gi_fetch(param_15).xyz * _10203)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10103 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10552;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10552 = _10056.x;\n    }\n    else\n    {\n        _10552 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10051.w * _10552);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10573 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10581;\n    if (_10573)\n    {\n        _10581 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10581 = _10573;\n    }\n    vec4 _10582;\n    if (_10581)\n    {\n        _10582 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10582 = fa_mesh_fs_params[0];\n    }\n    vec3 _10594 = normalize(_10582.xyz - fa_world_pos);\n    int _10599 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10604 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10604) && (k < 8); k++)\n    {\n        int param = _10599 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10594;\n        vec3 _10629 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10634 = param_3 * left;\n        acc += (_10629 * _10634);\n        left -= _10634;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10663 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10663;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10705 = vec4(fa_world_pos, 1.0);\n        vec2 _10724 = vec2(dot(fa_mesh_fs_params[26], _10705), dot(fa_mesh_fs_params[27], _10705)) / vec2(max(dot(fa_mesh_fs_params[28], _10705), 9.9999997473787516355514526367188e-05));\n        float _10733;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10733 = (_10724.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10733 = 0.5 - (_10724.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10724.x * 0.5) + 0.5, _10733) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7611;\n    if (fa_lm.z > 0.5)\n    {\n        _7611 = 0.0;\n    }\n    else\n    {\n        _7611 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7622 = _7611 < 1.0;\n    bool _7628;\n    if (_7622)\n    {\n        int param = li;\n        _7628 = fa_light_baked(param);\n    }\n    else\n    {\n        _7628 = _7622;\n    }\n    return _7628 ? _7611 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7842 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7848;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7848 = normalize(_7842);\n    }\n    else\n    {\n        _7848 = normalize(_7842 - world_pos);\n    }\n    vec3 _7863;\n    if (dot(gn, _7848) < 0.0)\n    {\n        _7863 = -gn;\n    }\n    else\n    {\n        _7863 = gn;\n    }\n    return _7863;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _928 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _941 = (c - (ru * hx)) - p;\n        vec3 _947 = ru * (2.0 * hx);\n        float _953 = max(dot(_947, _947), 9.9999999392252902907785028219223e-09);\n        float _957 = dot(_941, _947);\n        float t = clamp((-_957) / _953, 0.0, 1.0);\n        if (_928)\n        {\n            float _972 = dot(r, _947);\n            float _978 = _953 - (_972 * _972);\n            if (abs(_978) > (9.9999997473787516355514526367188e-06 * _953))\n            {\n                t = clamp(((dot(r, _941) * _972) - _957) / _978, 0.0, 1.0);\n            }\n        }\n        return (p + _941) + (_947 * t);\n    }\n    vec3 q = p;\n    float _1010 = dot(r, axis);\n    bool _1018;\n    if (_928)\n    {\n        _1018 = abs(_1010) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1018 = _928;\n    }\n    if (_1018)\n    {\n        float _1028 = dot(c - p, axis) / _1010;\n        if (_1028 > 0.0)\n        {\n            q = p + (r * _1028);\n        }\n    }\n    vec3 _1041 = q - c;\n    vec2 xy = vec2(dot(_1041, ru), dot(_1041, uu));\n    if (shape > 0.5)\n    {\n        float _1056 = length(xy);\n        if (_1056 > hx)\n        {\n            xy *= (hx / _1056);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _690 = abs(d);\n    float _692 = _690.x;\n    float _694 = _690.y;\n    bool _695 = _692 >= _694;\n    bool _703;\n    if (_695)\n    {\n        _703 = _692 >= _690.z;\n    }\n    else\n    {\n        _703 = _695;\n    }\n    int _704;\n    if (_703)\n    {\n        _704 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _718;\n        if (_694 >= _690.z)\n        {\n            _718 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _718 = (d.z > 0.0) ? 4 : 5;\n        }\n        _704 = _718;\n    }\n    return _704;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _848 = dot(d, right);\n    float _852 = dot(d, up);\n    float _863;\n    if (((_848 * _848) + (_852 * _852)) > 1.0000000133514319600180897396058e-10)\n    {\n        _863 = atan(_852, _848) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _863 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_863 - floor(_863)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1094 = fa_light_base(param);\n    bool _1098 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1094;\n    vec4 _1102 = fa_light_texel(param_1);\n    int param_2 = _1094 + 1;\n    vec4 _1107 = fa_light_texel(param_2);\n    float _1110 = _1107.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1122 = _1098 && (_1110 > 2.5);\n    fa_light_is_area = _1122;\n    bool _1124 = _1110 < 0.5;\n    vec3 l;\n    if (_1124)\n    {\n        l = normalize(_1102.xyz);\n        if (_1098)\n        {\n            int param_3 = _1094 + 6;\n            vec4 _1138 = fa_light_texel(param_3);\n            if (_1138.z > 0.5)\n            {\n                int param_4 = _1094 + 4;\n                vec4 _1148 = fa_light_texel(param_4);\n                int param_5 = _1094 + 5;\n                vec4 _1153 = fa_light_texel(param_5);\n                vec2 param_6 = _1138.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1148.xyz) * _1148.w, (-dot(world_pos, _1153.xyz)) * _1153.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1183 = _1102.xyz;\n        vec3 _1185 = _1183 - world_pos;\n        vec3 to_light = _1185;\n        float _1188 = length(_1185);\n        float reach = _1188;\n        bool front = true;\n        if (_1122)\n        {\n            int param_8 = _1094 + 7;\n            reach = max(_1188 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1094 + 4;\n            vec4 _1212 = fa_light_texel(param_9);\n            int param_10 = _1094 + 5;\n            vec4 _1217 = fa_light_texel(param_10);\n            int param_11 = _1094 + 6;\n            vec4 _1222 = fa_light_texel(param_11);\n            float _1223 = _1222.w;\n            int param_12 = _1094 + 2;\n            vec3 _1230 = normalize(fa_light_texel(param_12).xyz);\n            bool _1232 = _1223 > 1.5;\n            bool _1240;\n            if (!_1232)\n            {\n                _1240 = dot(_1230, to_light) < 0.0;\n            }\n            else\n            {\n                _1240 = _1232;\n            }\n            front = _1240;\n            vec3 r = vec3(0.0);\n            bool _1247 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1258;\n            if (_1247)\n            {\n                _1258 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1258 = _1247;\n            }\n            vec4 _1259;\n            if (_1258)\n            {\n                _1259 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1259 = fa_mesh_fs_params[0];\n            }\n            vec3 _1272 = _1259.xyz - world_pos;\n            bool _1276 = dot(n, n) > 0.5;\n            bool _1284;\n            if (_1276)\n            {\n                _1284 = dot(_1272, _1272) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1284 = _1276;\n            }\n            if (_1284)\n            {\n                r = reflect(-normalize(_1272), normalize(n));\n            }\n            vec3 param_13 = _1183;\n            vec3 param_14 = _1230;\n            vec3 param_15 = _1212.xyz;\n            vec3 param_16 = _1217.xyz;\n            float param_17 = _1212.w;\n            float param_18 = _1217.w;\n            float param_19 = _1223;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1320 = length(to_light);\n        dist = _1320;\n        l = to_light / vec3(max(_1320, 9.9999997473787516355514526367188e-05));\n        float _1334 = reach / max(_1102.w, 0.001000000047497451305389404296875);\n        float _1340 = clamp(1.0 - (_1334 * _1334), 0.0, 1.0);\n        float _1342;\n        if (front)\n        {\n            _1342 = _1340 * _1340;\n        }\n        else\n        {\n            _1342 = 0.0;\n        }\n        atten = _1342;\n        bool _1353 = _1110 < 2.5;\n        if ((_1110 > 1.5) && _1353)\n        {\n            int param_22 = _1094 + 2;\n            vec4 _1361 = fa_light_texel(param_22);\n            float _1371 = _1361.w;\n            int param_23 = _1094 + 3;\n            vec4 _1376 = fa_light_texel(param_23);\n            float _1377 = _1376.x;\n            float cos_inner = _1377;\n            if (_1377 > 1.5)\n            {\n                cos_inner = mix(_1371, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1371, cos_inner, dot(-l, normalize(_1361.xyz)));\n        }\n        if (_1098 && (_1110 < 1.5))\n        {\n            int param_24 = _1094 + 6;\n            vec4 _1401 = fa_light_texel(param_24);\n            if (_1401.z > 0.5)\n            {\n                vec3 _1409 = -to_light;\n                int param_25 = _1094 + 4;\n                int param_26 = _1094 + 5;\n                vec3 _1423 = fa_light_texel(param_25).xyz;\n                vec3 _1427 = fa_light_texel(param_26).xyz;\n                vec3 _1436 = vec3(dot(_1409, _1423), dot(_1409, _1427), dot(_1409, cross(_1423, _1427)));\n                vec3 param_27 = _1436;\n                int _1440 = fa_cube_face(param_27);\n                int param_28 = _1440;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1467 = vec2(dot(_1436, cross(param_29, param_30)), dot(_1436, param_30)) / vec2(max(dot(_1436, param_29), 9.9999997473787516355514526367188e-05));\n                int _1471 = _1440 / 3;\n                vec2 param_31 = _1401.xy + (vec2(float(_1440 - (_1471 * 3)), float(_1471)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1467.x), 0.5 - (0.5 * _1467.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1094 + 7;\n            vec4 _1501 = fa_light_texel(param_33);\n            if (_1501.z > 0.5)\n            {\n                int param_34 = _1094 + 2;\n                int param_35 = _1094 + 4;\n                int param_36 = _1094 + 5;\n                vec2 param_37 = _1501.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1098 && _1353)\n            {\n                int param_42 = _1094 + 6;\n                vec4 _1548 = fa_light_texel(param_42);\n                int param_43 = _1094 + 7;\n                vec4 _1553 = fa_light_texel(param_43);\n                bool _1556 = _1548.z > 0.5;\n                bool _1563;\n                if (!_1556)\n                {\n                    _1563 = _1553.z > 0.5;\n                }\n                else\n                {\n                    _1563 = _1556;\n                }\n                if (_1563)\n                {\n                    int param_44 = _1094 + 2;\n                    vec4 _1570 = fa_light_texel(param_44);\n                    vec3 _1574 = normalize(_1570.xyz);\n                    int param_45 = _1094 + 4;\n                    vec4 _1579 = fa_light_texel(param_45);\n                    int param_46 = _1094 + 5;\n                    vec4 _1584 = fa_light_texel(param_46);\n                    if (_1556)\n                    {\n                        vec3 _1592 = -to_light;\n                        float _1599 = _1570.w;\n                        float _1615 = 0.5 / max(dot(_1592, _1574) * (sqrt(max(1.0 - (_1599 * _1599), 0.0)) / max(_1599, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1548.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1592, _1579.xyz) * _1615), 0.5 - (dot(_1592, _1584.xyz) * _1615));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1553.z > 0.5)\n                    {\n                        vec2 param_49 = _1553.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1574;\n                        vec3 param_52 = _1579.xyz;\n                        vec3 param_53 = _1584.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12093 = _1107.xyz * atten;\n    if (_1098)\n    {\n        _12093 *= fa_light_tint;\n    }\n    int _1684;\n    if (_1124)\n    {\n        _1684 = 0;\n    }\n    else\n    {\n        _1684 = ((_1110 > 1.5) && (_1110 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12093, atten, 1.0, dist, _1684);\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2485 = fa_shadow_depth(param, param_1);\n    float _2489;\n    if (conv.x < 0.5)\n    {\n        _2489 = _2485;\n    }\n    else\n    {\n        _2489 = (conv.y * conv.z) / (conv.z - (_2485 * (conv.z - conv.y)));\n    }\n    return _2489;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2389;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2389 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2389 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2389, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2535 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2541 = vec2(cos(_2535), sin(_2535));\n    vec2 dir = _2541;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2550;\n        if (k < 0.0)\n        {\n            _2550 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2550 = k;\n        }\n        float _2573 = clamp((_2550 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2591 = sqrt((float(i) + 0.5) * 0.0625) * _2573;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2591));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2605 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2605 < (zr - (_2591 * plane)))\n            {\n                sum += _2605;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2633 = sum / cnt;\n        float _2643;\n        if (k < 0.0)\n        {\n            _2643 = (-k) / max(_2633, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2643 = k;\n        }\n        fa_shadow_want = ((max(zr - _2633, 0.0) * unit) * _2643) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2541;\n    }\n    float lit = 0.0;\n    int _2671 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2671; i_1++)\n    {\n        float _2690 = sqrt((float(i_1) + 0.5) / float(_2671)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2690));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2690 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2671);\n}\n\nfloat fa_vsm_sample(int level, vec3 world, vec3 n, vec3 l)\n{\n    int param = level;\n    vec4 _2907 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _2911 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _2915 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _2918 = fa_vsm_texel(param_3);\n    float _2923 = exp2(float(level));\n    vec3 _2928 = _2911.xyz;\n    vec3 _2932 = _2915.xyz;\n    vec2 _2936 = _2907.xy;\n    vec2 _2939 = vec2(0.125 * _2923);\n    vec2 _2941 = floor((vec2(dot(world, _2928), dot(world, _2932)) - _2936) / _2939);\n    float _2943 = _2941.x;\n    bool _2944 = _2943 < 0.0;\n    bool _2951;\n    if (!_2944)\n    {\n        _2951 = _2941.y < 0.0;\n    }\n    else\n    {\n        _2951 = _2944;\n    }\n    bool _2958;\n    if (!_2951)\n    {\n        _2958 = _2943 >= 64.0;\n    }\n    else\n    {\n        _2958 = _2951;\n    }\n    bool _2965;\n    if (!_2958)\n    {\n        _2965 = _2941.y >= 64.0;\n    }\n    else\n    {\n        _2965 = _2958;\n    }\n    if (_2965)\n    {\n        return -1.0;\n    }\n    ivec2 _2979 = (ivec2(_2907.zw + vec2(0.5)) + ivec2(_2941)) & ivec2(63);\n    int _2987 = (_2979.y * 64) + _2979.x;\n    int param_4 = (1024 * (1 + level)) + (_2987 >> 2);\n    vec4 _2997 = fa_vsm_texel(param_4);\n    int _3000 = _2987 & 3;\n    float _3004;\n    if (_3000 == 0)\n    {\n        _3004 = _2997.x;\n    }\n    else\n    {\n        float _3012;\n        if (_3000 == 1)\n        {\n            _3012 = _2997.y;\n        }\n        else\n        {\n            float _3020;\n            if (_3000 == 2)\n            {\n                _3020 = _2997.z;\n            }\n            else\n            {\n                _3020 = _2997.w;\n            }\n            _3012 = _3020;\n        }\n        _3004 = _3012;\n    }\n    if (_3004 < 0.5)\n    {\n        return -1.0;\n    }\n    float _3040 = float(_3004 > 8191.5);\n    int _3049 = int((_3004 - (_3040 * 8192.0)) + 0.5) - 1;\n    int _3054 = int(_2918.w + 0.5);\n    int param_5 = 16;\n    vec4 _3057 = fa_vsm_texel(param_5);\n    float _3061 = _2923 * 0.0009765625;\n    float _3066 = clamp(dot(n, l), 0.0, 1.0);\n    float _3072 = sqrt(1.0 - (_3066 * _3066));\n    float _3078 = min(_3072 / max(_3066, 0.20000000298023223876953125), 4.0);\n    float _3083;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3083 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3083 = _2923 * 0.00146484375;\n    }\n    vec3 _3099 = world + (n * (_3083 * _3072));\n    int _3129 = _3049 / _3054;\n    vec2 _3145 = (vec2(float(_3049 - (_3129 * _3054)), float(_3129)) * 136.0) + vec2(4.0, 4.0 + _3057.w);\n    vec2 _3151 = _3057.xy;\n    float _3176 = max(_3057.z, 0.001000000047497451305389404296875);\n    float _3181;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3181 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3181 = _2923 * 0.00146484375;\n    }\n    fa_vsm_fresh = _3040;\n    vec2 param_6 = (_3145 + clamp((((vec2(dot(_3099, _2928), dot(_3099, _2932)) - _2936) / _2939) - _2941) * 128.0, vec2(-4.0), vec2(132.0))) / _3151;\n    vec4 param_7 = vec4((_3145 - vec2(3.5)) / _3151, (_3145 + vec2(131.5)) / _3151);\n    float param_8 = clamp((dot(_3099, _2918.xyz) - _2911.w) * _2915.w, 0.0, 1.0) - ((_3181 * (1.0 + (0.5 * _3078))) / _3176);\n    float param_9 = _3061;\n    float param_10 = _3176;\n    float param_11 = _3176 * 0.25;\n    float param_12 = ((_3061 * min(_3078, 3.0)) * 0.5) / _3176;\n    vec3 param_13 = vec3(0.0);\n    int param_14 = int(fa_shadows[25].z + 0.5);\n    float param_15 = fa_shadows[25].w;\n    float _3243 = fa_shadow_filter(param_6, param_7, param_8, param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n    return _3243;\n}\n\nfloat fa_vsm_sun(vec3 world, vec3 n, vec3 l)\n{\n    float _3255 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    if (_3255 > fa_shadows[24].x)\n    {\n        return 1.0;\n    }\n    int param = 15;\n    vec4 _3267 = fa_vsm_texel(param);\n    int _3272 = int(_3267.w + 0.5);\n    float _3287 = log2(max(((_3267.x * _3255) + _3267.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3267.z;\n    int _3293 = clamp(int(floor(_3287)), 0, _3272);\n    bool _3305 = _3293 < _3272;\n    float _3307;\n    if (((fa_shadows[25].y > 0.0) && (_3287 > 0.0)) && _3305)\n    {\n        _3307 = clamp((fract(_3287) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n    }\n    else\n    {\n        _3307 = 0.0;\n    }\n    bool _3329 = (int(fa_shadows[25].z + 0.5) == 2) && _3305;\n    bool wide = _3329;\n    int _3332;\n    if (_3329)\n    {\n        _3332 = min((_3293 + 2), _3272);\n    }\n    else\n    {\n        _3332 = _3293;\n    }\n    int level = _3332;\n    fa_shadow_rmax = 3.5;\n    float s = -1.0;\n    float s2 = -1.0;\n    int shown = -1;\n    float shown_fresh = 0.0;\n    int _3348 = _3272 + 3;\n    for (int i = 0; i < _3348; i++)\n    {\n        if (level > _3272)\n        {\n            break;\n        }\n        int param_1 = level;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3373 = fa_vsm_sample(param_1, param_2, param_3, param_4);\n        if (wide)\n        {\n            wide = false;\n            bool _3383 = (_3373 >= 0.0) && (_3373 < 1.0);\n            bool _3394;\n            if (_3383)\n            {\n                _3394 = (fa_shadow_want * exp2(float(level - _3293))) > 3.5;\n            }\n            else\n            {\n                _3394 = _3383;\n            }\n            if (!_3394)\n            {\n                level = _3293;\n                continue;\n            }\n            s = _3373;\n            shown = level;\n            shown_fresh = fa_vsm_fresh;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = _3373;\n            break;\n        }\n        if (_3373 < 0.0)\n        {\n            level++;\n            continue;\n        }\n        s = _3373;\n        shown = level;\n        shown_fresh = fa_vsm_fresh;\n        if ((_3307 <= 0.0) || (level != _3293))\n        {\n            break;\n        }\n        level++;\n    }\n    fa_shadow_rmax = 16.0;\n    fa_vsm_level = shown;\n    fa_vsm_fresh = shown_fresh;\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (s2 >= 0.0)\n    {\n        s = mix(s, s2, _3307);\n    }\n    float _3454 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n    return mix(s, 1.0, clamp((_3255 - (fa_shadows[24].x - _3454)) / _3454, 0.0, 1.0));\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2428;\n    if (i == 0)\n    {\n        _2428 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2444;\n        if (i == 1)\n        {\n            _2444 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2452;\n            if (i == 2)\n            {\n                _2452 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2452 = fa_shadows[24].w;\n            }\n            _2444 = _2452;\n        }\n        _2428 = _2444;\n    }\n    return _2428;\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2736 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2741 = clamp(dot(n, l), 0.0, 1.0);\n    float _2747 = sqrt(1.0 - (_2741 * _2741));\n    float _2755 = min(_2747 / max(_2741, 0.20000000298023223876953125), 4.0);\n    float _2760;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2760 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2760 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2785 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2760 * _2747)), 1.0);\n    float _2792 = _2785.x;\n    bool _2795 = _2792 < fa_shadows[ci * 1 + 16].x;\n    bool _2804;\n    if (!_2795)\n    {\n        _2804 = _2792 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2804 = _2795;\n    }\n    bool _2813;\n    if (!_2804)\n    {\n        _2813 = _2785.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2813 = _2804;\n    }\n    bool _2822;\n    if (!_2813)\n    {\n        _2822 = _2785.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2822 = _2813;\n    }\n    bool _2829;\n    if (!_2822)\n    {\n        _2829 = _2785.z > 1.0;\n    }\n    else\n    {\n        _2829 = _2822;\n    }\n    if (_2829)\n    {\n        return -1.0;\n    }\n    float _2837;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2837 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2837 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2785.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2785.z - ((_2837 * (1.0 + (0.5 * _2755))) / _2736);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2736;\n    float param_5 = _2736 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2755, 3.0)) * 0.5) / _2736;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    float _2890 = fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n    return _2890;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3789 = int(fa_shadows[25].x + 0.5);\n    if (_3789 < 1)\n    {\n        return 1.0;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 param = world;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _3806 = fa_vsm_sun(param, param_1, param_2);\n        return _3806;\n    }\n    float _3817 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param_3 = _3789 - 1;\n    if (_3817 > fa_shadow_split_at(param_3))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3829 = _3789 > 1;\n    bool _3836;\n    if (_3829)\n    {\n        _3836 = _3817 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3836 = _3829;\n    }\n    if (_3836)\n    {\n        ci = 1;\n    }\n    bool _3840 = _3789 > 2;\n    bool _3847;\n    if (_3840)\n    {\n        _3847 = _3817 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3847 = _3840;\n    }\n    if (_3847)\n    {\n        ci = 2;\n    }\n    bool _3851 = _3789 > 3;\n    bool _3858;\n    if (_3851)\n    {\n        _3858 = _3817 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3858 = _3851;\n    }\n    if (_3858)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3869 = min(_3789, 4);\n    float _3910;\n    for (int c = ci; c < _3869; c++)\n    {\n        int param_4 = c;\n        vec3 param_5 = world;\n        vec3 param_6 = n;\n        vec3 param_7 = l;\n        float _3889 = fa_shadow_cascade(param_4, param_5, param_6, param_7);\n        if (s >= 0.0)\n        {\n            s2 = _3889;\n            break;\n        }\n        if (_3889 < 0.0)\n        {\n            continue;\n        }\n        s = _3889;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_8 = ci - 1;\n                _3910 = fa_shadow_split_at(param_8);\n            }\n            else\n            {\n                _3910 = fa_shadows[28].w;\n            }\n            int param_9 = ci;\n            float _3929 = fa_shadows[25].y * max(fa_shadow_split_at(param_9) - _3910, 9.9999997473787516355514526367188e-05);\n            int param_10 = ci;\n            t = clamp((_3817 - (fa_shadow_split_at(param_10) - _3929)) / _3929, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3961;\n        if ((ci + 1) < _3789)\n        {\n            _3961 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3961 = 1.0;\n        }\n        s = mix(s, _3961, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4130 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4136;\n    if (_4130)\n    {\n        _4136 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4136 = _4130;\n    }\n    if (_4136)\n    {\n        float _4150 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4158 = vec4(fa_world_pos, 1.0);\n        float _4164 = dot(fa_mesh_fs_params[28], _4158);\n        if (_4164 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4183 = vec2(dot(fa_mesh_fs_params[26], _4158), dot(fa_mesh_fs_params[27], _4158)) / vec2(_4164);\n            float _4188 = (_4183.x * 0.5) + 0.5;\n            float _4192;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4192 = (_4183.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4192 = 0.5 - (_4183.y * 0.5);\n            }\n            bool _4208 = _4188 >= 0.0;\n            bool _4214;\n            if (_4208)\n            {\n                _4214 = _4188 < 1.0;\n            }\n            else\n            {\n                _4214 = _4208;\n            }\n            bool _4220;\n            if (_4214)\n            {\n                _4220 = _4192 >= 0.0;\n            }\n            else\n            {\n                _4220 = _4214;\n            }\n            bool _4226;\n            if (_4220)\n            {\n                _4226 = _4192 < 1.0;\n            }\n            else\n            {\n                _4226 = _4220;\n            }\n            if (_4226)\n            {\n                vec4 _4251 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4188, _4192) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4254 = _4251.w > 0.5;\n                bool _4270;\n                if (_4254)\n                {\n                    _4270 = abs(_4150 - _4251.x) <= (((0.00200000009499490261077880859375 * _4150) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4270 = _4254;\n                }\n                if (_4270)\n                {\n                    rt_hit = true;\n                    rt_vis = _4251.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4277 = !rt_hit;\n    bool _4284;\n    if (!_4277)\n    {\n        _4284 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4284 = _4277;\n    }\n    if (_4284)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4293 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4293;\n    }\n    if (rt_hit)\n    {\n        float _4300;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4300 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4300 = rt_vis;\n        }\n        return _4300;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4323 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4326 = _4323.w > 0.5;\n    bool _4336;\n    if (_4326)\n    {\n        _4336 = abs(d - _4323.x) <= tol;\n    }\n    else\n    {\n        _4336 = _4326;\n    }\n    if (_4336)\n    {\n        best = min(best, mod(floor(_4323.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3469 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3476;\n    if (!_3469)\n    {\n        _3476 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3476 = _3469;\n    }\n    if (_3476)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3489 = fa_light_texel(param);\n    float _3490 = _3489.x;\n    if (_3490 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3499 = int(_3490 + 0.5);\n    int param_1 = _3499;\n    vec4 _3503 = fa_light_texel(param_1);\n    int param_2 = _3499 + 1;\n    vec4 _3508 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3511 = _3503.y;\n    if (_3511 > 0.0)\n    {\n        float _3528 = 1.0 - smoothstep(0.75 * _3511, _3511, length(world - fa_shadows[27].xyz));\n        fade = _3528;\n        if (_3528 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3503.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3552 = (_3499 + 2) + (face * 6);\n    int param_4 = _3552;\n    int param_5 = _3552 + 1;\n    int param_6 = _3552 + 3;\n    vec4 _3566 = fa_light_texel(param_6);\n    int param_7 = _3552 + 4;\n    vec4 _3571 = fa_light_texel(param_7);\n    int param_8 = _3552 + 5;\n    vec4 _3576 = fa_light_texel(param_8);\n    float _3588 = _3576.x * max(dot(_3566, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3593 = clamp(dot(n, l), 0.0, 1.0);\n    float _3616 = clamp(dot(n, _3566.xyz), -1.0, 1.0);\n    float _3635 = min(sqrt(1.0 - (_3616 * _3616)) / max(abs(dot(n, world - lpos)) / max(dot(_3566, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3638 = _3508.y;\n    float _3640;\n    if (_3638 > 0.0)\n    {\n        _3640 = _3638;\n    }\n    else\n    {\n        _3640 = 1.5 * _3588;\n    }\n    vec4 _3660 = vec4(world + (n * (_3640 * sqrt(1.0 - (_3593 * _3593)))), 1.0);\n    float _3664 = dot(_3566, _3660);\n    float _3667 = _3576.y;\n    if (_3664 < _3667)\n    {\n        return 1.0;\n    }\n    vec2 _3682 = vec2(dot(fa_light_texel(param_4), _3660), dot(fa_light_texel(param_5), _3660)) / vec2(_3664);\n    float _3684 = _3682.x;\n    bool _3687 = _3684 < _3571.x;\n    bool _3696;\n    if (!_3687)\n    {\n        _3696 = _3684 > _3571.z;\n    }\n    else\n    {\n        _3696 = _3687;\n    }\n    bool _3705;\n    if (!_3696)\n    {\n        _3705 = _3682.y < _3571.y;\n    }\n    else\n    {\n        _3705 = _3696;\n    }\n    bool _3714;\n    if (!_3705)\n    {\n        _3714 = _3682.y > _3571.w;\n    }\n    else\n    {\n        _3714 = _3705;\n    }\n    if (_3714)\n    {\n        return 1.0;\n    }\n    float _3720 = _3508.x;\n    float _3722;\n    if (_3720 > 0.0)\n    {\n        _3722 = _3720;\n    }\n    else\n    {\n        _3722 = 1.5 * _3588;\n    }\n    vec2 param_9 = _3682;\n    vec4 param_10 = _3571;\n    float param_11 = _3664 - (_3722 * (1.0 + (0.5 * _3635)));\n    float param_12 = _3588;\n    float param_13 = 1.0;\n    float param_14 = _3576.z * 0.25;\n    float param_15 = (_3588 * min(_3635, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3667, _3576.z);\n    int param_17 = int(_3503.z + 0.5);\n    float param_18 = _3503.w;\n    float _3773 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3773, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4356 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4362;\n    if (_4356)\n    {\n        _4362 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4362 = _4356;\n    }\n    bool _4368;\n    if (_4362)\n    {\n        _4368 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4368 = _4362;\n    }\n    if (_4368)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4380 = fa_light_texel(param);\n        float _4381 = _4380.z;\n        if (_4381 > 0.5)\n        {\n            traced = true;\n            float _4394 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4400 = ((0.00200000009499490261077880859375 * _4394) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4406 = vec4(world, 1.0);\n            float _4411 = dot(fa_mesh_fs_params[28], _4406);\n            if (_4411 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4428 = vec2(dot(fa_mesh_fs_params[26], _4406), dot(fa_mesh_fs_params[27], _4406)) / vec2(_4411);\n                float _4433 = (_4428.x * 0.5) + 0.5;\n                float _4437;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4437 = (_4428.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4437 = 0.5 - (_4428.y * 0.5);\n                }\n                bool _4453 = _4433 >= 0.0;\n                bool _4459;\n                if (_4453)\n                {\n                    _4459 = _4433 < 1.0;\n                }\n                else\n                {\n                    _4459 = _4453;\n                }\n                bool _4465;\n                if (_4459)\n                {\n                    _4465 = _4437 >= 0.0;\n                }\n                else\n                {\n                    _4465 = _4459;\n                }\n                bool _4471;\n                if (_4465)\n                {\n                    _4471 = _4437 < 1.0;\n                }\n                else\n                {\n                    _4471 = _4465;\n                }\n                if (_4471)\n                {\n                    ivec2 _4478 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4489 = clamp(ivec2(vec2(_4433, _4437) * fa_mesh_fs_params[24].zw), ivec2(0), _4478 - ivec2(1));\n                    float _4493;\n                    if (_4381 < 1.5)\n                    {\n                        _4493 = 1.0;\n                    }\n                    else\n                    {\n                        _4493 = (_4381 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4508 = texelFetch(fa_screen_tex_fa_shadow_smp, _4489, 0);\n                    bool _4511 = _4508.w > 0.5;\n                    bool _4521;\n                    if (_4511)\n                    {\n                        _4521 = abs(_4394 - _4508.x) <= _4400;\n                    }\n                    else\n                    {\n                        _4521 = _4511;\n                    }\n                    if (_4521)\n                    {\n                        best = mod(floor(_4508.z / _4493), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4489 + ivec2(-1);\n                        ivec2 param_2 = _4478;\n                        float param_3 = _4394;\n                        float param_4 = _4400;\n                        float param_5 = _4493;\n                        float param_6 = best;\n                        float _4546 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4546;\n                        ivec2 param_7 = _4489 + ivec2(0, -1);\n                        ivec2 param_8 = _4478;\n                        float param_9 = _4394;\n                        float param_10 = _4400;\n                        float param_11 = _4493;\n                        float param_12 = _4546;\n                        float _4561 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4561;\n                        ivec2 param_13 = _4489 + ivec2(1, -1);\n                        ivec2 param_14 = _4478;\n                        float param_15 = _4394;\n                        float param_16 = _4400;\n                        float param_17 = _4493;\n                        float param_18 = _4561;\n                        float _4576 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4576;\n                        ivec2 param_19 = _4489 + ivec2(-1, 0);\n                        ivec2 param_20 = _4478;\n                        float param_21 = _4394;\n                        float param_22 = _4400;\n                        float param_23 = _4493;\n                        float param_24 = _4576;\n                        float _4591 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4591;\n                        ivec2 param_25 = _4489 + ivec2(1, 0);\n                        ivec2 param_26 = _4478;\n                        float param_27 = _4394;\n                        float param_28 = _4400;\n                        float param_29 = _4493;\n                        float param_30 = _4591;\n                        float _4606 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4606;\n                        ivec2 param_31 = _4489 + ivec2(-1, 1);\n                        ivec2 param_32 = _4478;\n                        float param_33 = _4394;\n                        float param_34 = _4400;\n                        float param_35 = _4493;\n                        float param_36 = _4606;\n                        float _4621 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4621;\n                        ivec2 param_37 = _4489 + ivec2(0, 1);\n                        ivec2 param_38 = _4478;\n                        float param_39 = _4394;\n                        float param_40 = _4400;\n                        float param_41 = _4493;\n                        float param_42 = _4621;\n                        float _4636 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4636;\n                        ivec2 param_43 = _4489 + ivec2(1);\n                        ivec2 param_44 = _4478;\n                        float param_45 = _4394;\n                        float param_46 = _4400;\n                        float param_47 = _4493;\n                        float param_48 = _4636;\n                        float _4651 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4651;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4654 = !traced;\n    bool _4661;\n    if (!_4654)\n    {\n        _4661 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4661 = _4654;\n    }\n    if (_4661)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4674 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4674;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6808 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6815;\n    if (!_6808)\n    {\n        _6815 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6815 = _6808;\n    }\n    if (_6815)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6828 = fa_light_texel(param);\n    float _6829 = _6828.y;\n    float len = _6829;\n    if (_6829 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6839 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6847;\n    if (_6839)\n    {\n        _6847 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6847 = _6839;\n    }\n    vec4 _6848;\n    if (_6847)\n    {\n        _6848 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6848 = fa_mesh_fs_params[0];\n    }\n    float _6859 = length(world - _6848.xyz);\n    float _6868 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6859);\n    if (_6868 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6874 = len;\n    float _6877 = min(_6874, 0.89999997615814208984375 * dist);\n    len = _6877;\n    float _6882 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6859);\n    float _6887 = _6882 + (0.5 * _6877);\n    vec3 _6893 = world + (gn * _6882);\n    float _6895 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6956;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6910 = (float(k) + _6895) * 0.083333335816860198974609375;\n        vec3 _6918 = _6893 + (l * (_6910 * len));\n        vec4 _6924 = vec4(_6918, 1.0);\n        float _6929 = dot(fa_mesh_fs_params[28], _6924);\n        if (_6929 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6947 = vec2(dot(fa_mesh_fs_params[26], _6924), dot(fa_mesh_fs_params[27], _6924)) / vec2(_6929);\n        float _6951 = _6947.x * 0.5;\n        float _6952 = _6951 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6956 = (_6947.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6956 = 0.5 - (_6947.y * 0.5);\n        }\n        bool _6972 = _6952 < 0.0;\n        bool _6979;\n        if (!_6972)\n        {\n            _6979 = _6952 >= 1.0;\n        }\n        else\n        {\n            _6979 = _6972;\n        }\n        bool _6986;\n        if (!_6979)\n        {\n            _6986 = _6956 < 0.0;\n        }\n        else\n        {\n            _6986 = _6979;\n        }\n        bool _6993;\n        if (!_6986)\n        {\n            _6993 = _6956 >= 1.0;\n        }\n        else\n        {\n            _6993 = _6986;\n        }\n        if (_6993)\n        {\n            break;\n        }\n        vec4 _7017 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6952, _6956) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7017.w < 0.5)\n        {\n            continue;\n        }\n        float _7035 = (dot(fa_mesh_fs_params[29].xyz, _6918) + fa_mesh_fs_params[29].w) - _7017.x;\n        if ((_7035 > _6882) && (_7035 < _6887))\n        {\n            occ = max(occ, (1.0 - (_6910 * _6910)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6952, 0.5 - _6951), min(_6956, 1.0 - _6956))));\n        }\n    }\n    return 1.0 - (occ * _6868);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7695 = fa_baked_keep(param);\n    if (_7695 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7721 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12176 = _7721.color;\n    float _12177 = _7721.attenuation;\n    float _12178 = _7721.shadow;\n    bool _7724 = _7721.type == 0;\n    if (_7724 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7721.direction;\n        float _7735 = fa_shadow_factor(param_5, param_6);\n        _12178 = _7735;\n        _12176 *= _7735;\n    }\n    else\n    {\n        bool _7746 = _7721.type != 0;\n        bool _7752;\n        if (_7746)\n        {\n            _7752 = _12177 > 0.0;\n        }\n        else\n        {\n            _7752 = _7746;\n        }\n        if (_7752)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7721.direction;\n            float _7771 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12178 = _7771;\n            _12176 *= _7771;\n        }\n    }\n    bool _7781 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7787;\n    if (_7781)\n    {\n        _7787 = _12177 > 0.0;\n    }\n    else\n    {\n        _7787 = _7781;\n    }\n    if (_7787)\n    {\n        float _7794;\n        if (_7724)\n        {\n            _7794 = 1000000000.0;\n        }\n        else\n        {\n            _7794 = _7721._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7721.direction;\n        float param_18 = _7794;\n        float _7812 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12178 *= _7812;\n        _12176 *= _7812;\n    }\n    float _7825 = _12177;\n    float _7826 = _7825 * _7695;\n    _12177 = _7826;\n    vec3 _7830 = _12176;\n    vec3 _7831 = _7830 * _7695;\n    _12176 = _7831;\n    return LightSample(_7721.direction, _7831, _7826, _12178, _7721._distance, _7721.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7902 = v - (n * dot(v, n));\n    vec3 t = _7902;\n    float _7906 = dot(_7902, _7902);\n    float l2 = _7906;\n    if (_7906 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7916;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7916 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7916 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7916;\n        l2 = dot(_7916, _7916);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8303;\n    if ((j == 0) || (j == 7))\n    {\n        _8303 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8313;\n        if ((j == 3) || (j == 4))\n        {\n            _8313 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8313 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8303 = _8313;\n    }\n    float _8334;\n    if ((j == 1) || (j == 2))\n    {\n        _8334 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8343;\n        if ((j == 5) || (j == 6))\n        {\n            _8343 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8343 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8334 = _8343;\n    }\n    return (pc + (ex * _8303)) + (ey * _8334);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7951 = dot(a, a);\n    float _7955 = dot(b, b);\n    if ((_7951 < 1.0000000195414813782625560981111e-24) || (_7955 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7969 = a * inversesqrt(_7951);\n    vec3 _7974 = b * inversesqrt(_7955);\n    float _7978 = dot(_7969, _7974);\n    float _7981 = abs(_7978);\n    float g = (((((((((((0.0416471660137176513671875 * _7981) - 0.1924748718738555908203125) * _7981) + 0.4179156124591827392578125) * _7981) - 0.616057217121124267578125) * _7981) + 0.777722418308258056640625) * _7981) - 0.999542415142059326171875) * _7981) + 1.570791721343994140625;\n    if (_7978 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7978 * _7978), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7969, _7974) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8038 = a.z > 0.0;\n    bool _8042 = b.z > 0.0;\n    if (_8038 && _8042)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8038 != _8042)\n        {\n            vec3 _8077 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8077.z = 0.0;\n            if (_8038)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8077;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8077;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8077;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8077;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8126 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8152 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8178 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8204 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8126;\n    vec3 param_1 = _8152;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8152;\n    vec3 param_7 = _8178;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8178;\n    vec3 param_13 = _8204;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8204;\n    vec3 param_19 = _8126;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8372 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8390;\n    for (int k = 0; k < (2 * _8372); k++)\n    {\n        bool _8387 = k >= _8372;\n        if (_8387)\n        {\n            _8390 = k - _8372;\n        }\n        else\n        {\n            _8390 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8372 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8436 = 2 * _8390;\n            int param_4 = _8436 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8436 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8436 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8473 = bvec4(_8387);\n        vec4 param_16 = vec4(_8473.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8473.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8473.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8473.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8484 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8387)\n        {\n            vec2 _12466 = sum;\n            _12466.y = _12466.y + _8484;\n            sum = _12466;\n        }\n        else\n        {\n            vec2 _12469 = sum;\n            _12469.x = _12469.x + _8484;\n            sum = _12469;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8508 = fa_light_base(param);\n    int param_1 = _8508;\n    int param_2 = _8508 + 1;\n    int param_3 = _8508 + 2;\n    int param_4 = _8508 + 4;\n    vec4 _8530 = fa_light_texel(param_4);\n    int param_5 = _8508 + 5;\n    vec4 _8535 = fa_light_texel(param_5);\n    int param_6 = _8508 + 6;\n    vec4 _8540 = fa_light_texel(param_6);\n    float _8541 = _8540.w;\n    vec3 _8546 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8548 = _8541 < 1.5;\n    bool _8555;\n    if (_8548)\n    {\n        _8555 = dot(normalize(fa_light_texel(param_3).xyz), _8546) >= 0.0;\n    }\n    else\n    {\n        _8555 = _8548;\n    }\n    if (_8555)\n    {\n        return vec3(0.0);\n    }\n    bool _8564 = (_8541 > 0.5) && _8548;\n    float _8568 = _8564 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8571 = _8530.xyz;\n    float _8573 = _8530.w;\n    vec3 _8579 = _8535.xyz;\n    float _8581 = _8535.w;\n    vec3 up = _8579 * (_8581 * _8568);\n    float _8587;\n    if (_8564)\n    {\n        _8587 = (3.1415927410125732421875 * _8573) * _8573;\n    }\n    else\n    {\n        _8587 = (4.0 * _8573) * _8581;\n    }\n    if (_8541 > 1.5)\n    {\n        vec3 _8613 = cross(_8571, -_8546);\n        vec3 perp = _8613;\n        float _8617 = dot(_8613, _8613);\n        vec3 _8620;\n        if (_8617 > 1.0000000133514319600180897396058e-10)\n        {\n            _8620 = perp * inversesqrt(_8617);\n        }\n        else\n        {\n            _8620 = _8579;\n        }\n        perp = _8620;\n        up = _8620 * _8581;\n    }\n    float _8641 = max(_8587, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8651 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8651;\n    vec3 param_10 = n;\n    vec3 param_11 = _8546;\n    vec3 param_12 = _8651;\n    vec3 param_13 = n;\n    vec3 param_14 = _8571 * (_8573 * _8568);\n    vec3 param_15 = _8651;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8682 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8682;\n    vec2 param_21 = _8682 + vec2(64.0, 0.0);\n    vec4 _8692 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8541;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8704 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8704.x) + (((f0 * _8692.x) + ((vec3(f90) - f0) * _8692.y)) * _8704.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8546, _8546)) + _8641) / _8641) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6419 = 1.0 / alpha;\n    return ((2.0 + _6419) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6419)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6454 = max(dot(L.nc, l), 0.0);\n    float _6460 = max(dot(L.nc, h), 0.0);\n    float _6469 = ((_6460 * _6460) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6469) * _6469)) * (0.5 / max(mix((2.0 * _6454) * L.coat_ndv, _6454 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6454)) * _6454;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8741;\n    if (L.sheen_on)\n    {\n        _8741 = L.sheen_scale;\n    }\n    else\n    {\n        _8741 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8741);\n    vec3 _8754 = normalize(l + v);\n    int param = li;\n    vec3 _8765 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8774 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8754), 0.0);\n        float param_3 = _8774;\n        float param_4 = ndv;\n        result += ((L.sheen * _8765) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8774)) * _8774) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8754;\n        float param_8 = max(dot(v, _8754), 0.0);\n        result += (_8765 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6322 = tdh / at;\n    float _6326 = bdh / ab;\n    float _6338 = ((_6322 * _6322) + (_6326 * _6326)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6338) * _6338);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6522 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6526 = max(_6522 * 0.25, 1.0);\n    float _6548 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6552 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6548) * pow(sqrt(max(1.0 - (_6548 * _6548), 0.0)), _6522)) * (_6522 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6552) * pow(sqrt(max(1.0 - (_6552 * _6552), 0.0)), _6526)) * (_6526 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6599 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6612 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6678 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6678) * _6678);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6612 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6599);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6612;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6612 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6599, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6599));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5586 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5589 = _5586.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5589 * _5589, exp2((-9.27999973297119140625) * ndv)) * _5589) + _5586.y)) + _5586.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5019 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5026 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5033 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5039 = dot(bx.xyz, d);\n    float _5043 = dot(by.xyz, d);\n    float _5047 = dot(bz.xyz, d);\n    float _5053;\n    if (_5039 > 9.9999999747524270787835121154785e-07)\n    {\n        _5053 = (1.0 - _5019) / _5039;\n    }\n    else\n    {\n        float _5067;\n        if (_5039 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5067 = ((-1.0) - _5019) / _5039;\n        }\n        else\n        {\n            _5067 = 1000000015047466219876688855040.0;\n        }\n        _5053 = _5067;\n    }\n    float tx = _5053;\n    float _5084;\n    if (_5043 > 9.9999999747524270787835121154785e-07)\n    {\n        _5084 = (1.0 - _5026) / _5043;\n    }\n    else\n    {\n        float _5097;\n        if (_5043 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5097 = ((-1.0) - _5026) / _5043;\n        }\n        else\n        {\n            _5097 = 1000000015047466219876688855040.0;\n        }\n        _5084 = _5097;\n    }\n    float ty = _5084;\n    float _5113;\n    if (_5047 > 9.9999999747524270787835121154785e-07)\n    {\n        _5113 = (1.0 - _5033) / _5047;\n    }\n    else\n    {\n        float _5126;\n        if (_5047 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5126 = ((-1.0) - _5033) / _5047;\n        }\n        else\n        {\n            _5126 = 1000000015047466219876688855040.0;\n        }\n        _5113 = _5126;\n    }\n    float _5138 = tx;\n    float _5141 = (_5138 > 0.0) ? _5138 : 1000000015047466219876688855040.0;\n    tx = _5141;\n    float _5142 = ty;\n    float _5145 = (_5142 > 0.0) ? _5142 : 1000000015047466219876688855040.0;\n    ty = _5145;\n    float _5155 = min(_5141, min(_5145, (_5113 > 0.0) ? _5113 : 1000000015047466219876688855040.0));\n    if (_5155 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5171 = (fa_world_pos + (d * _5155)) - posw.xyz;\n    vec3 _5176;\n    if (dot(_5171, _5171) > 1.0000000133514319600180897396058e-10)\n    {\n        _5176 = normalize(_5171);\n    }\n    else\n    {\n        _5176 = d;\n    }\n    return _5176;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4852;\n    if (lv == 0)\n    {\n        _4852 = 0.0;\n    }\n    else\n    {\n        _4852 = res + 2.0;\n    }\n    float _4862;\n    if (lv == 0)\n    {\n        _4862 = 0.0;\n    }\n    else\n    {\n        _4862 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4852, _4862)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4908;\n    if (res > 64.5)\n    {\n        _4908 = 5.0;\n    }\n    else\n    {\n        _4908 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4923 = clamp(rough, 0.0, 1.0) * (_4908 - 1.0);\n    int _4930 = int(min(floor(_4923), _4908 - 2.0));\n    float _4935 = _4923 - float(_4930);\n    vec3 param = d;\n    vec2 _4939 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4930;\n    vec2 param_4 = _4939;\n    vec3 _4949 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4935 < 0.00200000009499490261077880859375)\n    {\n        return _4949;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4930 + 1;\n    vec2 param_8 = _4939;\n    return mix(_4949, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4935));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5202 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5206 = _5202 > 0.0005000000237487256526947021484375;\n    bool _5213;\n    if (_5206)\n    {\n        _5213 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5213 = _5206;\n    }\n    if (_5213)\n    {\n        float _5219 = rough * rough;\n        float _5248 = 0.60000002384185791015625 * _5219;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5219)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5248, 0.0500000007450580596923828125 + _5248, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5219 * 0.60000002384185791015625)) * _5202;\n    }\n    vec4 _5312;\n    vec4 _5333;\n    vec4 _5347;\n    vec4 _5361;\n    vec4 _5375;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5202;\n        bool _5302;\n        if (_5206)\n        {\n            _5302 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5302 = _5206;\n        }\n        bool run = _5302;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5312 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5312 = fa_mesh_fs_params[47];\n            }\n            origin = _5312.xy;\n            res = _5312.z;\n            wgt = _5312.w;\n            run = _5312.w > 0.0;\n            if (t == 1)\n            {\n                _5333 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5333 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5347 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5347 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5361 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5361 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5375 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5375 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5333;\n                vec4 param_2 = _5347;\n                vec4 param_3 = _5361;\n                vec4 param_4 = _5375;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6142 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6142, _6142) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6142), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6170;\n            if (L.aniso >= 0.0)\n            {\n                _6170 = L.b;\n            }\n            else\n            {\n                _6170 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6170, v), _6170), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6201 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6201.x) + (vec3(L.f90) * _6201.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6271 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6271.x) + _6271.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7139 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7143 = fa_xm_origin(param_1);\n    vec2 _7149 = (uv * _7139) - vec2(0.5);\n    vec2 _7152 = fract(_7149);\n    vec2 _7155 = floor(_7149);\n    vec2 param_2 = _7139;\n    vec2 param_3 = _7143;\n    vec2 param_4 = _7155;\n    vec2 param_5 = _7139;\n    vec2 param_6 = _7143;\n    vec2 param_7 = _7155 + vec2(1.0, 0.0);\n    vec2 param_8 = _7139;\n    vec2 param_9 = _7143;\n    vec2 param_10 = _7155 + vec2(0.0, 1.0);\n    vec2 param_11 = _7139;\n    vec2 param_12 = _7143;\n    vec2 param_13 = _7155 + vec2(1.0);\n    vec3 _7197 = vec3(_7152.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7197), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7197), vec3(_7152.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7216 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7220 = clamp(lod, 0.0, _7216);\n    int _7224 = int(floor(_7220));\n    int param = _7224;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7234 = float(_7224);\n    float _7235 = _7220 - _7234;\n    bool _7237 = _7235 > 0.001000000047497451305389404296875;\n    bool _7244;\n    if (_7237)\n    {\n        _7244 = _7234 < _7216;\n    }\n    else\n    {\n        _7244 = _7237;\n    }\n    if (_7244)\n    {\n        int param_2 = _7224 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7235));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7270 = fa_env_brdf(param, param_1);\n    vec3 _7294 = ((vec3(1.0) - clamp((f0 * _7270.x) + (vec3(f90) * _7270.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7294;\n    float _7300 = max(s.thickness, 0.0);\n    bool _7305 = _7300 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7305)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7300);\n    }\n    bool _7330 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7336;\n    if (_7330)\n    {\n        _7336 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7336 = _7330;\n    }\n    bool _7343;\n    if (!_7336)\n    {\n        _7343 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7343 = _7336;\n    }\n    if (_7343)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7358 = vec4(fa_world_pos, 1.0);\n    float _7363 = dot(fa_mesh_fs_params[28], _7358);\n    vec2 uv0 = vec2(0.5);\n    if (_7363 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7381 = vec2(dot(fa_mesh_fs_params[26], _7358), dot(fa_mesh_fs_params[27], _7358)) / vec2(_7363);\n        float _7389;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7389 = (_7381.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7389 = 0.5 - (_7381.y * 0.5);\n        }\n        uv0 = vec2((_7381.x * 0.5) + 0.5, _7389);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7410 = fa_xm_size(param_2);\n        vec2 _7418 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7410);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7418), 0).w > 0.5)\n        {\n            int _7438 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7461 = abs(dx) > _7438;\n                    bool _7469;\n                    if (!_7461)\n                    {\n                        _7469 = abs(dy) > _7438;\n                    }\n                    else\n                    {\n                        _7469 = _7461;\n                    }\n                    if (_7469)\n                    {\n                        continue;\n                    }\n                    vec4 _7490 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7418 + vec2(float(dx), float(dy)), vec2(0.0), _7410 - vec2(1.0))), 0);\n                    if (_7490.w > 0.5)\n                    {\n                        acc += _7490.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7294 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7305)\n    {\n        vec4 _7538 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7300), 1.0);\n        float _7543 = dot(fa_mesh_fs_params[28], _7538);\n        uv = vec2(0.5);\n        if (_7543 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7560 = vec2(dot(fa_mesh_fs_params[26], _7538), dot(fa_mesh_fs_params[27], _7538)) / vec2(_7543);\n            float _7568;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7568 = (_7560.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7568 = 0.5 - (_7560.y * 0.5);\n            }\n            uv = vec2((_7560.x * 0.5) + 0.5, _7568);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4002 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4005;\n            if (_4002 == 0)\n            {\n                _4005 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4013;\n                if (_4002 == 1)\n                {\n                    _4013 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4021;\n                    if (_4002 == 2)\n                    {\n                        _4021 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4029;\n                        if (_4002 == 3)\n                        {\n                            _4029 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4039 = bvec3(_4002 == 4);\n                            _4029 = vec3(_4039.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4039.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4039.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4021 = _4029;\n                    }\n                    _4013 = _4021;\n                }\n                _4005 = _4013;\n            }\n            paint = mix(_4005, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4061 = int(fa_shadows[25].x + 0.5);\n    float _4071 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4074 = _4061 > 0;\n    bool _4083;\n    if (_4074)\n    {\n        int param = _4061 - 1;\n        _4083 = _4071 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4083 = _4074;\n    }\n    if (_4083)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4087 = _4061 > 1;\n        bool _4094;\n        if (_4087)\n        {\n            _4094 = _4071 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4094 = _4087;\n        }\n        if (_4094)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4098 = _4061 > 2;\n        bool _4105;\n        if (_4098)\n        {\n            _4105 = _4071 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4105 = _4098;\n        }\n        if (_4105)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4109 = _4061 > 3;\n        bool _4116;\n        if (_4109)\n        {\n            _4116 = _4071 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4116 = _4109;\n        }\n        if (_4116)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8926 = ivec2(frag) & ivec2(3);\n    int _8929 = _8926.x;\n    int _8932 = _8926.y;\n    int _8933 = _8932 & 1;\n    int _8946 = _8932 >> 1;\n    return (float((4 * ((2 * ((_8929 & 1) ^ _8933)) + _8933)) + ((2 * ((_8929 >> 1) ^ _8946)) + _8946)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8969 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8969)\n    {\n        vec3 param = c;\n        vec3 _8974 = fa_linear_to_srgb(param);\n        c = _8974;\n    }\n    float _8979 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8984;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8994;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8994 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8994 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8994, 0.0);\n        _8984 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8984 = 0.5;\n    }\n    c = floor((c * _8979) + vec3(_8984)) / vec3(_8979);\n    if (_8969)\n    {\n        vec3 param_2 = c;\n        vec3 _9024 = fa_srgb_to_linear(param_2);\n        c = _9024;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11697 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11697 = -_11697;\n    }\n    vec2 param = fa_uv;\n    vec2 _10839 = fa_retro_uv(param);\n    bool _10846 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10854;\n    if (_10846)\n    {\n        _10854 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10854 = _10846;\n    }\n    vec4 _10855;\n    if (_10854)\n    {\n        _10855 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10855 = fa_mesh_fs_params[0];\n    }\n    vec3 _10867 = normalize(_10855.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11697, fa_world_tangent, _10839, fa_vertex_color, _10867, gl_FrontFacing);\n    Surface _10875 = fa_standard_surface(param_2);\n    vec3 _11728 = _10875.albedo;\n    float _11729 = _10875.alpha;\n    vec3 _11730 = _10875.normal;\n    float _11731 = _10875.metallic;\n    float _11732 = _10875.roughness;\n    float _11733 = _10875.occlusion;\n    vec3 _11734 = _10875.emission;\n    float _11735 = _10875.clearcoat;\n    float _11736 = _10875.clearcoat_roughness;\n    vec3 _11737 = _10875.sheen_color;\n    float _11738 = _10875.sheen_roughness;\n    float _11739 = _10875.anisotropy;\n    float _11740 = _10875.anisotropy_rotation;\n    float _11741 = _10875.specular;\n    float _11742 = _10875.ior;\n    vec3 _11743 = _10875.specular_color;\n    float _11744 = _10875.transmission;\n    float _11745 = _10875.thickness;\n    vec3 _11746 = _10875.attenuation_color;\n    float _11747 = _10875.attenuation_distance;\n    float _11748 = _10875.hair;\n    float _11749 = _10875.hair_shift;\n    float _11750 = _10875.hair_secondary_shift;\n    vec3 _11751 = _10875.hair_secondary_color;\n    float _11752 = _10875.hair_wrap;\n    vec2 _11753 = _10875.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11697, fa_world_tangent, _10839, fa_vertex_color, _10867, gl_FrontFacing);\n    Surface param_4 = _10875;\n    surface(param_3, param_4);\n    _11728 = param_4.albedo;\n    _11729 = param_4.alpha;\n    _11730 = param_4.normal;\n    _11731 = param_4.metallic;\n    _11732 = param_4.roughness;\n    _11733 = param_4.occlusion;\n    _11734 = param_4.emission;\n    _11735 = param_4.clearcoat;\n    _11736 = param_4.clearcoat_roughness;\n    _11737 = param_4.sheen_color;\n    _11738 = param_4.sheen_roughness;\n    _11739 = param_4.anisotropy;\n    _11740 = param_4.anisotropy_rotation;\n    _11741 = param_4.specular;\n    _11742 = param_4.ior;\n    _11743 = param_4.specular_color;\n    _11744 = param_4.transmission;\n    _11745 = param_4.thickness;\n    _11746 = param_4.attenuation_color;\n    _11747 = param_4.attenuation_distance;\n    _11748 = param_4.hair;\n    _11749 = param_4.hair_shift;\n    _11750 = param_4.hair_secondary_shift;\n    _11751 = param_4.hair_secondary_color;\n    _11752 = param_4.hair_wrap;\n    _11753 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11697;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11728 = param_7;\n    _11730 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11728, _11729, _11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753);\n        vec3 param_10 = _11697;\n        fa_apply_weather(param_9, param_10);\n        _11728 = param_9.albedo;\n        _11729 = param_9.alpha;\n        _11730 = param_9.normal;\n        _11731 = param_9.metallic;\n        _11732 = param_9.roughness;\n        _11733 = param_9.occlusion;\n        _11734 = param_9.emission;\n        _11735 = param_9.clearcoat;\n        _11736 = param_9.clearcoat_roughness;\n        _11737 = param_9.sheen_color;\n        _11738 = param_9.sheen_roughness;\n        _11739 = param_9.anisotropy;\n        _11740 = param_9.anisotropy_rotation;\n        _11741 = param_9.specular;\n        _11742 = param_9.ior;\n        _11743 = param_9.specular_color;\n        _11744 = param_9.transmission;\n        _11745 = param_9.thickness;\n        _11746 = param_9.attenuation_color;\n        _11747 = param_9.attenuation_distance;\n        _11748 = param_9.hair;\n        _11749 = param_9.hair_shift;\n        _11750 = param_9.hair_secondary_shift;\n        _11751 = param_9.hair_secondary_color;\n        _11752 = param_9.hair_wrap;\n        _11753 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11728;\n    }\n    else\n    {\n        vec3 _10927 = normalize(_11730);\n        float _10934 = clamp(_11731, 0.0, 1.0);\n        float _10938 = clamp(_11732, 0.0500000007450580596923828125, 1.0);\n        float _10942 = _10938 * _10938;\n        float _10946 = _10942 * _10942;\n        float _10951 = max(dot(_10927, _10867), 9.9999997473787516355514526367188e-05);\n        float _10957 = 1.0 - _10934;\n        float _10958 = clamp(_11744, 0.0, 1.0) * _10957;\n        vec3 _10967 = (_11728 * _10957) * (1.0 - _10958);\n        vec3 _10974 = mix(vec3(0.039999999105930328369140625), _11728, vec3(_10934));\n        vec3 f0 = _10974;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11697, fa_world_tangent, _10839, fa_vertex_color, _10867, gl_FrontFacing);\n        Surface param_12 = Surface(_11728, _11729, _11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753);\n        vec3 param_13 = _10927;\n        vec3 param_14 = _10867;\n        float param_15 = _10934;\n        float param_16 = _10938;\n        vec3 param_17 = _10974;\n        FaLayers _10990 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10927;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10967) * _11733;\n        if (_10990.on)\n        {\n            lit *= _10990.base_scale;\n        }\n        int _11012 = fa_cl_ndir + fa_cl_local;\n        float _11100;\n        for (int ln = 0; ln < _11012; ln++)\n        {\n            int param_19 = ln;\n            int _11025 = fa_cl_light(param_19);\n            int param_20 = _11025;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11697;\n            bool _11038 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11045;\n            if (_11038)\n            {\n                int param_21 = _11025;\n                _11045 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11045 = _11038;\n            }\n            if (_11045)\n            {\n                int param_22 = _11025;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11697;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11025;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11064 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11071 = dot(_10927, _11064.direction);\n            float _11072 = max(_11071, 0.0);\n            float _11078 = _11064.attenuation * _11064.shadow;\n            vec3 _11083 = normalize(_11064.direction + _10867);\n            float _11088 = max(dot(_10927, _11083), 0.0);\n            float _11093 = max(dot(_10867, _11083), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10990.on)\n                {\n                    _11100 = _10990.f90;\n                }\n                else\n                {\n                    _11100 = 1.0;\n                }\n                int param_28 = _11025;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10927;\n                vec3 param_31 = _10867;\n                vec3 param_32 = _10967;\n                vec3 param_33 = f0;\n                float param_34 = _11100;\n                float param_35 = _10938;\n                float param_36 = _10951;\n                float param_37 = _11078;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10990.on)\n                {\n                    FaLayers param_38 = _10990;\n                    vec3 param_39 = area;\n                    int param_40 = _11025;\n                    vec3 param_41 = _10927;\n                    vec3 param_42 = _10867;\n                    vec3 param_43 = _11064.direction;\n                    float param_44 = _10951;\n                    float param_45 = _11078;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10990.on)\n                {\n                    FaLayers param_46 = _10990;\n                    vec3 param_47 = _10967;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10927;\n                    vec3 param_50 = _10867;\n                    vec3 param_51 = _11064.direction;\n                    vec3 param_52 = _11083;\n                    float param_53 = _11072;\n                    float param_54 = _10951;\n                    float param_55 = _11088;\n                    float param_56 = _11093;\n                    float param_57 = _10942;\n                    float param_58 = _10946;\n                    int param_59 = _11025;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11078));\n                }\n                else\n                {\n                    float _11202 = ((_11088 * _11088) * (_10946 - 1.0)) + 1.0;\n                    int param_60 = _11025;\n                    lit += (((_10967 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11093, 5.0))) * (((_10946 / ((3.1415927410125732421875 * _11202) * _11202)) * (0.5 / max(mix((2.0 * _11072) * _10951, _11072 + _10951, _10942), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11072))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11072 * _11078));\n                }\n            }\n            if (_11038 && (!fa_light_is_area))\n            {\n                float _11270 = clamp(-_11071, 0.0, 1.0);\n                if (_11270 > 0.0)\n                {\n                    int param_61 = _11025;\n                    lit += (((_10967 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11078 * _11270) * pow(clamp(dot(_10867, -_11064.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10990;\n        vec3 param_63 = _10927;\n        vec3 param_64 = _10867;\n        vec3 param_65 = f0;\n        float param_66 = _10938;\n        float param_67 = _11733;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10958 > 0.0)\n        {\n            float _11331;\n            if (_10990.on)\n            {\n                _11331 = _10990.f90;\n            }\n            else\n            {\n                _11331 = 1.0;\n            }\n            float _11339;\n            if (_10990.on)\n            {\n                _11339 = _10990.base_scale;\n            }\n            else\n            {\n                _11339 = 1.0;\n            }\n            Surface param_68 = Surface(_11728, _11729, _11730, _11731, _11732, _11733, _11734, _11735, _11736, _11737, _11738, _11739, _11740, _11741, _11742, _11743, _11744, _11745, _11746, _11747, _11748, _11749, _11750, _11751, _11752, _11753);\n            vec3 param_69 = _10927;\n            vec3 param_70 = _10867;\n            float param_71 = _10938;\n            vec3 param_72 = f0;\n            float param_73 = _11331;\n            float param_74 = _11339;\n            float param_75 = _10958;\n            float param_76 = fa_tr_blend;\n            vec3 _11363 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11363;\n        }\n        result = lit;\n    }\n    vec3 _11370 = result;\n    vec3 _11371 = _11370 + _11734;\n    result = _11371;\n    vec3 param_77 = _11371;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11380 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11387;\n    if (!_11380)\n    {\n        _11387 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11387 = _11380;\n    }\n    if (_11387)\n    {\n        bool _11403;\n        if (_10846)\n        {\n            _11403 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11403 = _10846;\n        }\n        vec4 _11404;\n        if (_11403)\n        {\n            _11404 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11404 = fa_mesh_fs_params[0];\n        }\n        vec3 _11414 = fa_world_pos - _11404.xyz;\n        float _11420 = dot(_11414, fa_mesh_fs_params[9].xyz);\n        bool _11424 = fa_mesh_fs_params[9].w > 0.5;\n        float _11425;\n        if (_11424)\n        {\n            _11425 = _11420;\n        }\n        else\n        {\n            _11425 = length(_11414);\n        }\n        float _11437 = _11425 - fa_mesh_fs_params[8].x;\n        if (_11437 > 0.0)\n        {\n            float _11446 = fa_mesh_fs_params[7].w * _11437;\n            float tau = _11446 * _11446;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11462;\n                if (_11424)\n                {\n                    _11462 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11420);\n                }\n                else\n                {\n                    bool _11482;\n                    if (_10846)\n                    {\n                        _11482 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11482 = _10846;\n                    }\n                    vec4 _11483;\n                    if (_11482)\n                    {\n                        _11483 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11483 = fa_mesh_fs_params[0];\n                    }\n                    _11462 = _11483.y;\n                }\n                float _11502 = mix(_11462, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11425, 0.0, 1.0));\n                float _11506 = fa_world_pos.y - _11502;\n                float _11511 = _11502 - fa_mesh_fs_params[8].z;\n                float _11516 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11519 = _11511 <= 0.0;\n                bool _11520 = !_11519;\n                bool _11526;\n                if (_11520)\n                {\n                    _11526 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11526 = _11519;\n                }\n                float _11527;\n                if (_11526)\n                {\n                    _11527 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11527 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11511, 80.0));\n                }\n                bool _11554;\n                if (_11520)\n                {\n                    _11554 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11554 = _11519;\n                }\n                float _11555;\n                if (_11554)\n                {\n                    _11555 = fa_mesh_fs_params[8].y * _11511;\n                }\n                else\n                {\n                    _11555 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11511, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11580 = _11516 <= 0.0;\n                bool _11587;\n                if (!_11580)\n                {\n                    _11587 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11587 = _11580;\n                }\n                float _11588;\n                if (_11587)\n                {\n                    _11588 = fa_mesh_fs_params[8].y * _11516;\n                }\n                else\n                {\n                    _11588 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11516, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11615;\n                if (abs(_11506) < 0.001000000047497451305389404296875)\n                {\n                    _11615 = _11527;\n                }\n                else\n                {\n                    _11615 = (_11588 - _11555) / _11506;\n                }\n                tau += (_11437 * max(_11615, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11425 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11668 = 1.0 - fa_tr_blend;\n        result /= vec3(_11668);\n        _11729 *= _11668;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11685 = fa_retro_depth(param_79);\n        result = _11685;\n    }\n    fa_frag_color = vec4(result, _11729);\n}\n\n",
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
            "inst_name": "_741",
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
            "inst_name": "_2438",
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
            "inst_name": "_8842",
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
            "inst_name": "_741",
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
            "inst_name": "_2438",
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
            "inst_name": "_8842",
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
            "inst_name": "_741",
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
            "inst_name": "_2438",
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
            "inst_name": "_8842",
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
            "inst_name": "_741",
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
            "inst_name": "_2438",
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
            "inst_name": "_8842",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 2) out vec3 fa_world_pos;\nlayout(location = 3) out vec3 fa_world_normal;\nlayout(location = 4) out vec4 fa_world_tangent;\nlayout(location = 6) out vec4 fa_vertex_color;\nlayout(location = 5) out vec2 fa_uv;\nlayout(location = 7) out float fa_pre_depth;\nlayout(location = 8) out vec3 fa_pre_r0;\nlayout(location = 9) out vec3 fa_pre_r1;\nlayout(location = 10) out vec3 fa_pre_r2;\nlayout(location = 11) out vec3 fa_vel_cur;\nlayout(location = 12) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_inst_d0;\nlayout(location = 10) in vec4 fa_inst_d1;\nlayout(location = 0) flat out vec4 fa_inst_v0;\nlayout(location = 1) flat out vec4 fa_inst_v1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nfloat raise;\nvec4 tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _167 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_167 >> 16) & 255), float((_167 >> 8) & 255), float(_167 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vec4 param_1 = fa_inst_d0;\n    vec4 param_2 = fa_inst_d1;\n    vec4 param_3 = vec4(0.0);\n    fa_instance_unpack(param_1, param_2, param_3);\n    fa_inst_v0 = fa_inst_d0;\n    fa_inst_v1 = fa_inst_d1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += raise;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _94 = fa_mesh_vs_params[11].x > 0.0;\n    bool _101;\n    if (_94)\n    {\n        _101 = p.w > 0.0;\n    }\n    else\n    {\n        _101 = _94;\n    }\n    if (_101)\n    {\n        vec2 _115 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _116 = p;\n        float _119 = p.w;\n        float _130 = p.w;\n        vec2 _131 = (floor(((_116.xy / vec2(_119)) * _115) + vec2(0.5)) / _115) * _130;\n        p.x = _131.x;\n        p.y = _131.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _143;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _143 = uv * p.w;\n    }\n    else\n    {\n        _143 = uv;\n    }\n    return _143;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _368;\n    if (has_prev)\n    {\n        _368 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _368 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _383 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _654 = _383.uv;\n    VertexData param_6 = _383;\n    vertex(param_6);\n    _654 = param_6.uv;\n    mat4 _391 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _398 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _417 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _398;\n    vec4 clip = _417;\n    vec4 param_7 = _417;\n    vec4 _423 = fa_retro_snap(param_7);\n    clip = _423;\n    vec2 param_8 = _654;\n    vec4 param_9 = _423;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_391 * _398).z;\n    fa_pre_r0 = vec3(_391[0].x, _391[1].x, _391[2].x);\n    fa_pre_r1 = vec3(_391[0].y, _391[1].y, _391[2].y);\n    fa_pre_r2 = vec3(_391[0].z, _391[1].z, _391[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_368)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _398).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 8) in vec3 fa_pre_r0;\nlayout(location = 9) in vec3 fa_pre_r1;\nlayout(location = 10) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 7) in float fa_pre_depth;\nlayout(location = 11) in vec3 fa_vel_cur;\nlayout(location = 12) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _243;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _243 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _243 = uv;\n    }\n    return _243;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _221 = fa_linear_to_srgb(param);\n        c = _221;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _230 = fa_srgb_to_linear(param_1);\n            c = _230;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _74;\n    if (i.front_facing)\n    {\n        _74 = i.world_normal;\n    }\n    else\n    {\n        _74 = -i.world_normal;\n    }\n    vec3 _98 = normalize(i.world_tangent.xyz - (_74 * dot(_74, i.world_tangent.xyz)));\n    vec3 _126 = normalize(((_98 * m.x) + ((cross(_74, _98) * i.world_tangent.w) * m.y)) + (_74 * m.z));\n    vec3 _129;\n    if (i.front_facing)\n    {\n        _129 = _126;\n    }\n    else\n    {\n        _129 = -_126;\n    }\n    return _129;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _295 = fa_tex_fix(param_2, param_3);\n    vec4 _1006 = base_t;\n    _1006.x = _295.x;\n    _1006.y = _295.y;\n    _1006.z = _295.z;\n    base_t = _1006;\n    vec4 _311 = (_1006 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _949 = i.world_normal;\n    vec2 _972 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _349 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_349 * 2.0) - vec3(1.0);\n        bool _357 = fa_mesh_fs_params[57].w > 0.5;\n        bool _364;\n        if (_357)\n        {\n            _364 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _364 = _357;\n        }\n        if (_364)\n        {\n            _972 = m.xy;\n        }\n        else\n        {\n            vec3 _373 = m;\n            vec2 _375 = _373.xy * fa_mesh_fs_params[6].x;\n            vec3 _1014 = _373;\n            _1014.x = _375.x;\n            _1014.y = _375.y;\n            m = _1014;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1014;\n            _949 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _406 = fa_tex_fix(param_12, param_13);\n    vec4 _1017 = mrt;\n    _1017.x = _406.x;\n    _1017.y = _406.y;\n    _1017.z = _406.z;\n    mrt = _1017;\n    vec4 _438 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _438.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _450 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _482 = fa_tex_fix(param_20, param_21);\n    float _954 = fa_mesh_fs_params[20].x;\n    float _955 = fa_mesh_fs_params[20].y;\n    float _958 = fa_mesh_fs_params[20].z;\n    float _957 = fa_mesh_fs_params[21].w;\n    float _960 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _954 *= _450.y;\n            _955 *= _450.z;\n            _957 *= _438.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _958 *= mrt.x;\n            _960 *= mrt.w;\n        }\n    }\n    return Surface(_311.xyz, _311.w, _949, clamp(fa_mesh_fs_params[5].x * _406.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _406.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_450.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _482), _954, _955, fa_mesh_fs_params[21].xyz, _957, _958, fa_mesh_fs_params[20].w, _960, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _972);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _820 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _820 = -_820;\n    }\n    vec2 param = fa_uv;\n    vec2 _652 = fa_retro_uv(param);\n    bool _660 = fa_mesh_fs_params[65].x > 0.0;\n    bool _668;\n    if (_660)\n    {\n        _668 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _668 = _660;\n    }\n    vec4 _669;\n    if (_668)\n    {\n        _669 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _669 = fa_mesh_fs_params[0];\n    }\n    vec3 _682 = normalize(_669.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _820, fa_world_tangent, _652, fa_vertex_color, _682, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _820, fa_world_tangent, _652, fa_vertex_color, _682, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _697 = normalize(param_3.normal);\n    vec3 _712 = normalize(vec3(dot(fa_pre_r0, _697), dot(fa_pre_r1, _697), dot(fa_pre_r2, _697)));\n    float _724 = _712.z;\n    vec2 e = _712.xy / vec2((abs(_712.x) + abs(_712.y)) + abs(_724));\n    if (_724 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _767 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _774;\n    if (_767)\n    {\n        _774 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _774 = _767;\n    }\n    if (_774)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_152",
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
            "inst_name": "_238",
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
            "inst_name": "_152",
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
            "inst_name": "_238",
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
            "inst_name": "_152",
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
            "inst_name": "_238",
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
            "inst_name": "_152",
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
            "inst_name": "_238",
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
