{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
  "slang": "glsl430",
  "params": [
    "glow"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _422 = _278.world_pos;\n    fa_world_pos = _422;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_422, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5814[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9010;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9010 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9010 = uv;\n    }\n    return _9010;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1713 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1720;\n    if (!_1713)\n    {\n        _1720 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1720 = _1713;\n    }\n    bool _1728;\n    if (!_1720)\n    {\n        _1728 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1728 = _1720;\n    }\n    bool _1735;\n    if (!_1728)\n    {\n        _1735 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1735 = _1728;\n    }\n    bool _1742;\n    if (!_1735)\n    {\n        _1742 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1742 = _1735;\n    }\n    if (_1742)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1752 = vec4(world_pos, 1.0);\n    float _1758 = dot(fa_mesh_fs_params[16], _1752);\n    if (!(_1758 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1780 = vec2(dot(fa_mesh_fs_params[14], _1752), dot(fa_mesh_fs_params[15], _1752)) / vec2(_1758);\n    int _1784 = int(fa_mesh_fs_params[18].x);\n    int _1788 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1788) + clamp(int(floor(((_1780.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1788 - 1)) * _1784)) + clamp(int(floor(((_1780.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1784 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1864 = fa_cluster_texel(param);\n    return ivec2(int(_1864.x), int(_1864.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7757 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7760 = fwidth(_7757);\n    bool _7763 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7770;\n    if (!_7763)\n    {\n        _7770 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7770 = _7763;\n    }\n    if (_7770)\n    {\n        fa_rt_slope = min(1.5 * _7760, 0.100000001490116119384765625 * _7757);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7785 = fa_cluster_lookup(param);\n    fa_cl_slot = _7785.x;\n    fa_cl_local = _7785.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8994 = fa_linear_to_srgb(param);\n        c = _8994;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9002 = fa_srgb_to_linear(param_1);\n            c = _9002;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _635;\n    if (i.front_facing)\n    {\n        _635 = i.world_normal;\n    }\n    else\n    {\n        _635 = -i.world_normal;\n    }\n    vec3 _659 = normalize(i.world_tangent.xyz - (_635 * dot(_635, i.world_tangent.xyz)));\n    vec3 _686 = normalize(((_659 * m.x) + ((cross(_635, _659) * i.world_tangent.w) * m.y)) + (_635 * m.z));\n    vec3 _689;\n    if (i.front_facing)\n    {\n        _689 = _686;\n    }\n    else\n    {\n        _689 = -_686;\n    }\n    return _689;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9156 = fa_tex_fix(param_2, param_3);\n    vec4 _12587 = base_t;\n    _12587.x = _9156.x;\n    _12587.y = _9156.y;\n    _12587.z = _9156.z;\n    base_t = _12587;\n    vec4 _9170 = (_12587 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12296 = i.world_normal;\n    vec2 _12319 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9205 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9205 * 2.0) - vec3(1.0);\n        bool _9212 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9219;\n        if (_9212)\n        {\n            _9219 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9219 = _9212;\n        }\n        if (_9219)\n        {\n            _12319 = m.xy;\n        }\n        else\n        {\n            vec3 _9228 = m;\n            vec2 _9230 = _9228.xy * fa_mesh_fs_params[6].x;\n            vec3 _12595 = _9228;\n            _12595.x = _9230.x;\n            _12595.y = _9230.y;\n            m = _12595;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12595;\n            _12296 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9260 = fa_tex_fix(param_12, param_13);\n    vec4 _12598 = mrt;\n    _12598.x = _9260.x;\n    _12598.y = _9260.y;\n    _12598.z = _9260.z;\n    mrt = _12598;\n    vec4 _9290 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9290.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9301 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9333 = fa_tex_fix(param_20, param_21);\n    float _12301 = fa_mesh_fs_params[20].x;\n    float _12302 = fa_mesh_fs_params[20].y;\n    float _12305 = fa_mesh_fs_params[20].z;\n    float _12304 = fa_mesh_fs_params[21].w;\n    float _12307 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12301 *= _9301.y;\n            _12302 *= _9301.z;\n            _12304 *= _9290.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12305 *= mrt.x;\n            _12307 *= mrt.w;\n        }\n    }\n    return Surface(_9170.xyz, _9170.w, _12296, clamp(fa_mesh_fs_params[5].x * _9260.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9260.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9301.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9333), _12301, _12302, fa_mesh_fs_params[21].xyz, _12304, _12305, fa_mesh_fs_params[20].w, _12307, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12319);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1944 = rect.zw - rect.xy;\n    vec2 _1948 = _1944 * atlas;\n    vec2 _1952 = ddx * _1948;\n    vec2 _1956 = ddy * _1948;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1944), clamp(0.5 * log2(max(max(dot(_1952, _1952), dot(_1956, _1956)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1989 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1996;\n    if (!_1989)\n    {\n        _1996 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1996 = _1989;\n    }\n    if (_1996)\n    {\n        return;\n    }\n    vec3 _2002 = dFdx(world_pos);\n    vec3 _2005 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2009 = fa_cluster_texel(param);\n    int _2013 = int(_2009.w);\n    if (_2013 < 1)\n    {\n        return;\n    }\n    int _2023 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2023;\n    vec4 _2027 = fa_light_texel(param_1);\n    vec2 _2030 = _2027.yz;\n    int _2034 = int(_2027.w);\n    int param_2 = _2023 + 1;\n    vec4 _2039 = fa_light_texel(param_2);\n    float _2040 = _2039.x;\n    int _2046 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2050 = int(_2009.z);\n    vec3 _2315;\n    for (int k = 0; k < _2013; k++)\n    {\n        int _2063 = _2050 + k;\n        int param_3 = _2034 + (_2063 >> 2);\n        int _2080 = (_2023 + 2) + (int(fa_light_texel(param_3)[_2063 & 3]) * 7);\n        int param_4 = _2080 + 6;\n        vec4 _2085 = fa_light_texel(param_4);\n        if (((int(_2085.w + 0.5) >> _2046) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2080;\n        vec4 _2100 = fa_light_texel(param_5);\n        int param_6 = _2080 + 1;\n        vec4 _2105 = fa_light_texel(param_6);\n        int param_7 = _2080 + 2;\n        vec4 _2110 = fa_light_texel(param_7);\n        vec3 _2113 = _2100.xyz;\n        float _2118 = dot(_2113, world_pos) + _2100.w;\n        vec3 _2120 = _2105.xyz;\n        float _2125 = dot(_2120, world_pos) + _2105.w;\n        vec3 _2127 = _2110.xyz;\n        float _2132 = dot(_2127, world_pos) + _2110.w;\n        bool _2137 = abs(_2118) > 0.5;\n        bool _2145;\n        if (!_2137)\n        {\n            _2145 = abs(_2125) > 0.5;\n        }\n        else\n        {\n            _2145 = _2137;\n        }\n        bool _2153;\n        if (!_2145)\n        {\n            _2153 = abs(_2132) > 0.5;\n        }\n        else\n        {\n            _2153 = _2145;\n        }\n        if (_2153)\n        {\n            continue;\n        }\n        float _2168 = clamp(dot(geo_normal, normalize(_2127)) * _2085.z, 0.0, 1.0);\n        if (_2168 <= 0.0)\n        {\n            continue;\n        }\n        float _2188 = (clamp((0.5 - abs(_2132)) * 10.0, 0.0, 1.0) * _2168) * _2085.x;\n        vec2 _2196 = vec2(_2118 + 0.5, 0.5 - _2125);\n        vec2 _2206 = vec2(dot(_2113, _2002), dot(_2120, _2002));\n        vec2 _2216 = vec2(dot(_2113, _2005), dot(_2120, _2005));\n        int param_8 = _2080 + 5;\n        vec4 _2221 = fa_light_texel(param_8);\n        int param_9 = _2080 + 3;\n        vec4 _2226 = fa_light_texel(param_9);\n        int param_10 = _2080 + 4;\n        vec4 _2231 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2221.xyz;\n        bool _2241 = _2226.z > _2226.x;\n        if (_2241)\n        {\n            vec4 param_11 = _2226;\n            vec2 param_12 = _2196;\n            vec2 param_13 = _2030;\n            vec2 param_14 = _2206;\n            vec2 param_15 = _2216;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2040 > 0.5) && (_2040 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2267 = fa_dc_to_linear(param_16);\n                vec4 _12397 = tx;\n                _12397.x = _2267.x;\n                _12397.y = _2267.y;\n                _12397.z = _2267.z;\n                tx = _12397;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2188 * tex_a) * _2221.w, 0.0, 1.0)));\n        if (_2231.z > _2231.x)\n        {\n            vec4 param_17 = _2231;\n            vec2 param_18 = _2196;\n            vec2 param_19 = _2030;\n            vec2 param_20 = _2206;\n            vec2 param_21 = _2216;\n            vec4 _2311 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2040 > 1.5)\n            {\n                vec3 param_22 = _2311.xyz;\n                vec3 _2321 = fa_dc_to_srgb(param_22);\n                _2315 = _2321;\n            }\n            else\n            {\n                _2315 = _2311.xyz;\n            }\n            vec3 _2330 = (_2315 * 2.0) - vec3(1.0);\n            vec2 _2335 = _2330.xy * _2085.y;\n            vec3 _2357 = (normalize(_2113) * _2335.x) + (normalize(_2120) * _2335.y);\n            vec3 _2360 = normalize(normal);\n            normal = normalize(mix(_2360, normalize((_2360 * max(_2330.z, 0.0500000007450580596923828125)) + (_2357 - (_2360 * dot(_2360, _2357)))), vec3(clamp(_2188 * (_2241 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9662 = ix < org.x;\n    bool _9671;\n    if (!_9662)\n    {\n        _9671 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9671 = _9662;\n    }\n    bool _9679;\n    if (!_9671)\n    {\n        _9679 = iz < org.y;\n    }\n    else\n    {\n        _9679 = _9671;\n    }\n    bool _9688;\n    if (!_9679)\n    {\n        _9688 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9688 = _9679;\n    }\n    if (_9688)\n    {\n        return 0.0;\n    }\n    int _9698 = ((ix & 31) * 32) + (iz & 31);\n    int _9703 = base + (_9698 >> 2);\n    vec4 _9714 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9703 & 1023, _9703 >> 10), 0);\n    int _9717 = _9698 & 3;\n    float _9721;\n    if (_9717 == 0)\n    {\n        _9721 = _9714.x;\n    }\n    else\n    {\n        float _9729;\n        if (_9717 == 1)\n        {\n            _9729 = _9714.y;\n        }\n        else\n        {\n            float _9737;\n            if (_9717 == 2)\n            {\n                _9737 = _9714.z;\n            }\n            else\n            {\n                _9737 = _9714.w;\n            }\n            _9729 = _9737;\n        }\n        _9721 = _9729;\n    }\n    return float(y < (_9721 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9767 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9772 = _9767.xz - vec2(0.5);\n    vec2 _9775 = floor(_9772);\n    vec2 _9779 = _9772 - _9775;\n    int _9783 = int(_9775.x);\n    int _9787 = int(_9775.y);\n    int _9791 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9799 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9783;\n    int param_1 = _9787;\n    float _9807 = _9767.y;\n    float param_2 = _9807;\n    int param_3 = _9791;\n    ivec2 param_4 = _9799;\n    int _9815 = _9783 + 1;\n    int param_5 = _9815;\n    int param_6 = _9787;\n    float param_7 = _9807;\n    int param_8 = _9791;\n    ivec2 param_9 = _9799;\n    int _9829 = _9787 + 1;\n    int param_10 = _9783;\n    int param_11 = _9829;\n    float param_12 = _9807;\n    int param_13 = _9791;\n    ivec2 param_14 = _9799;\n    int param_15 = _9815;\n    int param_16 = _9829;\n    float param_17 = _9807;\n    int param_18 = _9791;\n    ivec2 param_19 = _9799;\n    float _9859 = _9779.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9859), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9859), _9779.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9449 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9459 = _9449 + vec3(dot(_9449, _9449.yzx + vec3(33.3300018310546875)));\n    return fract((_9459.x + _9459.y) * _9459.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9473 = floor(p);\n    vec2 _9476 = fract(p);\n    vec2 _9484 = (_9476 * _9476) * (vec2(3.0) - (_9476 * 2.0));\n    vec2 _9489 = mod(_9473, vec2(period));\n    vec2 _9496 = mod(_9473 + vec2(1.0), vec2(period));\n    vec2 param = _9489;\n    vec2 param_1 = vec2(_9496.x, _9489.y);\n    float _9508 = _9484.x;\n    vec2 param_2 = vec2(_9489.x, _9496.y);\n    vec2 param_3 = _9496;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9508), mix(fa_hash21(param_2), fa_hash21(param_3), _9508), _9484.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9551 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9551 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9559 = xz * 3.0;\n    vec2 _9565 = mod(floor(_9559), vec2(3840.0));\n    vec2 param = _9565 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9583 = fract(_9559) - vec2(0.5);\n    vec2 param_1 = _9565 + vec2(3.0);\n    vec2 param_2 = _9565 + vec2(29.0);\n    vec2 _9601 = _9583 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9565 + vec2(17.0);\n    float _9613 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9616 = length(_9601);\n    float _9621 = _9616 - (_9613 * 0.3499999940395355224609375);\n    return (_9601 / vec2(max(_9616, 9.9999997473787516355514526367188e-05))) * ((sin(_9621 * 70.0) * (((1.0 - _9613) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9621)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9583.x), abs(_9583.y))))) * _9551);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9875 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9875;\n    float _9879 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9879;\n    float _9883 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9883;\n    if (((_9875 <= 0.0) && (_9879 <= 0.0)) && (_9883 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9901 = 1.0 - fa_shelter(param);\n    float _9903 = wet;\n    float _9904 = _9903 * _9901;\n    wet = _9904;\n    float _9906 = snow;\n    float _9907 = _9906 * _9901;\n    snow = _9907;\n    float _9909 = pud;\n    float _9910 = _9909 * _9901;\n    pud = _9910;\n    if (((_9904 <= 0.0) && (_9907 <= 0.0)) && (_9910 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9925 = s.normal;\n    float _9929 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9925).y);\n    float _9932 = s.metallic;\n    float _9934 = 1.0 - clamp(_9932, 0.0, 1.0);\n    float _9938 = 1.0 - _9929;\n    float _9939 = wet * _9938;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9939) * _9934));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9939);\n    float _9962 = (0.300000011920928955078125 * _9939) * _9934;\n    if (_9962 > s.clearcoat)\n    {\n        s.clearcoat = _9962;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9975;\n    if (pud > 0.0)\n    {\n        _9975 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9975 = 0.0;\n    }\n    if (_9975 > 0.0)\n    {\n        vec2 _9993 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9993 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9993 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10026 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9975) * _9938;\n        if (_10026 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10026));\n            float _10041 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10041 > 0.0)\n            {\n                vec2 param_5 = _9993;\n                float param_6 = _10041;\n                float param_7 = fa_footprint;\n                vec2 _10053 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10053.x, 0.0, _10053.y) * _10026);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10026));\n            s.metallic *= (1.0 - _10026);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10026);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10026);\n            s.clearcoat = max(s.clearcoat, _10026);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9929 * 0.949999988079071044921875));\n    s.metallic *= _9938;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9929);\n    s.clearcoat *= _9938;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5739 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5747 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5750 = int(_5739);\n    int _5753 = int(_5747);\n    float _5763 = _5747 - float(_5753);\n    int _5818 = (_5750 * 9) + _5753;\n    int _5838 = ((_5750 + 1) * 9) + _5753;\n    return mix(mix(_5814[_5818], _5814[_5818 + 1], _5763), mix(_5814[_5838], _5814[_5838 + 1], _5763), _5739 - float(_5750));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12205 = false;\n    float _12206 = 1.0;\n    float _12207 = 1.0;\n    float _12208 = 1.0;\n    float _12209 = 0.0;\n    float _12210 = 0.0;\n    float _12211 = 0.0;\n    float _12212 = 0.0;\n    float _12214 = 1.0;\n    bool _12215 = false;\n    vec3 _12216 = vec3(0.0);\n    float _12217 = 1.0;\n    float _12218 = 1.0;\n    float _12219 = 1.0;\n    float _12220 = 0.0;\n    float _12221 = 0.0;\n    vec3 _12222 = vec3(1.0, 0.0, 0.0);\n    vec3 _12223 = vec3(0.0, 0.0, 1.0);\n    float _12224 = 1.0;\n    float _12225 = 1.0;\n    bool _12226 = false;\n    float _12227 = 0.0;\n    vec3 _12228 = vec3(1.0, 0.0, 0.0);\n    float _12229 = 0.0;\n    float _12230 = 0.0;\n    vec3 _12231 = vec3(1.0);\n    float _12232 = 0.0;\n    float _5897 = clamp(s.specular, 0.0, 1.0);\n    float _5901 = clamp(s.ior, 1.0, 3.0);\n    bool _5906 = (_5897 != 1.0) || (_5901 != 1.5);\n    bool _5914;\n    if (!_5906)\n    {\n        _5914 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5914 = _5906;\n    }\n    if (_5914)\n    {\n        float _5922 = (_5901 - 1.0) / (_5901 + 1.0);\n        f0 = mix(min(vec3(_5922 * _5922) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5897, s.albedo, vec3(metallic));\n        _12206 = mix(_5897, 1.0, metallic);\n        _12205 = true;\n    }\n    float _5949 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5949 > 0.0)\n    {\n        float _5957 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12209 = _5949;\n        _12210 = _5957;\n        float _5964 = _5957 * _5957;\n        _12211 = _5964;\n        _12212 = _5964 * _5964;\n        float _5976 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12214 = _5976;\n        _12207 = 1.0 - (_5949 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5976, 0.0, 1.0), 5.0))));\n        _12205 = true;\n    }\n    vec3 _5995 = max(s.sheen_color, vec3(0.0));\n    float _6004 = max(_5995.x, max(_5995.y, _5995.z));\n    if (_6004 > 0.0)\n    {\n        float _6012 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12215 = true;\n        _12216 = _5995;\n        _12217 = _6012;\n        _12218 = _6012 * _6012;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6012;\n        float _6029 = fa_sheen_albedo(param, param_1);\n        _12220 = _6029;\n        _12219 = 1.0 - min(_6004 * _6029, 1.0);\n        _12205 = true;\n    }\n    _12208 = _12207 * _12219;\n    float _6048 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6048 != 0.0)\n    {\n        vec3 _6063 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6063;\n        if (dot(_6063, _6063) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6075 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6075.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6075.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6075.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6079 = t;\n        vec3 _6080 = normalize(_6079);\n        t = _6080;\n        vec3 _6105 = normalize((_6080 * cos(s.anisotropy_rotation)) + ((cross(n, _6080) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12222 = _6105;\n        _12223 = cross(n, _6105);\n        float _6115 = roughness * roughness;\n        float _6121 = mix(_6115, 1.0, _6048 * _6048);\n        bool _6123 = _6048 > 0.0;\n        _12224 = _6123 ? _6121 : _6115;\n        _12225 = _6123 ? _6115 : _6121;\n        _12221 = _6048;\n        _12205 = true;\n    }\n    float _6140 = clamp(s.hair, 0.0, 1.0);\n    if (_6140 > 0.0)\n    {\n        vec3 _6155 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6155;\n        if (dot(_6155, _6155) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6166 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6166.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6166.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6166.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6170 = t_1;\n        vec3 _6171 = normalize(_6170);\n        t_1 = _6171;\n        vec3 _6180 = cross(n, _6171) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12228 = normalize((t_1 * s.hair_flow.x) + (_6180 * s.hair_flow.y));\n        }\n        else\n        {\n            _12228 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6180 * sin(s.anisotropy_rotation)));\n        }\n        _12226 = true;\n        _12227 = _6140;\n        _12229 = clamp(s.hair_shift, -1.0, 1.0);\n        _12230 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12231 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12232 = clamp(s.hair_wrap, 0.0, 1.0) * _6140;\n        _12205 = true;\n    }\n    return FaLayers(_12205, _12206, _12207, _12208, _12209, _12210, _12211, _12212, i.world_normal, _12214, _12215, _12216, _12217, _12218, _12219, _12220, _12221, _12222, _12223, _12224, _12225, _12226, _12227, _12228, _12229, _12230, _12231, _12232);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4899 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4899;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5551 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5556 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5551 > 0.0005000000237487256526947021484375)\n    {\n        if (_5556)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5551;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5551;\n        }\n    }\n    bool _5606 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5606)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5637 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5637)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5556 || _5606) || _5637)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4919 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4922 = _4919.x;\n    float _4924 = _4919.z;\n    vec2 e = vec2(_4922, _4924);\n    if (_4919.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4924)) * ((_4922 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4922)) * ((_4924 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10141 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10146 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10151 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10156 = fa_light_texel(param_3);\n    bool _10159 = _10156.z < 0.5;\n    bool _10167;\n    if (!_10159)\n    {\n        _10167 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10167 = _10159;\n    }\n    if (_10167)\n    {\n        return vec3(0.0);\n    }\n    float _10174 = max(_10141.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10177 = _10146.xyz;\n    vec3 _10181 = _10141.xyz;\n    vec3 _10185 = (fa_world_pos - _10181) / vec3(_10174);\n    vec3 _10194 = min(_10185 + vec3(0.5), (_10177 - vec3(0.5)) - _10185);\n    float _10203 = min(_10194.x, min(_10194.y, _10194.z));\n    if (!(_10203 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10218 = _10177 - vec3(1.0);\n    vec3 _10219 = clamp(_10185, vec3(0.0), _10218);\n    vec3 _10227 = min(floor(_10219), max(_10177 - vec3(2.0), vec3(0.0)));\n    vec3 _10231 = _10219 - _10227;\n    vec3 _10242 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10174));\n    int _10247 = int(_10151.y + 0.5);\n    float _10252 = 0.3257350027561187744140625 * n.y;\n    float _10256 = 0.3257350027561187744140625 * n.z;\n    float _10260 = 0.3257350027561187744140625 * n.x;\n    float _10267 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10274 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10283 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10290 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10303 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10310 = 8 + int(_10156.w);\n    float _10337;\n    float _10350;\n    float _10364;\n    for (int k = 0; k < _10310; k++)\n    {\n        float _10323 = float(k & 1);\n        float _10327 = float((k >> 1) & 1);\n        float _10331 = float((k >> 2) & 1);\n        if (_10323 > 0.5)\n        {\n            _10337 = _10231.x;\n        }\n        else\n        {\n            _10337 = 1.0 - _10231.x;\n        }\n        if (_10327 > 0.5)\n        {\n            _10350 = _10231.y;\n        }\n        else\n        {\n            _10350 = 1.0 - _10231.y;\n        }\n        if (_10331 > 0.5)\n        {\n            _10364 = _10231.z;\n        }\n        else\n        {\n            _10364 = 1.0 - _10231.z;\n        }\n        float _10374 = (_10337 * _10350) * _10364;\n        if (!(_10374 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10387 = min(_10227 + vec3(_10323, _10327, _10331), _10218);\n        int _10407 = int(((_10151.x + _10387.x) + (_10146.x * (_10387.y + (_10146.y * _10387.z)))) + 0.5);\n        vec2 _10421 = vec2(float(_10407 % _10247) * 10.0, 1024.0 + (float(_10407 / _10247) * 11.0));\n        vec2 param_4 = _10421 + vec2(9.5, 10.5);\n        vec4 _10429 = fa_gi_fetch(param_4);\n        bool _10432 = _10429.y < 0.5;\n        bool _10441;\n        if (!_10432)\n        {\n            _10441 = _10429.x > _10156.y;\n        }\n        else\n        {\n            _10441 = _10432;\n        }\n        if (_10441)\n        {\n            continue;\n        }\n        vec3 _10453 = _10242 - (_10181 + (_10387 * _10174));\n        float _10456 = length(_10453);\n        vec3 _10462 = _10453 / vec3(max(_10456, 9.9999997473787516355514526367188e-05));\n        float _10472 = max(9.9999997473787516355514526367188e-05, (dot(-_10462, n) + 1.0) * 0.5);\n        float w = _10374 * (_10472 * _10472);\n        vec3 param_5 = _10462;\n        vec2 param_6 = (_10421 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10491 = fa_gi_fetch(param_6);\n        float _10498 = _10456 / max(_10151.z, 9.9999997473787516355514526367188e-05);\n        float _10501 = _10491.x;\n        if (_10498 > _10501)\n        {\n            float _10514 = max(_10491.y - (_10501 * _10501), 0.0);\n            float _10519 = _10498 - _10501;\n            float _10528 = _10514 / max(_10514 + (_10519 * _10519), 9.9999999600419720025001879548654e-13);\n            w *= ((_10528 * _10528) * _10528);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10421 + vec2(0.5, 10.5);\n        vec2 param_8 = _10421 + vec2(1.5, 10.5);\n        vec2 param_9 = _10421 + vec2(2.5, 10.5);\n        vec2 param_10 = _10421 + vec2(3.5, 10.5);\n        vec2 param_11 = _10421 + vec2(4.5, 10.5);\n        vec2 param_12 = _10421 + vec2(5.5, 10.5);\n        vec2 param_13 = _10421 + vec2(6.5, 10.5);\n        vec2 param_14 = _10421 + vec2(7.5, 10.5);\n        vec2 param_15 = _10421 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10252)) + (fa_gi_fetch(param_9).xyz * _10256)) + (fa_gi_fetch(param_10).xyz * _10260)) + (fa_gi_fetch(param_11).xyz * _10267)) + (fa_gi_fetch(param_12).xyz * _10274)) + (fa_gi_fetch(param_13).xyz * _10283)) + (fa_gi_fetch(param_14).xyz * _10290)) + (fa_gi_fetch(param_15).xyz * _10303)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10203 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10652;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10652 = _10156.x;\n    }\n    else\n    {\n        _10652 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10151.w * _10652);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10673 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10681;\n    if (_10673)\n    {\n        _10681 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10681 = _10673;\n    }\n    vec4 _10682;\n    if (_10681)\n    {\n        _10682 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10682 = fa_mesh_fs_params[0];\n    }\n    vec3 _10694 = normalize(_10682.xyz - fa_world_pos);\n    int _10699 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10704 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10704) && (k < 8); k++)\n    {\n        int param = _10699 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10694;\n        vec3 _10729 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10734 = param_3 * left;\n        acc += (_10729 * _10734);\n        left -= _10734;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10763 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10763;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10805 = vec4(fa_world_pos, 1.0);\n        vec2 _10824 = vec2(dot(fa_mesh_fs_params[26], _10805), dot(fa_mesh_fs_params[27], _10805)) / vec2(max(dot(fa_mesh_fs_params[28], _10805), 9.9999997473787516355514526367188e-05));\n        float _10833;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10833 = (_10824.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10833 = 0.5 - (_10824.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10824.x * 0.5) + 0.5, _10833) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7727;\n    if (fa_lm.z > 0.5)\n    {\n        _7727 = 0.0;\n    }\n    else\n    {\n        _7727 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7738 = _7727 < 1.0;\n    bool _7744;\n    if (_7738)\n    {\n        int param = li;\n        _7744 = fa_light_baked(param);\n    }\n    else\n    {\n        _7744 = _7738;\n    }\n    return _7744 ? _7727 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7958 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7964;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7964 = normalize(_7958);\n    }\n    else\n    {\n        _7964 = normalize(_7958 - world_pos);\n    }\n    vec3 _7979;\n    if (dot(gn, _7964) < 0.0)\n    {\n        _7979 = -gn;\n    }\n    else\n    {\n        _7979 = gn;\n    }\n    return _7979;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _939 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _952 = (c - (ru * hx)) - p;\n        vec3 _958 = ru * (2.0 * hx);\n        float _964 = max(dot(_958, _958), 9.9999999392252902907785028219223e-09);\n        float _968 = dot(_952, _958);\n        float t = clamp((-_968) / _964, 0.0, 1.0);\n        if (_939)\n        {\n            float _983 = dot(r, _958);\n            float _989 = _964 - (_983 * _983);\n            if (abs(_989) > (9.9999997473787516355514526367188e-06 * _964))\n            {\n                t = clamp(((dot(r, _952) * _983) - _968) / _989, 0.0, 1.0);\n            }\n        }\n        return (p + _952) + (_958 * t);\n    }\n    vec3 q = p;\n    float _1021 = dot(r, axis);\n    bool _1029;\n    if (_939)\n    {\n        _1029 = abs(_1021) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1029 = _939;\n    }\n    if (_1029)\n    {\n        float _1039 = dot(c - p, axis) / _1021;\n        if (_1039 > 0.0)\n        {\n            q = p + (r * _1039);\n        }\n    }\n    vec3 _1052 = q - c;\n    vec2 xy = vec2(dot(_1052, ru), dot(_1052, uu));\n    if (shape > 0.5)\n    {\n        float _1067 = length(xy);\n        if (_1067 > hx)\n        {\n            xy *= (hx / _1067);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _701 = abs(d);\n    float _703 = _701.x;\n    float _705 = _701.y;\n    bool _706 = _703 >= _705;\n    bool _714;\n    if (_706)\n    {\n        _714 = _703 >= _701.z;\n    }\n    else\n    {\n        _714 = _706;\n    }\n    int _715;\n    if (_714)\n    {\n        _715 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _729;\n        if (_705 >= _701.z)\n        {\n            _729 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _729 = (d.z > 0.0) ? 4 : 5;\n        }\n        _715 = _729;\n    }\n    return _715;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _859 = dot(d, right);\n    float _863 = dot(d, up);\n    float _874;\n    if (((_859 * _859) + (_863 * _863)) > 1.0000000133514319600180897396058e-10)\n    {\n        _874 = atan(_863, _859) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _874 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_874 - floor(_874)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1105 = fa_light_base(param);\n    bool _1109 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1105;\n    vec4 _1113 = fa_light_texel(param_1);\n    int param_2 = _1105 + 1;\n    vec4 _1118 = fa_light_texel(param_2);\n    float _1121 = _1118.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1133 = _1109 && (_1121 > 2.5);\n    fa_light_is_area = _1133;\n    bool _1135 = _1121 < 0.5;\n    vec3 l;\n    if (_1135)\n    {\n        l = normalize(_1113.xyz);\n        if (_1109)\n        {\n            int param_3 = _1105 + 6;\n            vec4 _1149 = fa_light_texel(param_3);\n            if (_1149.z > 0.5)\n            {\n                int param_4 = _1105 + 4;\n                vec4 _1159 = fa_light_texel(param_4);\n                int param_5 = _1105 + 5;\n                vec4 _1164 = fa_light_texel(param_5);\n                vec2 param_6 = _1149.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1159.xyz) * _1159.w, (-dot(world_pos, _1164.xyz)) * _1164.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1194 = _1113.xyz;\n        vec3 _1196 = _1194 - world_pos;\n        vec3 to_light = _1196;\n        float _1199 = length(_1196);\n        float reach = _1199;\n        bool front = true;\n        if (_1133)\n        {\n            int param_8 = _1105 + 7;\n            reach = max(_1199 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1105 + 4;\n            vec4 _1223 = fa_light_texel(param_9);\n            int param_10 = _1105 + 5;\n            vec4 _1228 = fa_light_texel(param_10);\n            int param_11 = _1105 + 6;\n            vec4 _1233 = fa_light_texel(param_11);\n            float _1234 = _1233.w;\n            int param_12 = _1105 + 2;\n            vec3 _1241 = normalize(fa_light_texel(param_12).xyz);\n            bool _1243 = _1234 > 1.5;\n            bool _1251;\n            if (!_1243)\n            {\n                _1251 = dot(_1241, to_light) < 0.0;\n            }\n            else\n            {\n                _1251 = _1243;\n            }\n            front = _1251;\n            vec3 r = vec3(0.0);\n            bool _1258 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1269;\n            if (_1258)\n            {\n                _1269 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1269 = _1258;\n            }\n            vec4 _1270;\n            if (_1269)\n            {\n                _1270 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1270 = fa_mesh_fs_params[0];\n            }\n            vec3 _1283 = _1270.xyz - world_pos;\n            bool _1287 = dot(n, n) > 0.5;\n            bool _1295;\n            if (_1287)\n            {\n                _1295 = dot(_1283, _1283) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1295 = _1287;\n            }\n            if (_1295)\n            {\n                r = reflect(-normalize(_1283), normalize(n));\n            }\n            vec3 param_13 = _1194;\n            vec3 param_14 = _1241;\n            vec3 param_15 = _1223.xyz;\n            vec3 param_16 = _1228.xyz;\n            float param_17 = _1223.w;\n            float param_18 = _1228.w;\n            float param_19 = _1234;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1331 = length(to_light);\n        dist = _1331;\n        l = to_light / vec3(max(_1331, 9.9999997473787516355514526367188e-05));\n        float _1345 = reach / max(_1113.w, 0.001000000047497451305389404296875);\n        float _1351 = clamp(1.0 - (_1345 * _1345), 0.0, 1.0);\n        float _1353;\n        if (front)\n        {\n            _1353 = _1351 * _1351;\n        }\n        else\n        {\n            _1353 = 0.0;\n        }\n        atten = _1353;\n        bool _1364 = _1121 < 2.5;\n        if ((_1121 > 1.5) && _1364)\n        {\n            int param_22 = _1105 + 2;\n            vec4 _1372 = fa_light_texel(param_22);\n            float _1382 = _1372.w;\n            int param_23 = _1105 + 3;\n            vec4 _1387 = fa_light_texel(param_23);\n            float _1388 = _1387.x;\n            float cos_inner = _1388;\n            if (_1388 > 1.5)\n            {\n                cos_inner = mix(_1382, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1382, cos_inner, dot(-l, normalize(_1372.xyz)));\n        }\n        if (_1109 && (_1121 < 1.5))\n        {\n            int param_24 = _1105 + 6;\n            vec4 _1412 = fa_light_texel(param_24);\n            if (_1412.z > 0.5)\n            {\n                vec3 _1420 = -to_light;\n                int param_25 = _1105 + 4;\n                int param_26 = _1105 + 5;\n                vec3 _1434 = fa_light_texel(param_25).xyz;\n                vec3 _1438 = fa_light_texel(param_26).xyz;\n                vec3 _1447 = vec3(dot(_1420, _1434), dot(_1420, _1438), dot(_1420, cross(_1434, _1438)));\n                vec3 param_27 = _1447;\n                int _1451 = fa_cube_face(param_27);\n                int param_28 = _1451;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1478 = vec2(dot(_1447, cross(param_29, param_30)), dot(_1447, param_30)) / vec2(max(dot(_1447, param_29), 9.9999997473787516355514526367188e-05));\n                int _1482 = _1451 / 3;\n                vec2 param_31 = _1412.xy + (vec2(float(_1451 - (_1482 * 3)), float(_1482)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1478.x), 0.5 - (0.5 * _1478.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1105 + 7;\n            vec4 _1512 = fa_light_texel(param_33);\n            if (_1512.z > 0.5)\n            {\n                int param_34 = _1105 + 2;\n                int param_35 = _1105 + 4;\n                int param_36 = _1105 + 5;\n                vec2 param_37 = _1512.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1109 && _1364)\n            {\n                int param_42 = _1105 + 6;\n                vec4 _1559 = fa_light_texel(param_42);\n                int param_43 = _1105 + 7;\n                vec4 _1564 = fa_light_texel(param_43);\n                bool _1567 = _1559.z > 0.5;\n                bool _1574;\n                if (!_1567)\n                {\n                    _1574 = _1564.z > 0.5;\n                }\n                else\n                {\n                    _1574 = _1567;\n                }\n                if (_1574)\n                {\n                    int param_44 = _1105 + 2;\n                    vec4 _1581 = fa_light_texel(param_44);\n                    vec3 _1585 = normalize(_1581.xyz);\n                    int param_45 = _1105 + 4;\n                    vec4 _1590 = fa_light_texel(param_45);\n                    int param_46 = _1105 + 5;\n                    vec4 _1595 = fa_light_texel(param_46);\n                    if (_1567)\n                    {\n                        vec3 _1603 = -to_light;\n                        float _1610 = _1581.w;\n                        float _1626 = 0.5 / max(dot(_1603, _1585) * (sqrt(max(1.0 - (_1610 * _1610), 0.0)) / max(_1610, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1559.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1603, _1590.xyz) * _1626), 0.5 - (dot(_1603, _1595.xyz) * _1626));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1564.z > 0.5)\n                    {\n                        vec2 param_49 = _1564.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1585;\n                        vec3 param_52 = _1590.xyz;\n                        vec3 param_53 = _1595.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12193 = _1118.xyz * atten;\n    if (_1109)\n    {\n        _12193 *= fa_light_tint;\n    }\n    int _1695;\n    if (_1135)\n    {\n        _1695 = 0;\n    }\n    else\n    {\n        _1695 = ((_1121 > 1.5) && (_1121 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12193, atten, 1.0, dist, _1695);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2439;\n    if (i == 0)\n    {\n        _2439 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2457;\n        if (i == 1)\n        {\n            _2457 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2465;\n            if (i == 2)\n            {\n                _2465 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2465 = fa_shadows[24].w;\n            }\n            _2457 = _2465;\n        }\n        _2439 = _2457;\n    }\n    return _2439;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2902 = fa_vsm_texel(param);\n    int _2905 = entry & 3;\n    float _2908;\n    if (_2905 == 0)\n    {\n        _2908 = _2902.x;\n    }\n    else\n    {\n        float _2916;\n        if (_2905 == 1)\n        {\n            _2916 = _2902.y;\n        }\n        else\n        {\n            float _2924;\n            if (_2905 == 2)\n            {\n                _2924 = _2902.z;\n            }\n            else\n            {\n                _2924 = _2902.w;\n            }\n            _2916 = _2924;\n        }\n        _2908 = _2916;\n    }\n    return _2908;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2951 = 0.125 * exp2(float(level));\n    float _2957 = exp2(float(got - level));\n    float _2980 = _2951 * _2957;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2951)) + vec2(0.5))) / vec2(_2957)) * _2980), _2980, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2999 = 0.125 * exp2(float(level));\n    vec2 _3008 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2999));\n    float _3010 = _3008.x;\n    bool _3011 = _3010 < 0.0;\n    bool _3018;\n    if (!_3011)\n    {\n        _3018 = _3008.y < 0.0;\n    }\n    else\n    {\n        _3018 = _3011;\n    }\n    bool _3025;\n    if (!_3018)\n    {\n        _3025 = _3010 >= 64.0;\n    }\n    else\n    {\n        _3025 = _3018;\n    }\n    bool _3032;\n    if (!_3025)\n    {\n        _3032 = _3008.y >= 64.0;\n    }\n    else\n    {\n        _3032 = _3025;\n    }\n    if (_3032)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3048 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3008)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3048.y * 64) + _3048.x;\n    float _3060 = fa_vsm_entry(param, param_1);\n    if (_3060 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3072 = (int(_3060 + 0.5) >> 14) & 15;\n    if (_3072 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3072;\n        vec2 param_4 = _3008;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3060);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3008 * _2999), _2999, _3060);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3109 = int(found.w + 0.5);\n    int _3117 = (_3109 & 16383) - 1;\n    int _3123 = int(fa_shadows[44].w + 0.5);\n    float _3127 = found.z * 0.0078125;\n    float _3132;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3132 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3132 = found.z * 0.01171875;\n    }\n    float _3145 = _3132 * b.z;\n    int _3171 = _3117 / _3123;\n    vec2 _3187 = (vec2(float(_3117 - (_3171 * _3123)), float(_3171)) * 136.0) + vec2(4.0, 4.0 + fa_shadows[46].w);\n    uv = (_3187 + clamp((((a.xy + (a.zw * _3145)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3187 - vec2(3.5)) / fa_shadows[46].xy, (_3187 + vec2(131.5)) / fa_shadows[46].xy);\n    float _3219 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3224;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3224 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3224 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3145)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3224 * (1.0 + (0.5 * b.w))) / _3219), _3127, _3219, ((_3127 * min(b.w, 3.0)) * 0.5) / _3219);\n    fa_vsm_fresh = float(_3109 >> 18);\n    return (_3109 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2749 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2754 = clamp(dot(n, l), 0.0, 1.0);\n    float _2760 = sqrt(1.0 - (_2754 * _2754));\n    float _2768 = min(_2760 / max(_2754, 0.20000000298023223876953125), 4.0);\n    float _2773;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2773 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2773 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2798 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2773 * _2760)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2798.xy;\n    z = vec4(0.0);\n    float _2806 = _2798.x;\n    bool _2809 = _2806 < rect.x;\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2806 > rect.z;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2827;\n    if (!_2818)\n    {\n        _2827 = _2798.y < rect.y;\n    }\n    else\n    {\n        _2827 = _2818;\n    }\n    bool _2836;\n    if (!_2827)\n    {\n        _2836 = _2798.y > rect.w;\n    }\n    else\n    {\n        _2836 = _2827;\n    }\n    bool _2843;\n    if (!_2836)\n    {\n        _2843 = _2798.z > 1.0;\n    }\n    else\n    {\n        _2843 = _2836;\n    }\n    if (_2843)\n    {\n        return false;\n    }\n    float _2852;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2852 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2852 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2798.z - ((_2852 * (1.0 + (0.5 * _2768))) / _2749), fa_shadows[ci * 1 + 20].x, _2749, ((fa_shadows[ci * 1 + 20].x * min(_2768, 3.0)) * 0.5) / _2749);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2498 = fa_shadow_depth(param, param_1);\n    float _2502;\n    if (conv.x < 0.5)\n    {\n        _2502 = _2498;\n    }\n    else\n    {\n        _2502 = (conv.y * conv.z) / (conv.z - (_2498 * (conv.z - conv.y)));\n    }\n    return _2502;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2400;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2400 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2400 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2400, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2548 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2554 = vec2(cos(_2548), sin(_2548));\n    vec2 dir = _2554;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2563;\n        if (k < 0.0)\n        {\n            _2563 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2563 = k;\n        }\n        float _2586 = clamp((_2563 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2604 = sqrt((float(i) + 0.5) * 0.0625) * _2586;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2604));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2618 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2618 < (zr - (_2604 * plane)))\n            {\n                sum += _2618;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2646 = sum / cnt;\n        float _2656;\n        if (k < 0.0)\n        {\n            _2656 = (-k) / max(_2646, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2656 = k;\n        }\n        fa_shadow_want = ((max(zr - _2646, 0.0) * unit) * _2656) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2554;\n    }\n    float lit = 0.0;\n    int _2684 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2684; i_1++)\n    {\n        float _2703 = sqrt((float(i_1) + 0.5) / float(_2684)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2703));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2703 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2684);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3600 = int(fa_shadows[25].x + 0.5);\n    if (_3600 < 1)\n    {\n        return 1.0;\n    }\n    bool _3609 = fa_shadows[29].y > 0.5;\n    float _3619 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3622;\n    if (_3609)\n    {\n        _3622 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3600 - 1;\n        _3622 = fa_shadow_split_at(param);\n    }\n    if (_3619 > _3622)\n    {\n        return 1.0;\n    }\n    int _3644 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3609)\n    {\n        int _3662 = int(fa_shadows[45].w + 0.5);\n        float _3677 = log2(max(((fa_shadows[45].x * _3619) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3682 = clamp(int(floor(_3677)), 0, _3662);\n        own = _3682;\n        if (((fa_shadows[25].y > 0.0) && (_3677 > 0.0)) && (_3682 < _3662))\n        {\n            t = clamp((fract(_3677) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3707 = (_3644 == 2) && (own < _3662);\n        wide = _3707;\n        int _3709;\n        if (_3707)\n        {\n            _3709 = min((own + 2), _3662);\n        }\n        else\n        {\n            _3709 = own;\n        }\n        m = _3709;\n        end = _3662 + 1;\n        tries = _3662 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3725 = _3600 > 1;\n        bool _3732;\n        if (_3725)\n        {\n            _3732 = _3619 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3732 = _3725;\n        }\n        if (_3732)\n        {\n            m = 1;\n        }\n        bool _3736 = _3600 > 2;\n        bool _3743;\n        if (_3736)\n        {\n            _3743 = _3619 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3743 = _3736;\n        }\n        if (_3743)\n        {\n            m = 2;\n        }\n        bool _3747 = _3600 > 3;\n        bool _3754;\n        if (_3747)\n        {\n            _3754 = _3619 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3754 = _3747;\n        }\n        if (_3754)\n        {\n            m = 3;\n        }\n        int _3758 = min(_3600, 4);\n        end = _3758;\n        tries = _3758;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3609)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3794 = clamp(dot(n, l), 0.0, 1.0);\n        float _3800 = sqrt(1.0 - (_3794 * _3794));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3800, min(_3800 / max(_3794, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _3963;\n    float _3991;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3609)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3848 = fa_vsm_page_at(param_1, param_2);\n            float _3850 = _3848.w;\n            bool _3851 = _3850 >= 0.0;\n            has = _3851;\n            none = (_3850 > (-1.5)) && (!_3851);\n            if (_3851)\n            {\n                vec4 param_3 = _3848;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3871 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3871;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3887 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3887;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3644;\n            float param_25 = fa_shadows[25].w;\n            float _3921 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3921;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3930 = (v >= 0.0) && (v < 1.0);\n            bool _3941;\n            if (_3930)\n            {\n                _3941 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3941 = _3930;\n            }\n            if (!_3941)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3963 = end;\n            }\n            else\n            {\n                _3963 = m + 1;\n            }\n            m = _3963;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3609)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3991 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3991 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4010 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3991, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3619 - (fa_shadow_split_at(param_28) - _4010)) / _4010, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3609)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3609)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4059 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3619 - (fa_shadows[24].x - _4059)) / _4059, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4080;\n        if ((found + 1) < _3600)\n        {\n            _4080 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4080 = 1.0;\n        }\n        s = mix(s, _4080, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4249 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4255;\n    if (_4249)\n    {\n        _4255 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4255 = _4249;\n    }\n    if (_4255)\n    {\n        float _4269 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4277 = vec4(fa_world_pos, 1.0);\n        float _4283 = dot(fa_mesh_fs_params[28], _4277);\n        if (_4283 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4302 = vec2(dot(fa_mesh_fs_params[26], _4277), dot(fa_mesh_fs_params[27], _4277)) / vec2(_4283);\n            float _4307 = (_4302.x * 0.5) + 0.5;\n            float _4311;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4311 = (_4302.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4311 = 0.5 - (_4302.y * 0.5);\n            }\n            bool _4327 = _4307 >= 0.0;\n            bool _4333;\n            if (_4327)\n            {\n                _4333 = _4307 < 1.0;\n            }\n            else\n            {\n                _4333 = _4327;\n            }\n            bool _4339;\n            if (_4333)\n            {\n                _4339 = _4311 >= 0.0;\n            }\n            else\n            {\n                _4339 = _4333;\n            }\n            bool _4345;\n            if (_4339)\n            {\n                _4345 = _4311 < 1.0;\n            }\n            else\n            {\n                _4345 = _4339;\n            }\n            if (_4345)\n            {\n                vec4 _4370 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4307, _4311) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4373 = _4370.w > 0.5;\n                bool _4389;\n                if (_4373)\n                {\n                    _4389 = abs(_4269 - _4370.x) <= (((0.00200000009499490261077880859375 * _4269) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4389 = _4373;\n                }\n                if (_4389)\n                {\n                    rt_hit = true;\n                    rt_vis = _4370.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4396 = !rt_hit;\n    bool _4403;\n    if (!_4396)\n    {\n        _4403 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4403 = _4396;\n    }\n    if (_4403)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4412 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4412;\n    }\n    if (rt_hit)\n    {\n        float _4419;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4419 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4419 = rt_vis;\n        }\n        return _4419;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4442 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4445 = _4442.w > 0.5;\n    bool _4455;\n    if (_4445)\n    {\n        _4455 = abs(d - _4442.x) <= tol;\n    }\n    else\n    {\n        _4455 = _4445;\n    }\n    if (_4455)\n    {\n        best = min(best, mod(floor(_4442.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3280 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3287;\n    if (!_3280)\n    {\n        _3287 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3287 = _3280;\n    }\n    if (_3287)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3300 = fa_light_texel(param);\n    float _3301 = _3300.x;\n    if (_3301 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3310 = int(_3301 + 0.5);\n    int param_1 = _3310;\n    vec4 _3314 = fa_light_texel(param_1);\n    int param_2 = _3310 + 1;\n    vec4 _3319 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3322 = _3314.y;\n    if (_3322 > 0.0)\n    {\n        float _3339 = 1.0 - smoothstep(0.75 * _3322, _3322, length(world - fa_shadows[27].xyz));\n        fade = _3339;\n        if (_3339 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3314.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3363 = (_3310 + 2) + (face * 6);\n    int param_4 = _3363;\n    int param_5 = _3363 + 1;\n    int param_6 = _3363 + 3;\n    vec4 _3377 = fa_light_texel(param_6);\n    int param_7 = _3363 + 4;\n    vec4 _3382 = fa_light_texel(param_7);\n    int param_8 = _3363 + 5;\n    vec4 _3387 = fa_light_texel(param_8);\n    float _3399 = _3387.x * max(dot(_3377, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3404 = clamp(dot(n, l), 0.0, 1.0);\n    float _3427 = clamp(dot(n, _3377.xyz), -1.0, 1.0);\n    float _3446 = min(sqrt(1.0 - (_3427 * _3427)) / max(abs(dot(n, world - lpos)) / max(dot(_3377, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3449 = _3319.y;\n    float _3451;\n    if (_3449 > 0.0)\n    {\n        _3451 = _3449;\n    }\n    else\n    {\n        _3451 = 1.5 * _3399;\n    }\n    vec4 _3471 = vec4(world + (n * (_3451 * sqrt(1.0 - (_3404 * _3404)))), 1.0);\n    float _3475 = dot(_3377, _3471);\n    float _3478 = _3387.y;\n    if (_3475 < _3478)\n    {\n        return 1.0;\n    }\n    vec2 _3493 = vec2(dot(fa_light_texel(param_4), _3471), dot(fa_light_texel(param_5), _3471)) / vec2(_3475);\n    float _3495 = _3493.x;\n    bool _3498 = _3495 < _3382.x;\n    bool _3507;\n    if (!_3498)\n    {\n        _3507 = _3495 > _3382.z;\n    }\n    else\n    {\n        _3507 = _3498;\n    }\n    bool _3516;\n    if (!_3507)\n    {\n        _3516 = _3493.y < _3382.y;\n    }\n    else\n    {\n        _3516 = _3507;\n    }\n    bool _3525;\n    if (!_3516)\n    {\n        _3525 = _3493.y > _3382.w;\n    }\n    else\n    {\n        _3525 = _3516;\n    }\n    if (_3525)\n    {\n        return 1.0;\n    }\n    float _3531 = _3319.x;\n    float _3533;\n    if (_3531 > 0.0)\n    {\n        _3533 = _3531;\n    }\n    else\n    {\n        _3533 = 1.5 * _3399;\n    }\n    vec2 param_9 = _3493;\n    vec4 param_10 = _3382;\n    float param_11 = _3475 - (_3533 * (1.0 + (0.5 * _3446)));\n    float param_12 = _3399;\n    float param_13 = 1.0;\n    float param_14 = _3387.z * 0.25;\n    float param_15 = (_3399 * min(_3446, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3478, _3387.z);\n    int param_17 = int(_3314.z + 0.5);\n    float param_18 = _3314.w;\n    float _3584 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3584, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4475 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4481;\n    if (_4475)\n    {\n        _4481 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4481 = _4475;\n    }\n    bool _4487;\n    if (_4481)\n    {\n        _4487 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4487 = _4481;\n    }\n    if (_4487)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4499 = fa_light_texel(param);\n        float _4500 = _4499.z;\n        if (_4500 > 0.5)\n        {\n            traced = true;\n            float _4513 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4519 = ((0.00200000009499490261077880859375 * _4513) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4525 = vec4(world, 1.0);\n            float _4530 = dot(fa_mesh_fs_params[28], _4525);\n            if (_4530 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4547 = vec2(dot(fa_mesh_fs_params[26], _4525), dot(fa_mesh_fs_params[27], _4525)) / vec2(_4530);\n                float _4552 = (_4547.x * 0.5) + 0.5;\n                float _4556;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4556 = (_4547.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4556 = 0.5 - (_4547.y * 0.5);\n                }\n                bool _4572 = _4552 >= 0.0;\n                bool _4578;\n                if (_4572)\n                {\n                    _4578 = _4552 < 1.0;\n                }\n                else\n                {\n                    _4578 = _4572;\n                }\n                bool _4584;\n                if (_4578)\n                {\n                    _4584 = _4556 >= 0.0;\n                }\n                else\n                {\n                    _4584 = _4578;\n                }\n                bool _4590;\n                if (_4584)\n                {\n                    _4590 = _4556 < 1.0;\n                }\n                else\n                {\n                    _4590 = _4584;\n                }\n                if (_4590)\n                {\n                    ivec2 _4597 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4608 = clamp(ivec2(vec2(_4552, _4556) * fa_mesh_fs_params[24].zw), ivec2(0), _4597 - ivec2(1));\n                    float _4612;\n                    if (_4500 < 1.5)\n                    {\n                        _4612 = 1.0;\n                    }\n                    else\n                    {\n                        _4612 = (_4500 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4627 = texelFetch(fa_screen_tex_fa_shadow_smp, _4608, 0);\n                    bool _4630 = _4627.w > 0.5;\n                    bool _4640;\n                    if (_4630)\n                    {\n                        _4640 = abs(_4513 - _4627.x) <= _4519;\n                    }\n                    else\n                    {\n                        _4640 = _4630;\n                    }\n                    if (_4640)\n                    {\n                        best = mod(floor(_4627.z / _4612), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4608 + ivec2(-1);\n                        ivec2 param_2 = _4597;\n                        float param_3 = _4513;\n                        float param_4 = _4519;\n                        float param_5 = _4612;\n                        float param_6 = best;\n                        float _4665 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4665;\n                        ivec2 param_7 = _4608 + ivec2(0, -1);\n                        ivec2 param_8 = _4597;\n                        float param_9 = _4513;\n                        float param_10 = _4519;\n                        float param_11 = _4612;\n                        float param_12 = _4665;\n                        float _4680 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4680;\n                        ivec2 param_13 = _4608 + ivec2(1, -1);\n                        ivec2 param_14 = _4597;\n                        float param_15 = _4513;\n                        float param_16 = _4519;\n                        float param_17 = _4612;\n                        float param_18 = _4680;\n                        float _4695 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4695;\n                        ivec2 param_19 = _4608 + ivec2(-1, 0);\n                        ivec2 param_20 = _4597;\n                        float param_21 = _4513;\n                        float param_22 = _4519;\n                        float param_23 = _4612;\n                        float param_24 = _4695;\n                        float _4710 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4710;\n                        ivec2 param_25 = _4608 + ivec2(1, 0);\n                        ivec2 param_26 = _4597;\n                        float param_27 = _4513;\n                        float param_28 = _4519;\n                        float param_29 = _4612;\n                        float param_30 = _4710;\n                        float _4725 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4725;\n                        ivec2 param_31 = _4608 + ivec2(-1, 1);\n                        ivec2 param_32 = _4597;\n                        float param_33 = _4513;\n                        float param_34 = _4519;\n                        float param_35 = _4612;\n                        float param_36 = _4725;\n                        float _4740 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4740;\n                        ivec2 param_37 = _4608 + ivec2(0, 1);\n                        ivec2 param_38 = _4597;\n                        float param_39 = _4513;\n                        float param_40 = _4519;\n                        float param_41 = _4612;\n                        float param_42 = _4740;\n                        float _4755 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4755;\n                        ivec2 param_43 = _4608 + ivec2(1);\n                        ivec2 param_44 = _4597;\n                        float param_45 = _4513;\n                        float param_46 = _4519;\n                        float param_47 = _4612;\n                        float param_48 = _4755;\n                        float _4770 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4770;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4773 = !traced;\n    bool _4780;\n    if (!_4773)\n    {\n        _4780 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4780 = _4773;\n    }\n    if (_4780)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4793 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4793;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6925 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6932;\n    if (!_6925)\n    {\n        _6932 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6932 = _6925;\n    }\n    if (_6932)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6945 = fa_light_texel(param);\n    float _6946 = _6945.y;\n    float len = _6946;\n    if (_6946 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6956 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6964;\n    if (_6956)\n    {\n        _6964 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6964 = _6956;\n    }\n    vec4 _6965;\n    if (_6964)\n    {\n        _6965 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6965 = fa_mesh_fs_params[0];\n    }\n    float _6976 = length(world - _6965.xyz);\n    float _6985 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6976);\n    if (_6985 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6991 = len;\n    float _6994 = min(_6991, 0.89999997615814208984375 * dist);\n    len = _6994;\n    float _6999 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6976);\n    float _7004 = _6999 + (0.5 * _6994);\n    vec3 _7010 = world + (gn * _6999);\n    float _7012 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7073;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7027 = (float(k) + _7012) * 0.083333335816860198974609375;\n        vec3 _7035 = _7010 + (l * (_7027 * len));\n        vec4 _7041 = vec4(_7035, 1.0);\n        float _7046 = dot(fa_mesh_fs_params[28], _7041);\n        if (_7046 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7064 = vec2(dot(fa_mesh_fs_params[26], _7041), dot(fa_mesh_fs_params[27], _7041)) / vec2(_7046);\n        float _7068 = _7064.x * 0.5;\n        float _7069 = _7068 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7073 = (_7064.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7073 = 0.5 - (_7064.y * 0.5);\n        }\n        bool _7089 = _7069 < 0.0;\n        bool _7096;\n        if (!_7089)\n        {\n            _7096 = _7069 >= 1.0;\n        }\n        else\n        {\n            _7096 = _7089;\n        }\n        bool _7103;\n        if (!_7096)\n        {\n            _7103 = _7073 < 0.0;\n        }\n        else\n        {\n            _7103 = _7096;\n        }\n        bool _7110;\n        if (!_7103)\n        {\n            _7110 = _7073 >= 1.0;\n        }\n        else\n        {\n            _7110 = _7103;\n        }\n        if (_7110)\n        {\n            break;\n        }\n        vec4 _7134 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7069, _7073) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7134.w < 0.5)\n        {\n            continue;\n        }\n        float _7152 = (dot(fa_mesh_fs_params[29].xyz, _7035) + fa_mesh_fs_params[29].w) - _7134.x;\n        if ((_7152 > _6999) && (_7152 < _7004))\n        {\n            occ = max(occ, (1.0 - (_7027 * _7027)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7069, 0.5 - _7068), min(_7073, 1.0 - _7073))));\n        }\n    }\n    return 1.0 - (occ * _6985);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7811 = fa_baked_keep(param);\n    if (_7811 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7837 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12276 = _7837.color;\n    float _12277 = _7837.attenuation;\n    float _12278 = _7837.shadow;\n    bool _7840 = _7837.type == 0;\n    if (_7840 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7837.direction;\n        float _7851 = fa_shadow_factor(param_5, param_6);\n        _12278 = _7851;\n        _12276 *= _7851;\n    }\n    else\n    {\n        bool _7862 = _7837.type != 0;\n        bool _7868;\n        if (_7862)\n        {\n            _7868 = _12277 > 0.0;\n        }\n        else\n        {\n            _7868 = _7862;\n        }\n        if (_7868)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7837.direction;\n            float _7887 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12278 = _7887;\n            _12276 *= _7887;\n        }\n    }\n    bool _7897 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7903;\n    if (_7897)\n    {\n        _7903 = _12277 > 0.0;\n    }\n    else\n    {\n        _7903 = _7897;\n    }\n    if (_7903)\n    {\n        float _7910;\n        if (_7840)\n        {\n            _7910 = 1000000000.0;\n        }\n        else\n        {\n            _7910 = _7837._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7837.direction;\n        float param_18 = _7910;\n        float _7928 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12278 *= _7928;\n        _12276 *= _7928;\n    }\n    float _7941 = _12277;\n    float _7942 = _7941 * _7811;\n    _12277 = _7942;\n    vec3 _7946 = _12276;\n    vec3 _7947 = _7946 * _7811;\n    _12276 = _7947;\n    return LightSample(_7837.direction, _7947, _7942, _12278, _7837._distance, _7837.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8018 = v - (n * dot(v, n));\n    vec3 t = _8018;\n    float _8022 = dot(_8018, _8018);\n    float l2 = _8022;\n    if (_8022 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8032;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8032 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8032 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8032;\n        l2 = dot(_8032, _8032);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8419;\n    if ((j == 0) || (j == 7))\n    {\n        _8419 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8429;\n        if ((j == 3) || (j == 4))\n        {\n            _8429 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8429 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8419 = _8429;\n    }\n    float _8450;\n    if ((j == 1) || (j == 2))\n    {\n        _8450 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8459;\n        if ((j == 5) || (j == 6))\n        {\n            _8459 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8459 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8450 = _8459;\n    }\n    return (pc + (ex * _8419)) + (ey * _8450);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8067 = dot(a, a);\n    float _8071 = dot(b, b);\n    if ((_8067 < 1.0000000195414813782625560981111e-24) || (_8071 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8085 = a * inversesqrt(_8067);\n    vec3 _8090 = b * inversesqrt(_8071);\n    float _8094 = dot(_8085, _8090);\n    float _8097 = abs(_8094);\n    float g = (((((((((((0.0416471660137176513671875 * _8097) - 0.1924748718738555908203125) * _8097) + 0.4179156124591827392578125) * _8097) - 0.616057217121124267578125) * _8097) + 0.777722418308258056640625) * _8097) - 0.999542415142059326171875) * _8097) + 1.570791721343994140625;\n    if (_8094 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8094 * _8094), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8085, _8090) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8154 = a.z > 0.0;\n    bool _8158 = b.z > 0.0;\n    if (_8154 && _8158)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8154 != _8158)\n        {\n            vec3 _8193 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8193.z = 0.0;\n            if (_8154)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8193;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8193;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8193;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8193;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8242 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8268 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8294 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8320 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8242;\n    vec3 param_1 = _8268;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8268;\n    vec3 param_7 = _8294;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8294;\n    vec3 param_13 = _8320;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8320;\n    vec3 param_19 = _8242;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8488 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8506;\n    for (int k = 0; k < (2 * _8488); k++)\n    {\n        bool _8503 = k >= _8488;\n        if (_8503)\n        {\n            _8506 = k - _8488;\n        }\n        else\n        {\n            _8506 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8488 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8552 = 2 * _8506;\n            int param_4 = _8552 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8552 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8552 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8589 = bvec4(_8503);\n        vec4 param_16 = vec4(_8589.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8589.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8589.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8589.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8600 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8503)\n        {\n            vec2 _12564 = sum;\n            _12564.y = _12564.y + _8600;\n            sum = _12564;\n        }\n        else\n        {\n            vec2 _12567 = sum;\n            _12567.x = _12567.x + _8600;\n            sum = _12567;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8624 = fa_light_base(param);\n    int param_1 = _8624;\n    int param_2 = _8624 + 1;\n    int param_3 = _8624 + 2;\n    int param_4 = _8624 + 4;\n    vec4 _8646 = fa_light_texel(param_4);\n    int param_5 = _8624 + 5;\n    vec4 _8651 = fa_light_texel(param_5);\n    int param_6 = _8624 + 6;\n    vec4 _8656 = fa_light_texel(param_6);\n    float _8657 = _8656.w;\n    vec3 _8662 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8664 = _8657 < 1.5;\n    bool _8671;\n    if (_8664)\n    {\n        _8671 = dot(normalize(fa_light_texel(param_3).xyz), _8662) >= 0.0;\n    }\n    else\n    {\n        _8671 = _8664;\n    }\n    if (_8671)\n    {\n        return vec3(0.0);\n    }\n    bool _8680 = (_8657 > 0.5) && _8664;\n    float _8684 = _8680 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8687 = _8646.xyz;\n    float _8689 = _8646.w;\n    vec3 _8695 = _8651.xyz;\n    float _8697 = _8651.w;\n    vec3 up = _8695 * (_8697 * _8684);\n    float _8703;\n    if (_8680)\n    {\n        _8703 = (3.1415927410125732421875 * _8689) * _8689;\n    }\n    else\n    {\n        _8703 = (4.0 * _8689) * _8697;\n    }\n    if (_8657 > 1.5)\n    {\n        vec3 _8729 = cross(_8687, -_8662);\n        vec3 perp = _8729;\n        float _8733 = dot(_8729, _8729);\n        vec3 _8736;\n        if (_8733 > 1.0000000133514319600180897396058e-10)\n        {\n            _8736 = perp * inversesqrt(_8733);\n        }\n        else\n        {\n            _8736 = _8695;\n        }\n        perp = _8736;\n        up = _8736 * _8697;\n    }\n    float _8757 = max(_8703, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8767 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8767;\n    vec3 param_10 = n;\n    vec3 param_11 = _8662;\n    vec3 param_12 = _8767;\n    vec3 param_13 = n;\n    vec3 param_14 = _8687 * (_8689 * _8684);\n    vec3 param_15 = _8767;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8798 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8798;\n    vec2 param_21 = _8798 + vec2(64.0, 0.0);\n    vec4 _8808 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8657;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8820 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8820.x) + (((f0 * _8808.x) + ((vec3(f90) - f0) * _8808.y)) * _8820.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8662, _8662)) + _8757) / _8757) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6536 = 1.0 / alpha;\n    return ((2.0 + _6536) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6536)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6571 = max(dot(L.nc, l), 0.0);\n    float _6577 = max(dot(L.nc, h), 0.0);\n    float _6586 = ((_6577 * _6577) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6586) * _6586)) * (0.5 / max(mix((2.0 * _6571) * L.coat_ndv, _6571 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6571)) * _6571;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8857;\n    if (L.sheen_on)\n    {\n        _8857 = L.sheen_scale;\n    }\n    else\n    {\n        _8857 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8857);\n    vec3 _8870 = normalize(l + v);\n    int param = li;\n    vec3 _8881 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8890 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8870), 0.0);\n        float param_3 = _8890;\n        float param_4 = ndv;\n        result += ((L.sheen * _8881) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8890)) * _8890) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8870;\n        float param_8 = max(dot(v, _8870), 0.0);\n        result += (_8881 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6439 = tdh / at;\n    float _6443 = bdh / ab;\n    float _6455 = ((_6439 * _6439) + (_6443 * _6443)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6455) * _6455);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6639 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6643 = max(_6639 * 0.25, 1.0);\n    float _6665 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6669 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6665) * pow(sqrt(max(1.0 - (_6665 * _6665), 0.0)), _6639)) * (_6639 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6669) * pow(sqrt(max(1.0 - (_6669 * _6669), 0.0)), _6643)) * (_6643 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6716 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6729 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6795 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6795) * _6795);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6729 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6716);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6729;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6729 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6716, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6716));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5703 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5706 = _5703.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5706 * _5706, exp2((-9.27999973297119140625) * ndv)) * _5706) + _5703.y)) + _5703.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5138 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5145 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5152 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5158 = dot(bx.xyz, d);\n    float _5162 = dot(by.xyz, d);\n    float _5166 = dot(bz.xyz, d);\n    float _5172;\n    if (_5158 > 9.9999999747524270787835121154785e-07)\n    {\n        _5172 = (1.0 - _5138) / _5158;\n    }\n    else\n    {\n        float _5186;\n        if (_5158 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5186 = ((-1.0) - _5138) / _5158;\n        }\n        else\n        {\n            _5186 = 1000000015047466219876688855040.0;\n        }\n        _5172 = _5186;\n    }\n    float tx = _5172;\n    float _5203;\n    if (_5162 > 9.9999999747524270787835121154785e-07)\n    {\n        _5203 = (1.0 - _5145) / _5162;\n    }\n    else\n    {\n        float _5216;\n        if (_5162 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5216 = ((-1.0) - _5145) / _5162;\n        }\n        else\n        {\n            _5216 = 1000000015047466219876688855040.0;\n        }\n        _5203 = _5216;\n    }\n    float ty = _5203;\n    float _5232;\n    if (_5166 > 9.9999999747524270787835121154785e-07)\n    {\n        _5232 = (1.0 - _5152) / _5166;\n    }\n    else\n    {\n        float _5245;\n        if (_5166 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5245 = ((-1.0) - _5152) / _5166;\n        }\n        else\n        {\n            _5245 = 1000000015047466219876688855040.0;\n        }\n        _5232 = _5245;\n    }\n    float _5257 = tx;\n    float _5260 = (_5257 > 0.0) ? _5257 : 1000000015047466219876688855040.0;\n    tx = _5260;\n    float _5261 = ty;\n    float _5264 = (_5261 > 0.0) ? _5261 : 1000000015047466219876688855040.0;\n    ty = _5264;\n    float _5274 = min(_5260, min(_5264, (_5232 > 0.0) ? _5232 : 1000000015047466219876688855040.0));\n    if (_5274 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5290 = (fa_world_pos + (d * _5274)) - posw.xyz;\n    vec3 _5295;\n    if (dot(_5290, _5290) > 1.0000000133514319600180897396058e-10)\n    {\n        _5295 = normalize(_5290);\n    }\n    else\n    {\n        _5295 = d;\n    }\n    return _5295;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4971;\n    if (lv == 0)\n    {\n        _4971 = 0.0;\n    }\n    else\n    {\n        _4971 = res + 2.0;\n    }\n    float _4981;\n    if (lv == 0)\n    {\n        _4981 = 0.0;\n    }\n    else\n    {\n        _4981 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4971, _4981)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5027;\n    if (res > 64.5)\n    {\n        _5027 = 5.0;\n    }\n    else\n    {\n        _5027 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5042 = clamp(rough, 0.0, 1.0) * (_5027 - 1.0);\n    int _5049 = int(min(floor(_5042), _5027 - 2.0));\n    float _5054 = _5042 - float(_5049);\n    vec3 param = d;\n    vec2 _5058 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5049;\n    vec2 param_4 = _5058;\n    vec3 _5068 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5054 < 0.00200000009499490261077880859375)\n    {\n        return _5068;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5049 + 1;\n    vec2 param_8 = _5058;\n    return mix(_5068, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5054));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5321 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5325 = _5321 > 0.0005000000237487256526947021484375;\n    bool _5331;\n    if (_5325)\n    {\n        _5331 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5331 = _5325;\n    }\n    if (_5331)\n    {\n        float _5337 = rough * rough;\n        float _5366 = 0.60000002384185791015625 * _5337;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5337)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5366, 0.0500000007450580596923828125 + _5366, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5337 * 0.60000002384185791015625)) * _5321;\n    }\n    vec4 _5430;\n    vec4 _5451;\n    vec4 _5465;\n    vec4 _5479;\n    vec4 _5493;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5321;\n        bool _5420;\n        if (_5325)\n        {\n            _5420 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5420 = _5325;\n        }\n        bool run = _5420;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5430 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5430 = fa_mesh_fs_params[47];\n            }\n            origin = _5430.xy;\n            res = _5430.z;\n            wgt = _5430.w;\n            run = _5430.w > 0.0;\n            if (t == 1)\n            {\n                _5451 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5451 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5465 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5465 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5479 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5479 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5493 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5493 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5451;\n                vec4 param_2 = _5465;\n                vec4 param_3 = _5479;\n                vec4 param_4 = _5493;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6259 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6259, _6259) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6259), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6287;\n            if (L.aniso >= 0.0)\n            {\n                _6287 = L.b;\n            }\n            else\n            {\n                _6287 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6287, v), _6287), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6318 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6318.x) + (vec3(L.f90) * _6318.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6388 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6388.x) + _6388.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7255 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7259 = fa_xm_origin(param_1);\n    vec2 _7265 = (uv * _7255) - vec2(0.5);\n    vec2 _7268 = fract(_7265);\n    vec2 _7271 = floor(_7265);\n    vec2 param_2 = _7255;\n    vec2 param_3 = _7259;\n    vec2 param_4 = _7271;\n    vec2 param_5 = _7255;\n    vec2 param_6 = _7259;\n    vec2 param_7 = _7271 + vec2(1.0, 0.0);\n    vec2 param_8 = _7255;\n    vec2 param_9 = _7259;\n    vec2 param_10 = _7271 + vec2(0.0, 1.0);\n    vec2 param_11 = _7255;\n    vec2 param_12 = _7259;\n    vec2 param_13 = _7271 + vec2(1.0);\n    vec3 _7313 = vec3(_7268.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7313), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7313), vec3(_7268.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7332 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7336 = clamp(lod, 0.0, _7332);\n    int _7340 = int(floor(_7336));\n    int param = _7340;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7350 = float(_7340);\n    float _7351 = _7336 - _7350;\n    bool _7353 = _7351 > 0.001000000047497451305389404296875;\n    bool _7360;\n    if (_7353)\n    {\n        _7360 = _7350 < _7332;\n    }\n    else\n    {\n        _7360 = _7353;\n    }\n    if (_7360)\n    {\n        int param_2 = _7340 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7351));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7386 = fa_env_brdf(param, param_1);\n    vec3 _7410 = ((vec3(1.0) - clamp((f0 * _7386.x) + (vec3(f90) * _7386.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7410;\n    float _7416 = max(s.thickness, 0.0);\n    bool _7421 = _7416 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7421)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7416);\n    }\n    bool _7446 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7452;\n    if (_7446)\n    {\n        _7452 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7452 = _7446;\n    }\n    bool _7459;\n    if (!_7452)\n    {\n        _7459 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7459 = _7452;\n    }\n    if (_7459)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7474 = vec4(fa_world_pos, 1.0);\n    float _7479 = dot(fa_mesh_fs_params[28], _7474);\n    vec2 uv0 = vec2(0.5);\n    if (_7479 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7497 = vec2(dot(fa_mesh_fs_params[26], _7474), dot(fa_mesh_fs_params[27], _7474)) / vec2(_7479);\n        float _7505;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7505 = (_7497.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7505 = 0.5 - (_7497.y * 0.5);\n        }\n        uv0 = vec2((_7497.x * 0.5) + 0.5, _7505);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7526 = fa_xm_size(param_2);\n        vec2 _7534 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7526);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7534), 0).w > 0.5)\n        {\n            int _7554 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7577 = abs(dx) > _7554;\n                    bool _7585;\n                    if (!_7577)\n                    {\n                        _7585 = abs(dy) > _7554;\n                    }\n                    else\n                    {\n                        _7585 = _7577;\n                    }\n                    if (_7585)\n                    {\n                        continue;\n                    }\n                    vec4 _7606 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7534 + vec2(float(dx), float(dy)), vec2(0.0), _7526 - vec2(1.0))), 0);\n                    if (_7606.w > 0.5)\n                    {\n                        acc += _7606.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7410 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7421)\n    {\n        vec4 _7654 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7416), 1.0);\n        float _7659 = dot(fa_mesh_fs_params[28], _7654);\n        uv = vec2(0.5);\n        if (_7659 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7676 = vec2(dot(fa_mesh_fs_params[26], _7654), dot(fa_mesh_fs_params[27], _7654)) / vec2(_7659);\n            float _7684;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7684 = (_7676.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7684 = 0.5 - (_7676.y * 0.5);\n            }\n            uv = vec2((_7676.x * 0.5) + 0.5, _7684);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4121 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4124;\n            if (_4121 == 0)\n            {\n                _4124 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4132;\n                if (_4121 == 1)\n                {\n                    _4132 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4140;\n                    if (_4121 == 2)\n                    {\n                        _4140 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4148;\n                        if (_4121 == 3)\n                        {\n                            _4148 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4158 = bvec3(_4121 == 4);\n                            _4148 = vec3(_4158.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4158.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4158.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4140 = _4148;\n                    }\n                    _4132 = _4140;\n                }\n                _4124 = _4132;\n            }\n            paint = mix(_4124, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4180 = int(fa_shadows[25].x + 0.5);\n    float _4190 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4193 = _4180 > 0;\n    bool _4202;\n    if (_4193)\n    {\n        int param = _4180 - 1;\n        _4202 = _4190 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4202 = _4193;\n    }\n    if (_4202)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4206 = _4180 > 1;\n        bool _4213;\n        if (_4206)\n        {\n            _4213 = _4190 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4213 = _4206;\n        }\n        if (_4213)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4217 = _4180 > 2;\n        bool _4224;\n        if (_4217)\n        {\n            _4224 = _4190 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4224 = _4217;\n        }\n        if (_4224)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4228 = _4180 > 3;\n        bool _4235;\n        if (_4228)\n        {\n            _4235 = _4190 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4235 = _4228;\n        }\n        if (_4235)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9026 = ivec2(frag) & ivec2(3);\n    int _9029 = _9026.x;\n    int _9032 = _9026.y;\n    int _9033 = _9032 & 1;\n    int _9046 = _9032 >> 1;\n    return (float((4 * ((2 * ((_9029 & 1) ^ _9033)) + _9033)) + ((2 * ((_9029 >> 1) ^ _9046)) + _9046)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9069 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9069)\n    {\n        vec3 param = c;\n        vec3 _9074 = fa_linear_to_srgb(param);\n        c = _9074;\n    }\n    float _9079 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9084;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9094;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9094 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9094 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9094, 0.0);\n        _9084 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9084 = 0.5;\n    }\n    c = floor((c * _9079) + vec3(_9084)) / vec3(_9079);\n    if (_9069)\n    {\n        vec3 param_2 = c;\n        vec3 _9124 = fa_srgb_to_linear(param_2);\n        c = _9124;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11797 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11797 = -_11797;\n    }\n    vec2 param = fa_uv;\n    vec2 _10939 = fa_retro_uv(param);\n    bool _10946 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10954;\n    if (_10946)\n    {\n        _10954 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10954 = _10946;\n    }\n    vec4 _10955;\n    if (_10954)\n    {\n        _10955 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10955 = fa_mesh_fs_params[0];\n    }\n    vec3 _10967 = normalize(_10955.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11797, fa_world_tangent, _10939, fa_vertex_color, _10967, gl_FrontFacing);\n    Surface _10975 = fa_standard_surface(param_2);\n    vec3 _11828 = _10975.albedo;\n    float _11829 = _10975.alpha;\n    vec3 _11830 = _10975.normal;\n    float _11831 = _10975.metallic;\n    float _11832 = _10975.roughness;\n    float _11833 = _10975.occlusion;\n    vec3 _11834 = _10975.emission;\n    float _11835 = _10975.clearcoat;\n    float _11836 = _10975.clearcoat_roughness;\n    vec3 _11837 = _10975.sheen_color;\n    float _11838 = _10975.sheen_roughness;\n    float _11839 = _10975.anisotropy;\n    float _11840 = _10975.anisotropy_rotation;\n    float _11841 = _10975.specular;\n    float _11842 = _10975.ior;\n    vec3 _11843 = _10975.specular_color;\n    float _11844 = _10975.transmission;\n    float _11845 = _10975.thickness;\n    vec3 _11846 = _10975.attenuation_color;\n    float _11847 = _10975.attenuation_distance;\n    float _11848 = _10975.hair;\n    float _11849 = _10975.hair_shift;\n    float _11850 = _10975.hair_secondary_shift;\n    vec3 _11851 = _10975.hair_secondary_color;\n    float _11852 = _10975.hair_wrap;\n    vec2 _11853 = _10975.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11797, fa_world_tangent, _10939, fa_vertex_color, _10967, gl_FrontFacing);\n    Surface param_4 = _10975;\n    surface(param_3, param_4);\n    _11828 = param_4.albedo;\n    _11829 = param_4.alpha;\n    _11830 = param_4.normal;\n    _11831 = param_4.metallic;\n    _11832 = param_4.roughness;\n    _11833 = param_4.occlusion;\n    _11834 = param_4.emission;\n    _11835 = param_4.clearcoat;\n    _11836 = param_4.clearcoat_roughness;\n    _11837 = param_4.sheen_color;\n    _11838 = param_4.sheen_roughness;\n    _11839 = param_4.anisotropy;\n    _11840 = param_4.anisotropy_rotation;\n    _11841 = param_4.specular;\n    _11842 = param_4.ior;\n    _11843 = param_4.specular_color;\n    _11844 = param_4.transmission;\n    _11845 = param_4.thickness;\n    _11846 = param_4.attenuation_color;\n    _11847 = param_4.attenuation_distance;\n    _11848 = param_4.hair;\n    _11849 = param_4.hair_shift;\n    _11850 = param_4.hair_secondary_shift;\n    _11851 = param_4.hair_secondary_color;\n    _11852 = param_4.hair_wrap;\n    _11853 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11797;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11828 = param_7;\n    _11830 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853);\n        vec3 param_10 = _11797;\n        fa_apply_weather(param_9, param_10);\n        _11828 = param_9.albedo;\n        _11829 = param_9.alpha;\n        _11830 = param_9.normal;\n        _11831 = param_9.metallic;\n        _11832 = param_9.roughness;\n        _11833 = param_9.occlusion;\n        _11834 = param_9.emission;\n        _11835 = param_9.clearcoat;\n        _11836 = param_9.clearcoat_roughness;\n        _11837 = param_9.sheen_color;\n        _11838 = param_9.sheen_roughness;\n        _11839 = param_9.anisotropy;\n        _11840 = param_9.anisotropy_rotation;\n        _11841 = param_9.specular;\n        _11842 = param_9.ior;\n        _11843 = param_9.specular_color;\n        _11844 = param_9.transmission;\n        _11845 = param_9.thickness;\n        _11846 = param_9.attenuation_color;\n        _11847 = param_9.attenuation_distance;\n        _11848 = param_9.hair;\n        _11849 = param_9.hair_shift;\n        _11850 = param_9.hair_secondary_shift;\n        _11851 = param_9.hair_secondary_color;\n        _11852 = param_9.hair_wrap;\n        _11853 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11828;\n    }\n    else\n    {\n        vec3 _11027 = normalize(_11830);\n        float _11034 = clamp(_11831, 0.0, 1.0);\n        float _11038 = clamp(_11832, 0.0500000007450580596923828125, 1.0);\n        float _11042 = _11038 * _11038;\n        float _11046 = _11042 * _11042;\n        float _11051 = max(dot(_11027, _10967), 9.9999997473787516355514526367188e-05);\n        float _11057 = 1.0 - _11034;\n        float _11058 = clamp(_11844, 0.0, 1.0) * _11057;\n        vec3 _11067 = (_11828 * _11057) * (1.0 - _11058);\n        vec3 _11074 = mix(vec3(0.039999999105930328369140625), _11828, vec3(_11034));\n        vec3 f0 = _11074;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11797, fa_world_tangent, _10939, fa_vertex_color, _10967, gl_FrontFacing);\n        Surface param_12 = Surface(_11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853);\n        vec3 param_13 = _11027;\n        vec3 param_14 = _10967;\n        float param_15 = _11034;\n        float param_16 = _11038;\n        vec3 param_17 = _11074;\n        FaLayers _11090 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11027;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11067) * _11833;\n        if (_11090.on)\n        {\n            lit *= _11090.base_scale;\n        }\n        int _11112 = fa_cl_ndir + fa_cl_local;\n        float _11200;\n        for (int ln = 0; ln < _11112; ln++)\n        {\n            int param_19 = ln;\n            int _11125 = fa_cl_light(param_19);\n            int param_20 = _11125;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11797;\n            bool _11138 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11145;\n            if (_11138)\n            {\n                int param_21 = _11125;\n                _11145 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11145 = _11138;\n            }\n            if (_11145)\n            {\n                int param_22 = _11125;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11797;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11125;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11164 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11171 = dot(_11027, _11164.direction);\n            float _11172 = max(_11171, 0.0);\n            float _11178 = _11164.attenuation * _11164.shadow;\n            vec3 _11183 = normalize(_11164.direction + _10967);\n            float _11188 = max(dot(_11027, _11183), 0.0);\n            float _11193 = max(dot(_10967, _11183), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11090.on)\n                {\n                    _11200 = _11090.f90;\n                }\n                else\n                {\n                    _11200 = 1.0;\n                }\n                int param_28 = _11125;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _11027;\n                vec3 param_31 = _10967;\n                vec3 param_32 = _11067;\n                vec3 param_33 = f0;\n                float param_34 = _11200;\n                float param_35 = _11038;\n                float param_36 = _11051;\n                float param_37 = _11178;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11090.on)\n                {\n                    FaLayers param_38 = _11090;\n                    vec3 param_39 = area;\n                    int param_40 = _11125;\n                    vec3 param_41 = _11027;\n                    vec3 param_42 = _10967;\n                    vec3 param_43 = _11164.direction;\n                    float param_44 = _11051;\n                    float param_45 = _11178;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11090.on)\n                {\n                    FaLayers param_46 = _11090;\n                    vec3 param_47 = _11067;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _11027;\n                    vec3 param_50 = _10967;\n                    vec3 param_51 = _11164.direction;\n                    vec3 param_52 = _11183;\n                    float param_53 = _11172;\n                    float param_54 = _11051;\n                    float param_55 = _11188;\n                    float param_56 = _11193;\n                    float param_57 = _11042;\n                    float param_58 = _11046;\n                    int param_59 = _11125;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11178));\n                }\n                else\n                {\n                    float _11302 = ((_11188 * _11188) * (_11046 - 1.0)) + 1.0;\n                    int param_60 = _11125;\n                    lit += (((_11067 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11193, 5.0))) * (((_11046 / ((3.1415927410125732421875 * _11302) * _11302)) * (0.5 / max(mix((2.0 * _11172) * _11051, _11172 + _11051, _11042), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11172))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11172 * _11178));\n                }\n            }\n            if (_11138 && (!fa_light_is_area))\n            {\n                float _11370 = clamp(-_11171, 0.0, 1.0);\n                if (_11370 > 0.0)\n                {\n                    int param_61 = _11125;\n                    lit += (((_11067 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11178 * _11370) * pow(clamp(dot(_10967, -_11164.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _11090;\n        vec3 param_63 = _11027;\n        vec3 param_64 = _10967;\n        vec3 param_65 = f0;\n        float param_66 = _11038;\n        float param_67 = _11833;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11058 > 0.0)\n        {\n            float _11431;\n            if (_11090.on)\n            {\n                _11431 = _11090.f90;\n            }\n            else\n            {\n                _11431 = 1.0;\n            }\n            float _11439;\n            if (_11090.on)\n            {\n                _11439 = _11090.base_scale;\n            }\n            else\n            {\n                _11439 = 1.0;\n            }\n            Surface param_68 = Surface(_11828, _11829, _11830, _11831, _11832, _11833, _11834, _11835, _11836, _11837, _11838, _11839, _11840, _11841, _11842, _11843, _11844, _11845, _11846, _11847, _11848, _11849, _11850, _11851, _11852, _11853);\n            vec3 param_69 = _11027;\n            vec3 param_70 = _10967;\n            float param_71 = _11038;\n            vec3 param_72 = f0;\n            float param_73 = _11431;\n            float param_74 = _11439;\n            float param_75 = _11058;\n            float param_76 = fa_tr_blend;\n            vec3 _11463 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11463;\n        }\n        result = lit;\n    }\n    vec3 _11470 = result;\n    vec3 _11471 = _11470 + _11834;\n    result = _11471;\n    vec3 param_77 = _11471;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11480 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11487;\n    if (!_11480)\n    {\n        _11487 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11487 = _11480;\n    }\n    if (_11487)\n    {\n        bool _11503;\n        if (_10946)\n        {\n            _11503 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11503 = _10946;\n        }\n        vec4 _11504;\n        if (_11503)\n        {\n            _11504 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11504 = fa_mesh_fs_params[0];\n        }\n        vec3 _11514 = fa_world_pos - _11504.xyz;\n        float _11520 = dot(_11514, fa_mesh_fs_params[9].xyz);\n        bool _11524 = fa_mesh_fs_params[9].w > 0.5;\n        float _11525;\n        if (_11524)\n        {\n            _11525 = _11520;\n        }\n        else\n        {\n            _11525 = length(_11514);\n        }\n        float _11537 = _11525 - fa_mesh_fs_params[8].x;\n        if (_11537 > 0.0)\n        {\n            float _11546 = fa_mesh_fs_params[7].w * _11537;\n            float tau = _11546 * _11546;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11562;\n                if (_11524)\n                {\n                    _11562 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11520);\n                }\n                else\n                {\n                    bool _11582;\n                    if (_10946)\n                    {\n                        _11582 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11582 = _10946;\n                    }\n                    vec4 _11583;\n                    if (_11582)\n                    {\n                        _11583 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11583 = fa_mesh_fs_params[0];\n                    }\n                    _11562 = _11583.y;\n                }\n                float _11602 = mix(_11562, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11525, 0.0, 1.0));\n                float _11606 = fa_world_pos.y - _11602;\n                float _11611 = _11602 - fa_mesh_fs_params[8].z;\n                float _11616 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11619 = _11611 <= 0.0;\n                bool _11620 = !_11619;\n                bool _11626;\n                if (_11620)\n                {\n                    _11626 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11626 = _11619;\n                }\n                float _11627;\n                if (_11626)\n                {\n                    _11627 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11627 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11611, 80.0));\n                }\n                bool _11654;\n                if (_11620)\n                {\n                    _11654 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11654 = _11619;\n                }\n                float _11655;\n                if (_11654)\n                {\n                    _11655 = fa_mesh_fs_params[8].y * _11611;\n                }\n                else\n                {\n                    _11655 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11611, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11680 = _11616 <= 0.0;\n                bool _11687;\n                if (!_11680)\n                {\n                    _11687 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11687 = _11680;\n                }\n                float _11688;\n                if (_11687)\n                {\n                    _11688 = fa_mesh_fs_params[8].y * _11616;\n                }\n                else\n                {\n                    _11688 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11616, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11715;\n                if (abs(_11606) < 0.001000000047497451305389404296875)\n                {\n                    _11715 = _11627;\n                }\n                else\n                {\n                    _11715 = (_11688 - _11655) / _11606;\n                }\n                tau += (_11537 * max(_11715, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11525 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11768 = 1.0 - fa_tr_blend;\n        result /= vec3(_11768);\n        _11829 *= _11768;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11785 = fa_retro_depth(param_79);\n        result = _11785;\n    }\n    fa_frag_color = vec4(result, _11829);\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "inst_name": "_8947",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _736 = _574.world_pos;\n    fa_world_pos = _736;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_736, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_335",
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
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "inst_name": "_8947",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _723 = _566.world_pos;\n    fa_world_pos = _723;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_723, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_346",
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
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "inst_name": "_8947",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1005 = _833.world_pos;\n    fa_world_pos = _1005;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1005, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_372",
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
            "inst_name": "_752",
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
            "inst_name": "_2451",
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
            "inst_name": "_8947",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _615 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_615, 1.0);\n    fa_world_pos = _615;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_615 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_material[1];\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _220;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _220 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _220 = uv;\n    }\n    return _220;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _198 = fa_linear_to_srgb(param);\n        c = _198;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _207 = fa_srgb_to_linear(param_1);\n            c = _207;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _273 = fa_tex_fix(param_2, param_3);\n    vec4 _983 = base_t;\n    _983.x = _273.x;\n    _983.y = _273.y;\n    _983.z = _273.z;\n    base_t = _983;\n    vec4 _288 = (_983 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _926 = i.world_normal;\n    vec2 _949 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _326 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_326 * 2.0) - vec3(1.0);\n        bool _334 = fa_mesh_fs_params[57].w > 0.5;\n        bool _341;\n        if (_334)\n        {\n            _341 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _341 = _334;\n        }\n        if (_341)\n        {\n            _949 = m.xy;\n        }\n        else\n        {\n            vec3 _350 = m;\n            vec2 _352 = _350.xy * fa_mesh_fs_params[6].x;\n            vec3 _991 = _350;\n            _991.x = _352.x;\n            _991.y = _352.y;\n            m = _991;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _991;\n            _926 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _383 = fa_tex_fix(param_12, param_13);\n    vec4 _994 = mrt;\n    _994.x = _383.x;\n    _994.y = _383.y;\n    _994.z = _383.z;\n    mrt = _994;\n    vec4 _415 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _415.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _427 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _459 = fa_tex_fix(param_20, param_21);\n    float _931 = fa_mesh_fs_params[20].x;\n    float _932 = fa_mesh_fs_params[20].y;\n    float _935 = fa_mesh_fs_params[20].z;\n    float _934 = fa_mesh_fs_params[21].w;\n    float _937 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _931 *= _427.y;\n            _932 *= _427.z;\n            _934 *= _415.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _935 *= mrt.x;\n            _937 *= mrt.w;\n        }\n    }\n    return Surface(_288.xyz, _288.w, _926, clamp(fa_mesh_fs_params[5].x * _383.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _383.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_427.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _459), _931, _932, fa_mesh_fs_params[21].xyz, _934, _935, fa_mesh_fs_params[20].w, _937, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _949);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (fa_material[0].xyz * fa_material[0].w);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _797 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _797 = -_797;\n    }\n    vec2 param = fa_uv;\n    vec2 _629 = fa_retro_uv(param);\n    bool _637 = fa_mesh_fs_params[65].x > 0.0;\n    bool _645;\n    if (_637)\n    {\n        _645 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _645 = _637;\n    }\n    vec4 _646;\n    if (_645)\n    {\n        _646 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _646 = fa_mesh_fs_params[0];\n    }\n    vec3 _659 = normalize(_646.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _797, fa_world_tangent, _629, fa_vertex_color, _659, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _674 = normalize(param_3.normal);\n    vec3 _689 = normalize(vec3(dot(fa_pre_r0, _674), dot(fa_pre_r1, _674), dot(fa_pre_r2, _674)));\n    float _701 = _689.z;\n    vec2 e = _689.xy / vec2((abs(_689.x) + abs(_689.y)) + abs(_701));\n    if (_701 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _744 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _751;\n    if (_744)\n    {\n        _751 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _751 = _744;\n    }\n    if (_751)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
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
            "inst_name": "_75",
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
            "inst_name": "_343",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1091 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1091, 1.0);\n    fa_world_pos = _1091;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1091 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "glsl_name": "fa_prev_r0"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_prev_r1"
          },
          {
            "slot": 11,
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
            "inst_name": "_112",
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
            "inst_name": "_361",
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
            "inst_name": "_797",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1153 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1153, 1.0);\n    fa_world_pos = _1153;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1153 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_375",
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
            "inst_name": "_855",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1590 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1590, 1.0);\n    fa_world_pos = _1590;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1590 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_136",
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
            "inst_name": "_406",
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
            "inst_name": "_1275",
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
            "inst_name": "_135",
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
            "inst_name": "_215",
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
    }
  }
}
