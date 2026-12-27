{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fb9743b6ea0b009fb4899e39d23f6f28553cea09c2e56a1b58f4f204a8209aee",
  "slang": "glsl430",
  "params": [
    "alphaCutoff"
  ],
  "textures": [
    "mask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _428 = _278.world_pos;\n    fa_world_pos = _428;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_428, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5321[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8538;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8538 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8538 = uv;\n    }\n    return _8538;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1758 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1765;\n    if (!_1758)\n    {\n        _1765 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1765 = _1758;\n    }\n    bool _1773;\n    if (!_1765)\n    {\n        _1773 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1773 = _1765;\n    }\n    bool _1780;\n    if (!_1773)\n    {\n        _1780 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1780 = _1773;\n    }\n    bool _1787;\n    if (!_1780)\n    {\n        _1787 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1787 = _1780;\n    }\n    if (_1787)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1797 = vec4(world_pos, 1.0);\n    float _1803 = dot(fa_mesh_fs_params[16], _1797);\n    if (!(_1803 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1825 = vec2(dot(fa_mesh_fs_params[14], _1797), dot(fa_mesh_fs_params[15], _1797)) / vec2(_1803);\n    int _1829 = int(fa_mesh_fs_params[18].x);\n    int _1833 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1833) + clamp(int(floor(((_1825.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1833 - 1)) * _1829)) + clamp(int(floor(((_1825.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1829 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1909 = fa_cluster_texel(param);\n    return ivec2(int(_1909.x), int(_1909.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7267 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7270 = fwidth(_7267);\n    bool _7273 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7280;\n    if (!_7273)\n    {\n        _7280 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7280 = _7273;\n    }\n    if (_7280)\n    {\n        fa_rt_slope = min(1.5 * _7270, 0.100000001490116119384765625 * _7267);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7295 = fa_cluster_lookup(param);\n    fa_cl_slot = _7295.x;\n    fa_cl_local = _7295.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8522 = fa_linear_to_srgb(param);\n        c = _8522;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8530 = fa_srgb_to_linear(param_1);\n            c = _8530;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _629;\n    if (i.front_facing)\n    {\n        _629 = i.world_normal;\n    }\n    else\n    {\n        _629 = -i.world_normal;\n    }\n    vec3 _653 = normalize(i.world_tangent.xyz - (_629 * dot(_629, i.world_tangent.xyz)));\n    vec3 _680 = normalize(((_653 * m.x) + ((cross(_629, _653) * i.world_tangent.w) * m.y)) + (_629 * m.z));\n    vec3 _683;\n    if (i.front_facing)\n    {\n        _683 = _680;\n    }\n    else\n    {\n        _683 = -_680;\n    }\n    return _683;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8684 = fa_tex_fix(param_2, param_3);\n    vec4 _12147 = base_t;\n    _12147.x = _8684.x;\n    _12147.y = _8684.y;\n    _12147.z = _8684.z;\n    base_t = _12147;\n    vec4 _8698 = (_12147 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11866 = i.world_normal;\n    vec2 _11889 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8733 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8733 * 2.0) - vec3(1.0);\n        bool _8740 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8747;\n        if (_8740)\n        {\n            _8747 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8747 = _8740;\n        }\n        if (_8747)\n        {\n            _11889 = m.xy;\n        }\n        else\n        {\n            vec3 _8756 = m;\n            vec2 _8758 = _8756.xy * fa_mesh_fs_params[6].x;\n            vec3 _12155 = _8756;\n            _12155.x = _8758.x;\n            _12155.y = _8758.y;\n            m = _12155;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12155;\n            _11866 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8788 = fa_tex_fix(param_12, param_13);\n    vec4 _12158 = mrt;\n    _12158.x = _8788.x;\n    _12158.y = _8788.y;\n    _12158.z = _8788.z;\n    mrt = _12158;\n    vec4 _8818 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8818.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8829 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8861 = fa_tex_fix(param_20, param_21);\n    float _11871 = fa_mesh_fs_params[20].x;\n    float _11872 = fa_mesh_fs_params[20].y;\n    float _11875 = fa_mesh_fs_params[20].z;\n    float _11874 = fa_mesh_fs_params[21].w;\n    float _11877 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11871 *= _8829.y;\n            _11872 *= _8829.z;\n            _11874 *= _8818.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11875 *= mrt.x;\n            _11877 *= mrt.w;\n        }\n    }\n    return Surface(_8698.xyz, _8698.w, _11866, clamp(fa_mesh_fs_params[5].x * _8788.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8788.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8829.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8861), _11871, _11872, fa_mesh_fs_params[21].xyz, _11874, _11875, fa_mesh_fs_params[20].w, _11877, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11889);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1989 = rect.zw - rect.xy;\n    vec2 _1993 = _1989 * atlas;\n    vec2 _1997 = ddx * _1993;\n    vec2 _2001 = ddy * _1993;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1989), clamp(0.5 * log2(max(max(dot(_1997, _1997), dot(_2001, _2001)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2034 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2041;\n    if (!_2034)\n    {\n        _2041 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2041 = _2034;\n    }\n    if (_2041)\n    {\n        return;\n    }\n    vec3 _2047 = dFdx(world_pos);\n    vec3 _2050 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2054 = fa_cluster_texel(param);\n    int _2058 = int(_2054.w);\n    if (_2058 < 1)\n    {\n        return;\n    }\n    int _2068 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2068;\n    vec4 _2072 = fa_light_texel(param_1);\n    vec2 _2075 = _2072.yz;\n    int _2079 = int(_2072.w);\n    int param_2 = _2068 + 1;\n    vec4 _2084 = fa_light_texel(param_2);\n    float _2085 = _2084.x;\n    int _2091 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2095 = int(_2054.z);\n    vec3 _2360;\n    for (int k = 0; k < _2058; k++)\n    {\n        int _2108 = _2095 + k;\n        int param_3 = _2079 + (_2108 >> 2);\n        int _2125 = (_2068 + 2) + (int(fa_light_texel(param_3)[_2108 & 3]) * 7);\n        int param_4 = _2125 + 6;\n        vec4 _2130 = fa_light_texel(param_4);\n        if (((int(_2130.w + 0.5) >> _2091) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2125;\n        vec4 _2145 = fa_light_texel(param_5);\n        int param_6 = _2125 + 1;\n        vec4 _2150 = fa_light_texel(param_6);\n        int param_7 = _2125 + 2;\n        vec4 _2155 = fa_light_texel(param_7);\n        vec3 _2158 = _2145.xyz;\n        float _2163 = dot(_2158, world_pos) + _2145.w;\n        vec3 _2165 = _2150.xyz;\n        float _2170 = dot(_2165, world_pos) + _2150.w;\n        vec3 _2172 = _2155.xyz;\n        float _2177 = dot(_2172, world_pos) + _2155.w;\n        bool _2182 = abs(_2163) > 0.5;\n        bool _2190;\n        if (!_2182)\n        {\n            _2190 = abs(_2170) > 0.5;\n        }\n        else\n        {\n            _2190 = _2182;\n        }\n        bool _2198;\n        if (!_2190)\n        {\n            _2198 = abs(_2177) > 0.5;\n        }\n        else\n        {\n            _2198 = _2190;\n        }\n        if (_2198)\n        {\n            continue;\n        }\n        float _2213 = clamp(dot(geo_normal, normalize(_2172)) * _2130.z, 0.0, 1.0);\n        if (_2213 <= 0.0)\n        {\n            continue;\n        }\n        float _2233 = (clamp((0.5 - abs(_2177)) * 10.0, 0.0, 1.0) * _2213) * _2130.x;\n        vec2 _2241 = vec2(_2163 + 0.5, 0.5 - _2170);\n        vec2 _2251 = vec2(dot(_2158, _2047), dot(_2165, _2047));\n        vec2 _2261 = vec2(dot(_2158, _2050), dot(_2165, _2050));\n        int param_8 = _2125 + 5;\n        vec4 _2266 = fa_light_texel(param_8);\n        int param_9 = _2125 + 3;\n        vec4 _2271 = fa_light_texel(param_9);\n        int param_10 = _2125 + 4;\n        vec4 _2276 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2266.xyz;\n        bool _2286 = _2271.z > _2271.x;\n        if (_2286)\n        {\n            vec4 param_11 = _2271;\n            vec2 param_12 = _2241;\n            vec2 param_13 = _2075;\n            vec2 param_14 = _2251;\n            vec2 param_15 = _2261;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2085 > 0.5) && (_2085 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2312 = fa_dc_to_linear(param_16);\n                vec4 _11967 = tx;\n                _11967.x = _2312.x;\n                _11967.y = _2312.y;\n                _11967.z = _2312.z;\n                tx = _11967;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2233 * tex_a) * _2266.w, 0.0, 1.0)));\n        if (_2276.z > _2276.x)\n        {\n            vec4 param_17 = _2276;\n            vec2 param_18 = _2241;\n            vec2 param_19 = _2075;\n            vec2 param_20 = _2251;\n            vec2 param_21 = _2261;\n            vec4 _2356 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2085 > 1.5)\n            {\n                vec3 param_22 = _2356.xyz;\n                vec3 _2366 = fa_dc_to_srgb(param_22);\n                _2360 = _2366;\n            }\n            else\n            {\n                _2360 = _2356.xyz;\n            }\n            vec3 _2375 = (_2360 * 2.0) - vec3(1.0);\n            vec2 _2380 = _2375.xy * _2130.y;\n            vec3 _2402 = (normalize(_2158) * _2380.x) + (normalize(_2165) * _2380.y);\n            vec3 _2405 = normalize(normal);\n            normal = normalize(mix(_2405, normalize((_2405 * max(_2375.z, 0.0500000007450580596923828125)) + (_2402 - (_2405 * dot(_2405, _2402)))), vec3(clamp(_2233 * (_2286 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9190 = ix < org.x;\n    bool _9199;\n    if (!_9190)\n    {\n        _9199 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9199 = _9190;\n    }\n    bool _9207;\n    if (!_9199)\n    {\n        _9207 = iz < org.y;\n    }\n    else\n    {\n        _9207 = _9199;\n    }\n    bool _9216;\n    if (!_9207)\n    {\n        _9216 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9216 = _9207;\n    }\n    if (_9216)\n    {\n        return 0.0;\n    }\n    int _9226 = ((ix & 31) * 32) + (iz & 31);\n    int _9231 = base + (_9226 >> 2);\n    vec4 _9242 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9231 & 1023, _9231 >> 10), 0);\n    int _9245 = _9226 & 3;\n    float _9249;\n    if (_9245 == 0)\n    {\n        _9249 = _9242.x;\n    }\n    else\n    {\n        float _9257;\n        if (_9245 == 1)\n        {\n            _9257 = _9242.y;\n        }\n        else\n        {\n            float _9265;\n            if (_9245 == 2)\n            {\n                _9265 = _9242.z;\n            }\n            else\n            {\n                _9265 = _9242.w;\n            }\n            _9257 = _9265;\n        }\n        _9249 = _9257;\n    }\n    return float(y < (_9249 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9295 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9300 = _9295.xz - vec2(0.5);\n    vec2 _9303 = floor(_9300);\n    vec2 _9307 = _9300 - _9303;\n    int _9311 = int(_9303.x);\n    int _9315 = int(_9303.y);\n    int _9319 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9327 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9311;\n    int param_1 = _9315;\n    float _9335 = _9295.y;\n    float param_2 = _9335;\n    int param_3 = _9319;\n    ivec2 param_4 = _9327;\n    int _9343 = _9311 + 1;\n    int param_5 = _9343;\n    int param_6 = _9315;\n    float param_7 = _9335;\n    int param_8 = _9319;\n    ivec2 param_9 = _9327;\n    int _9357 = _9315 + 1;\n    int param_10 = _9311;\n    int param_11 = _9357;\n    float param_12 = _9335;\n    int param_13 = _9319;\n    ivec2 param_14 = _9327;\n    int param_15 = _9343;\n    int param_16 = _9357;\n    float param_17 = _9335;\n    int param_18 = _9319;\n    ivec2 param_19 = _9327;\n    float _9387 = _9307.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9387), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9387), _9307.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8977 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8987 = _8977 + vec3(dot(_8977, _8977.yzx + vec3(33.3300018310546875)));\n    return fract((_8987.x + _8987.y) * _8987.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9001 = floor(p);\n    vec2 _9004 = fract(p);\n    vec2 _9012 = (_9004 * _9004) * (vec2(3.0) - (_9004 * 2.0));\n    vec2 _9017 = mod(_9001, vec2(period));\n    vec2 _9024 = mod(_9001 + vec2(1.0), vec2(period));\n    vec2 param = _9017;\n    vec2 param_1 = vec2(_9024.x, _9017.y);\n    float _9036 = _9012.x;\n    vec2 param_2 = vec2(_9017.x, _9024.y);\n    vec2 param_3 = _9024;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9036), mix(fa_hash21(param_2), fa_hash21(param_3), _9036), _9012.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9079 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9079 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9087 = xz * 3.0;\n    vec2 _9093 = mod(floor(_9087), vec2(3840.0));\n    vec2 param = _9093 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9111 = fract(_9087) - vec2(0.5);\n    vec2 param_1 = _9093 + vec2(3.0);\n    vec2 param_2 = _9093 + vec2(29.0);\n    vec2 _9129 = _9111 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9093 + vec2(17.0);\n    float _9141 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9144 = length(_9129);\n    float _9149 = _9144 - (_9141 * 0.3499999940395355224609375);\n    return (_9129 / vec2(max(_9144, 9.9999997473787516355514526367188e-05))) * ((sin(_9149 * 70.0) * (((1.0 - _9141) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9149)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9111.x), abs(_9111.y))))) * _9079);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9403 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9403;\n    float _9407 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9407;\n    float _9411 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9411;\n    if (((_9403 <= 0.0) && (_9407 <= 0.0)) && (_9411 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9429 = 1.0 - fa_shelter(param);\n    float _9431 = wet;\n    float _9432 = _9431 * _9429;\n    wet = _9432;\n    float _9434 = snow;\n    float _9435 = _9434 * _9429;\n    snow = _9435;\n    float _9437 = pud;\n    float _9438 = _9437 * _9429;\n    pud = _9438;\n    if (((_9432 <= 0.0) && (_9435 <= 0.0)) && (_9438 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9453 = s.normal;\n    float _9457 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9453).y);\n    float _9460 = s.metallic;\n    float _9462 = 1.0 - clamp(_9460, 0.0, 1.0);\n    float _9466 = 1.0 - _9457;\n    float _9467 = wet * _9466;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9467) * _9462));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9467);\n    float _9490 = (0.300000011920928955078125 * _9467) * _9462;\n    if (_9490 > s.clearcoat)\n    {\n        s.clearcoat = _9490;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9503;\n    if (pud > 0.0)\n    {\n        _9503 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9503 = 0.0;\n    }\n    if (_9503 > 0.0)\n    {\n        vec2 _9521 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9521 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9521 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9554 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9503) * _9466;\n        if (_9554 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9554));\n            float _9569 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9569 > 0.0)\n            {\n                vec2 param_5 = _9521;\n                float param_6 = _9569;\n                float param_7 = fa_footprint;\n                vec2 _9581 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9581.x, 0.0, _9581.y) * _9554);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9554));\n            s.metallic *= (1.0 - _9554);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9554);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9554);\n            s.clearcoat = max(s.clearcoat, _9554);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9457 * 0.949999988079071044921875));\n    s.metallic *= _9466;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9457);\n    s.clearcoat *= _9466;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _711;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _711 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _711 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_711, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _739 = fa_dither_noise();\n        bool _742;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _742 = _739 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _742 = _739 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_742)\n        {\n            discard;\n        }\n    }\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5247 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5255 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5258 = int(_5247);\n    int _5261 = int(_5255);\n    float _5271 = _5255 - float(_5261);\n    int _5325 = (_5258 * 9) + _5261;\n    int _5345 = ((_5258 + 1) * 9) + _5261;\n    return mix(mix(_5321[_5325], _5321[_5325 + 1], _5271), mix(_5321[_5345], _5321[_5345 + 1], _5271), _5247 - float(_5258));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11775 = false;\n    float _11776 = 1.0;\n    float _11777 = 1.0;\n    float _11778 = 1.0;\n    float _11779 = 0.0;\n    float _11780 = 0.0;\n    float _11781 = 0.0;\n    float _11782 = 0.0;\n    float _11784 = 1.0;\n    bool _11785 = false;\n    vec3 _11786 = vec3(0.0);\n    float _11787 = 1.0;\n    float _11788 = 1.0;\n    float _11789 = 1.0;\n    float _11790 = 0.0;\n    float _11791 = 0.0;\n    vec3 _11792 = vec3(1.0, 0.0, 0.0);\n    vec3 _11793 = vec3(0.0, 0.0, 1.0);\n    float _11794 = 1.0;\n    float _11795 = 1.0;\n    bool _11796 = false;\n    float _11797 = 0.0;\n    vec3 _11798 = vec3(1.0, 0.0, 0.0);\n    float _11799 = 0.0;\n    float _11800 = 0.0;\n    vec3 _11801 = vec3(1.0);\n    float _11802 = 0.0;\n    float _5405 = clamp(s.specular, 0.0, 1.0);\n    float _5409 = clamp(s.ior, 1.0, 3.0);\n    bool _5414 = (_5405 != 1.0) || (_5409 != 1.5);\n    bool _5423;\n    if (!_5414)\n    {\n        _5423 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5423 = _5414;\n    }\n    if (_5423)\n    {\n        float _5431 = (_5409 - 1.0) / (_5409 + 1.0);\n        f0 = mix(min(vec3(_5431 * _5431) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5405, s.albedo, vec3(metallic));\n        _11776 = mix(_5405, 1.0, metallic);\n        _11775 = true;\n    }\n    float _5458 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5458 > 0.0)\n    {\n        float _5466 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11779 = _5458;\n        _11780 = _5466;\n        float _5473 = _5466 * _5466;\n        _11781 = _5473;\n        _11782 = _5473 * _5473;\n        float _5485 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11784 = _5485;\n        _11777 = 1.0 - (_5458 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5485, 0.0, 1.0), 5.0))));\n        _11775 = true;\n    }\n    vec3 _5504 = max(s.sheen_color, vec3(0.0));\n    float _5513 = max(_5504.x, max(_5504.y, _5504.z));\n    if (_5513 > 0.0)\n    {\n        float _5521 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11785 = true;\n        _11786 = _5504;\n        _11787 = _5521;\n        _11788 = _5521 * _5521;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5521;\n        float _5538 = fa_sheen_albedo(param, param_1);\n        _11790 = _5538;\n        _11789 = 1.0 - min(_5513 * _5538, 1.0);\n        _11775 = true;\n    }\n    _11778 = _11777 * _11789;\n    float _5557 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5557 != 0.0)\n    {\n        vec3 _5572 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5572;\n        if (dot(_5572, _5572) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5584 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5584.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5584.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5584.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5588 = t;\n        vec3 _5589 = normalize(_5588);\n        t = _5589;\n        vec3 _5614 = normalize((_5589 * cos(s.anisotropy_rotation)) + ((cross(n, _5589) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11792 = _5614;\n        _11793 = cross(n, _5614);\n        float _5624 = roughness * roughness;\n        float _5630 = mix(_5624, 1.0, _5557 * _5557);\n        bool _5632 = _5557 > 0.0;\n        _11794 = _5632 ? _5630 : _5624;\n        _11795 = _5632 ? _5624 : _5630;\n        _11791 = _5557;\n        _11775 = true;\n    }\n    float _5649 = clamp(s.hair, 0.0, 1.0);\n    if (_5649 > 0.0)\n    {\n        vec3 _5664 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5664;\n        if (dot(_5664, _5664) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5675 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5675.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5675.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5675.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5679 = t_1;\n        vec3 _5680 = normalize(_5679);\n        t_1 = _5680;\n        vec3 _5689 = cross(n, _5680) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11798 = normalize((t_1 * s.hair_flow.x) + (_5689 * s.hair_flow.y));\n        }\n        else\n        {\n            _11798 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5689 * sin(s.anisotropy_rotation)));\n        }\n        _11796 = true;\n        _11797 = _5649;\n        _11799 = clamp(s.hair_shift, -1.0, 1.0);\n        _11800 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11801 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11802 = clamp(s.hair_wrap, 0.0, 1.0) * _5649;\n        _11775 = true;\n    }\n    return FaLayers(_11775, _11776, _11777, _11778, _11779, _11780, _11781, _11782, i.world_normal, _11784, _11785, _11786, _11787, _11788, _11789, _11790, _11791, _11792, _11793, _11794, _11795, _11796, _11797, _11798, _11799, _11800, _11801, _11802);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4402 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4402;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5058 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5063 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5058 > 0.0005000000237487256526947021484375)\n    {\n        if (_5063)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5058;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5058;\n        }\n    }\n    bool _5114 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5114)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5145 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5145)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5063 || _5114) || _5145)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4422 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4425 = _4422.x;\n    float _4427 = _4422.z;\n    vec2 e = vec2(_4425, _4427);\n    if (_4422.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4427)) * ((_4425 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4425)) * ((_4427 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9670 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9675 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9680 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9685 = fa_light_texel(param_3);\n    bool _9688 = _9685.z < 0.5;\n    bool _9696;\n    if (!_9688)\n    {\n        _9696 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9696 = _9688;\n    }\n    if (_9696)\n    {\n        return vec3(0.0);\n    }\n    float _9703 = max(_9670.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9706 = _9675.xyz;\n    vec3 _9710 = _9670.xyz;\n    vec3 _9714 = (fa_world_pos - _9710) / vec3(_9703);\n    vec3 _9723 = min(_9714 + vec3(0.5), (_9706 - vec3(0.5)) - _9714);\n    float _9732 = min(_9723.x, min(_9723.y, _9723.z));\n    if (!(_9732 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9747 = _9706 - vec3(1.0);\n    vec3 _9748 = clamp(_9714, vec3(0.0), _9747);\n    vec3 _9756 = min(floor(_9748), max(_9706 - vec3(2.0), vec3(0.0)));\n    vec3 _9760 = _9748 - _9756;\n    vec3 _9771 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9703));\n    int _9776 = int(_9680.y + 0.5);\n    float _9781 = 0.3257350027561187744140625 * n.y;\n    float _9785 = 0.3257350027561187744140625 * n.z;\n    float _9789 = 0.3257350027561187744140625 * n.x;\n    float _9796 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9803 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9812 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9819 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9832 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9839 = 8 + int(_9685.w);\n    float _9866;\n    float _9879;\n    float _9893;\n    for (int k = 0; k < _9839; k++)\n    {\n        float _9852 = float(k & 1);\n        float _9856 = float((k >> 1) & 1);\n        float _9860 = float((k >> 2) & 1);\n        if (_9852 > 0.5)\n        {\n            _9866 = _9760.x;\n        }\n        else\n        {\n            _9866 = 1.0 - _9760.x;\n        }\n        if (_9856 > 0.5)\n        {\n            _9879 = _9760.y;\n        }\n        else\n        {\n            _9879 = 1.0 - _9760.y;\n        }\n        if (_9860 > 0.5)\n        {\n            _9893 = _9760.z;\n        }\n        else\n        {\n            _9893 = 1.0 - _9760.z;\n        }\n        float _9903 = (_9866 * _9879) * _9893;\n        if (!(_9903 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9916 = min(_9756 + vec3(_9852, _9856, _9860), _9747);\n        int _9936 = int(((_9680.x + _9916.x) + (_9675.x * (_9916.y + (_9675.y * _9916.z)))) + 0.5);\n        vec2 _9951 = vec2(float(_9936 % _9776) * 10.0, 1024.0 + (float(_9936 / _9776) * 11.0));\n        vec2 param_4 = _9951 + vec2(9.5, 10.5);\n        vec4 _9959 = fa_gi_fetch(param_4);\n        bool _9962 = _9959.y < 0.5;\n        bool _9971;\n        if (!_9962)\n        {\n            _9971 = _9959.x > _9685.y;\n        }\n        else\n        {\n            _9971 = _9962;\n        }\n        if (_9971)\n        {\n            continue;\n        }\n        vec3 _9983 = _9771 - (_9710 + (_9916 * _9703));\n        float _9986 = length(_9983);\n        vec3 _9992 = _9983 / vec3(max(_9986, 9.9999997473787516355514526367188e-05));\n        float _10002 = max(9.9999997473787516355514526367188e-05, (dot(-_9992, n) + 1.0) * 0.5);\n        float w = _9903 * (_10002 * _10002);\n        vec3 param_5 = _9992;\n        vec2 param_6 = (_9951 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10021 = fa_gi_fetch(param_6);\n        float _10028 = _9986 / max(_9680.z, 9.9999997473787516355514526367188e-05);\n        float _10031 = _10021.x;\n        if (_10028 > _10031)\n        {\n            float _10044 = max(_10021.y - (_10031 * _10031), 0.0);\n            float _10049 = _10028 - _10031;\n            float _10058 = _10044 / max(_10044 + (_10049 * _10049), 9.9999999600419720025001879548654e-13);\n            w *= ((_10058 * _10058) * _10058);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9951 + vec2(0.5, 10.5);\n        vec2 param_8 = _9951 + vec2(1.5, 10.5);\n        vec2 param_9 = _9951 + vec2(2.5, 10.5);\n        vec2 param_10 = _9951 + vec2(3.5, 10.5);\n        vec2 param_11 = _9951 + vec2(4.5, 10.5);\n        vec2 param_12 = _9951 + vec2(5.5, 10.5);\n        vec2 param_13 = _9951 + vec2(6.5, 10.5);\n        vec2 param_14 = _9951 + vec2(7.5, 10.5);\n        vec2 param_15 = _9951 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9781)) + (fa_gi_fetch(param_9).xyz * _9785)) + (fa_gi_fetch(param_10).xyz * _9789)) + (fa_gi_fetch(param_11).xyz * _9796)) + (fa_gi_fetch(param_12).xyz * _9803)) + (fa_gi_fetch(param_13).xyz * _9812)) + (fa_gi_fetch(param_14).xyz * _9819)) + (fa_gi_fetch(param_15).xyz * _9832)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9732 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10181;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10181 = _9685.x;\n    }\n    else\n    {\n        _10181 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9680.w * _10181);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10202 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10210;\n    if (_10202)\n    {\n        _10210 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10210 = _10202;\n    }\n    vec4 _10211;\n    if (_10210)\n    {\n        _10211 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10211 = fa_mesh_fs_params[0];\n    }\n    vec3 _10223 = normalize(_10211.xyz - fa_world_pos);\n    int _10228 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10233 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10233) && (k < 8); k++)\n    {\n        int param = _10228 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10223;\n        vec3 _10258 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10263 = param_3 * left;\n        acc += (_10258 * _10263);\n        left -= _10263;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10292 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10292;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10334 = vec4(fa_world_pos, 1.0);\n        vec2 _10353 = vec2(dot(fa_mesh_fs_params[26], _10334), dot(fa_mesh_fs_params[27], _10334)) / vec2(max(dot(fa_mesh_fs_params[28], _10334), 9.9999997473787516355514526367188e-05));\n        float _10362;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10362 = (_10353.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10362 = 0.5 - (_10353.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10353.x * 0.5) + 0.5, _10362) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7237;\n    if (fa_lm.z > 0.5)\n    {\n        _7237 = 0.0;\n    }\n    else\n    {\n        _7237 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7248 = _7237 < 1.0;\n    bool _7254;\n    if (_7248)\n    {\n        int param = li;\n        _7254 = fa_light_baked(param);\n    }\n    else\n    {\n        _7254 = _7248;\n    }\n    return _7254 ? _7237 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7475 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7481;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7481 = normalize(_7475);\n    }\n    else\n    {\n        _7481 = normalize(_7475 - world_pos);\n    }\n    vec3 _7496;\n    if (dot(gn, _7481) < 0.0)\n    {\n        _7496 = -gn;\n    }\n    else\n    {\n        _7496 = gn;\n    }\n    return _7496;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _990 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1003 = (c - (ru * hx)) - p;\n        vec3 _1009 = ru * (2.0 * hx);\n        float _1015 = max(dot(_1009, _1009), 9.9999999392252902907785028219223e-09);\n        float _1019 = dot(_1003, _1009);\n        float t = clamp((-_1019) / _1015, 0.0, 1.0);\n        if (_990)\n        {\n            float _1034 = dot(r, _1009);\n            float _1040 = _1015 - (_1034 * _1034);\n            if (abs(_1040) > (9.9999997473787516355514526367188e-06 * _1015))\n            {\n                t = clamp(((dot(r, _1003) * _1034) - _1019) / _1040, 0.0, 1.0);\n            }\n        }\n        return (p + _1003) + (_1009 * t);\n    }\n    vec3 q = p;\n    float _1072 = dot(r, axis);\n    bool _1080;\n    if (_990)\n    {\n        _1080 = abs(_1072) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1080 = _990;\n    }\n    if (_1080)\n    {\n        float _1090 = dot(c - p, axis) / _1072;\n        if (_1090 > 0.0)\n        {\n            q = p + (r * _1090);\n        }\n    }\n    vec3 _1103 = q - c;\n    vec2 xy = vec2(dot(_1103, ru), dot(_1103, uu));\n    if (shape > 0.5)\n    {\n        float _1118 = length(xy);\n        if (_1118 > hx)\n        {\n            xy *= (hx / _1118);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _759 = abs(d);\n    float _761 = _759.x;\n    float _763 = _759.y;\n    bool _764 = _761 >= _763;\n    bool _772;\n    if (_764)\n    {\n        _772 = _761 >= _759.z;\n    }\n    else\n    {\n        _772 = _764;\n    }\n    int _773;\n    if (_772)\n    {\n        _773 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _786;\n        if (_763 >= _759.z)\n        {\n            _786 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _786 = (d.z > 0.0) ? 4 : 5;\n        }\n        _773 = _786;\n    }\n    return _773;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _910 = dot(d, right);\n    float _914 = dot(d, up);\n    float _925;\n    if (((_910 * _910) + (_914 * _914)) > 1.0000000133514319600180897396058e-10)\n    {\n        _925 = atan(_914, _910) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _925 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_925 - floor(_925)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1156 = fa_light_base(param);\n    bool _1160 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1156;\n    vec4 _1164 = fa_light_texel(param_1);\n    int param_2 = _1156 + 1;\n    vec4 _1169 = fa_light_texel(param_2);\n    float _1172 = _1169.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1182 = _1160 && (_1172 > 2.5);\n    fa_light_is_area = _1182;\n    bool _1184 = _1172 < 0.5;\n    vec3 l;\n    if (_1184)\n    {\n        l = normalize(_1164.xyz);\n        if (_1160)\n        {\n            int param_3 = _1156 + 6;\n            vec4 _1198 = fa_light_texel(param_3);\n            if (_1198.z > 0.5)\n            {\n                int param_4 = _1156 + 4;\n                vec4 _1208 = fa_light_texel(param_4);\n                int param_5 = _1156 + 5;\n                vec4 _1213 = fa_light_texel(param_5);\n                vec2 param_6 = _1198.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1208.xyz) * _1208.w, (-dot(world_pos, _1213.xyz)) * _1213.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1243 = _1164.xyz;\n        vec3 _1245 = _1243 - world_pos;\n        vec3 to_light = _1245;\n        float _1248 = length(_1245);\n        float reach = _1248;\n        bool front = true;\n        if (_1182)\n        {\n            int param_8 = _1156 + 7;\n            reach = max(_1248 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1156 + 4;\n            vec4 _1272 = fa_light_texel(param_9);\n            int param_10 = _1156 + 5;\n            vec4 _1277 = fa_light_texel(param_10);\n            int param_11 = _1156 + 6;\n            vec4 _1282 = fa_light_texel(param_11);\n            float _1283 = _1282.w;\n            int param_12 = _1156 + 2;\n            vec3 _1290 = normalize(fa_light_texel(param_12).xyz);\n            bool _1292 = _1283 > 1.5;\n            bool _1300;\n            if (!_1292)\n            {\n                _1300 = dot(_1290, to_light) < 0.0;\n            }\n            else\n            {\n                _1300 = _1292;\n            }\n            front = _1300;\n            vec3 r = vec3(0.0);\n            bool _1306 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1314;\n            if (_1306)\n            {\n                _1314 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1314 = _1306;\n            }\n            vec4 _1315;\n            if (_1314)\n            {\n                _1315 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1315 = fa_mesh_fs_params[0];\n            }\n            vec3 _1328 = _1315.xyz - world_pos;\n            bool _1332 = dot(n, n) > 0.5;\n            bool _1340;\n            if (_1332)\n            {\n                _1340 = dot(_1328, _1328) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1340 = _1332;\n            }\n            if (_1340)\n            {\n                r = reflect(-normalize(_1328), normalize(n));\n            }\n            vec3 param_13 = _1243;\n            vec3 param_14 = _1290;\n            vec3 param_15 = _1272.xyz;\n            vec3 param_16 = _1277.xyz;\n            float param_17 = _1272.w;\n            float param_18 = _1277.w;\n            float param_19 = _1283;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1376 = length(to_light);\n        dist = _1376;\n        l = to_light / vec3(max(_1376, 9.9999997473787516355514526367188e-05));\n        float _1390 = reach / max(_1164.w, 0.001000000047497451305389404296875);\n        float _1396 = clamp(1.0 - (_1390 * _1390), 0.0, 1.0);\n        float _1398;\n        if (front)\n        {\n            _1398 = _1396 * _1396;\n        }\n        else\n        {\n            _1398 = 0.0;\n        }\n        atten = _1398;\n        bool _1409 = _1172 < 2.5;\n        if ((_1172 > 1.5) && _1409)\n        {\n            int param_22 = _1156 + 2;\n            vec4 _1417 = fa_light_texel(param_22);\n            float _1427 = _1417.w;\n            int param_23 = _1156 + 3;\n            vec4 _1432 = fa_light_texel(param_23);\n            float _1433 = _1432.x;\n            float cos_inner = _1433;\n            if (_1433 > 1.5)\n            {\n                cos_inner = mix(_1427, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1427, cos_inner, dot(-l, normalize(_1417.xyz)));\n        }\n        if (_1160 && (_1172 < 1.5))\n        {\n            int param_24 = _1156 + 6;\n            vec4 _1457 = fa_light_texel(param_24);\n            if (_1457.z > 0.5)\n            {\n                vec3 _1465 = -to_light;\n                int param_25 = _1156 + 4;\n                int param_26 = _1156 + 5;\n                vec3 _1479 = fa_light_texel(param_25).xyz;\n                vec3 _1483 = fa_light_texel(param_26).xyz;\n                vec3 _1492 = vec3(dot(_1465, _1479), dot(_1465, _1483), dot(_1465, cross(_1479, _1483)));\n                vec3 param_27 = _1492;\n                int _1496 = fa_cube_face(param_27);\n                int param_28 = _1496;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1523 = vec2(dot(_1492, cross(param_29, param_30)), dot(_1492, param_30)) / vec2(max(dot(_1492, param_29), 9.9999997473787516355514526367188e-05));\n                int _1527 = _1496 / 3;\n                vec2 param_31 = _1457.xy + (vec2(float(_1496 - (_1527 * 3)), float(_1527)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1523.x), 0.5 - (0.5 * _1523.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1156 + 7;\n            vec4 _1557 = fa_light_texel(param_33);\n            if (_1557.z > 0.5)\n            {\n                int param_34 = _1156 + 2;\n                int param_35 = _1156 + 4;\n                int param_36 = _1156 + 5;\n                vec2 param_37 = _1557.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1160 && _1409)\n            {\n                int param_42 = _1156 + 6;\n                vec4 _1604 = fa_light_texel(param_42);\n                int param_43 = _1156 + 7;\n                vec4 _1609 = fa_light_texel(param_43);\n                bool _1612 = _1604.z > 0.5;\n                bool _1619;\n                if (!_1612)\n                {\n                    _1619 = _1609.z > 0.5;\n                }\n                else\n                {\n                    _1619 = _1612;\n                }\n                if (_1619)\n                {\n                    int param_44 = _1156 + 2;\n                    vec4 _1626 = fa_light_texel(param_44);\n                    vec3 _1630 = normalize(_1626.xyz);\n                    int param_45 = _1156 + 4;\n                    vec4 _1635 = fa_light_texel(param_45);\n                    int param_46 = _1156 + 5;\n                    vec4 _1640 = fa_light_texel(param_46);\n                    if (_1612)\n                    {\n                        vec3 _1648 = -to_light;\n                        float _1655 = _1626.w;\n                        float _1671 = 0.5 / max(dot(_1648, _1630) * (sqrt(max(1.0 - (_1655 * _1655), 0.0)) / max(_1655, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1604.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1648, _1635.xyz) * _1671), 0.5 - (dot(_1648, _1640.xyz) * _1671));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1609.z > 0.5)\n                    {\n                        vec2 param_49 = _1609.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1630;\n                        vec3 param_52 = _1635.xyz;\n                        vec3 param_53 = _1640.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11763 = _1169.xyz * atten;\n    if (_1160)\n    {\n        _11763 *= fa_light_tint;\n    }\n    int _1740;\n    if (_1184)\n    {\n        _1740 = 0;\n    }\n    else\n    {\n        _1740 = ((_1172 > 1.5) && (_1172 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11763, atten, 1.0, dist, _1740);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2480;\n    if (i == 0)\n    {\n        _2480 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2496;\n        if (i == 1)\n        {\n            _2496 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2504;\n            if (i == 2)\n            {\n                _2504 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2504 = fa_shadows[24].w;\n            }\n            _2496 = _2504;\n        }\n        _2480 = _2496;\n    }\n    return _2480;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2537 = fa_shadow_depth(param, param_1);\n    float _2541;\n    if (conv.x < 0.5)\n    {\n        _2541 = _2537;\n    }\n    else\n    {\n        _2541 = (conv.y * conv.z) / (conv.z - (_2537 * (conv.z - conv.y)));\n    }\n    return _2541;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2444;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2444 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2444 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2444, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2587 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2593 = vec2(cos(_2587), sin(_2587));\n    vec2 dir = _2593;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2602;\n        if (k < 0.0)\n        {\n            _2602 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2602 = k;\n        }\n        float _2621 = clamp((_2602 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2640 = sqrt((float(i) + 0.5) * 0.0625) * _2621;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2640));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2654 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2654 < (zr - (_2640 * plane)))\n            {\n                sum += _2654;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2682 = sum / cnt;\n        float _2692;\n        if (k < 0.0)\n        {\n            _2692 = (-k) / max(_2682, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2692 = k;\n        }\n        radius = clamp(((max(zr - _2682, 0.0) * unit) * _2692) / texel_m, 1.5, 16.0);\n        dir = _2593;\n    }\n    float lit = 0.0;\n    int _2718 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2718; i_1++)\n    {\n        float _2737 = sqrt((float(i_1) + 0.5) / float(_2718)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2737));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2737 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2718);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2783 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2788 = clamp(dot(n, l), 0.0, 1.0);\n    float _2794 = sqrt(1.0 - (_2788 * _2788));\n    float _2802 = min(_2794 / max(_2788, 0.20000000298023223876953125), 4.0);\n    float _2807;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2807 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2807 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2832 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2807 * _2794)), 1.0);\n    float _2839 = _2832.x;\n    bool _2842 = _2839 < fa_shadows[ci * 1 + 16].x;\n    bool _2851;\n    if (!_2842)\n    {\n        _2851 = _2839 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2851 = _2842;\n    }\n    bool _2860;\n    if (!_2851)\n    {\n        _2860 = _2832.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2860 = _2851;\n    }\n    bool _2869;\n    if (!_2860)\n    {\n        _2869 = _2832.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2869 = _2860;\n    }\n    bool _2876;\n    if (!_2869)\n    {\n        _2876 = _2832.z > 1.0;\n    }\n    else\n    {\n        _2876 = _2869;\n    }\n    if (_2876)\n    {\n        return -1.0;\n    }\n    float _2884;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2884 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2884 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2832.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2832.z - ((_2884 * (1.0 + (0.5 * _2802))) / _2783);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2783;\n    float param_5 = _2783 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2802, 3.0)) * 0.5) / _2783;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3262 = int(fa_shadows[25].x + 0.5);\n    if (_3262 < 1)\n    {\n        return 1.0;\n    }\n    float _3277 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3262 - 1;\n    if (_3277 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3289 = _3262 > 1;\n    bool _3296;\n    if (_3289)\n    {\n        _3296 = _3277 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3296 = _3289;\n    }\n    if (_3296)\n    {\n        ci = 1;\n    }\n    bool _3300 = _3262 > 2;\n    bool _3307;\n    if (_3300)\n    {\n        _3307 = _3277 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3307 = _3300;\n    }\n    if (_3307)\n    {\n        ci = 2;\n    }\n    bool _3311 = _3262 > 3;\n    bool _3318;\n    if (_3311)\n    {\n        _3318 = _3277 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3318 = _3311;\n    }\n    if (_3318)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3329 = min(_3262, 4);\n    float _3370;\n    for (int c = ci; c < _3329; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3349 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3349;\n            break;\n        }\n        if (_3349 < 0.0)\n        {\n            continue;\n        }\n        s = _3349;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3370 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3370 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3389 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3370, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3277 - (fa_shadow_split_at(param_7) - _3389)) / _3389, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3421;\n        if ((ci + 1) < _3262)\n        {\n            _3421 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3421 = 1.0;\n        }\n        s = mix(s, _3421, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3531 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3537;\n    if (_3531)\n    {\n        _3537 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3537 = _3531;\n    }\n    if (_3537)\n    {\n        float _3551 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3559 = vec4(fa_world_pos, 1.0);\n        float _3565 = dot(fa_mesh_fs_params[28], _3559);\n        if (_3565 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3584 = vec2(dot(fa_mesh_fs_params[26], _3559), dot(fa_mesh_fs_params[27], _3559)) / vec2(_3565);\n            float _3589 = (_3584.x * 0.5) + 0.5;\n            float _3593;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3593 = (_3584.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3593 = 0.5 - (_3584.y * 0.5);\n            }\n            bool _3609 = _3589 >= 0.0;\n            bool _3615;\n            if (_3609)\n            {\n                _3615 = _3589 < 1.0;\n            }\n            else\n            {\n                _3615 = _3609;\n            }\n            bool _3621;\n            if (_3615)\n            {\n                _3621 = _3593 >= 0.0;\n            }\n            else\n            {\n                _3621 = _3615;\n            }\n            bool _3627;\n            if (_3621)\n            {\n                _3627 = _3593 < 1.0;\n            }\n            else\n            {\n                _3627 = _3621;\n            }\n            if (_3627)\n            {\n                vec4 _3651 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_3589, _3593) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _3654 = _3651.w > 0.5;\n                bool _3670;\n                if (_3654)\n                {\n                    _3670 = abs(_3551 - _3651.x) <= (((0.00200000009499490261077880859375 * _3551) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3670 = _3654;\n                }\n                if (_3670)\n                {\n                    rt_hit = true;\n                    rt_vis = _3651.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3679 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _3679)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        sun = fa_shadow_sun(param, param_1, param_2);\n    }\n    if (rt_hit)\n    {\n        float _3697;\n        if (_3679)\n        {\n            _3697 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3697 = rt_vis;\n        }\n        return _3697;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3715 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3722 = texelFetch(fa_screen_tex_fa_shadow_smp, _3715, 0);\n    bool _3725 = _3722.w > 0.5;\n    bool _3735;\n    if (_3725)\n    {\n        _3735 = abs(d - _3722.x) <= tol;\n    }\n    else\n    {\n        _3735 = _3725;\n    }\n    if (_3735)\n    {\n        best = min(best, mod(floor(_3722.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3715;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2942 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2949;\n    if (!_2942)\n    {\n        _2949 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2949 = _2942;\n    }\n    if (_2949)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2962 = fa_light_texel(param);\n    float _2963 = _2962.x;\n    if (_2963 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2972 = int(_2963 + 0.5);\n    int param_1 = _2972;\n    vec4 _2976 = fa_light_texel(param_1);\n    int param_2 = _2972 + 1;\n    vec4 _2981 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2984 = _2976.y;\n    if (_2984 > 0.0)\n    {\n        float _3001 = 1.0 - smoothstep(0.75 * _2984, _2984, length(world - fa_shadows[27].xyz));\n        fade = _3001;\n        if (_3001 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2976.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3025 = (_2972 + 2) + (face * 6);\n    int param_4 = _3025;\n    int param_5 = _3025 + 1;\n    int param_6 = _3025 + 3;\n    vec4 _3039 = fa_light_texel(param_6);\n    int param_7 = _3025 + 4;\n    vec4 _3044 = fa_light_texel(param_7);\n    int param_8 = _3025 + 5;\n    vec4 _3049 = fa_light_texel(param_8);\n    float _3061 = _3049.x * max(dot(_3039, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3066 = clamp(dot(n, l), 0.0, 1.0);\n    float _3089 = clamp(dot(n, _3039.xyz), -1.0, 1.0);\n    float _3108 = min(sqrt(1.0 - (_3089 * _3089)) / max(abs(dot(n, world - lpos)) / max(dot(_3039, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3111 = _2981.y;\n    float _3113;\n    if (_3111 > 0.0)\n    {\n        _3113 = _3111;\n    }\n    else\n    {\n        _3113 = 1.5 * _3061;\n    }\n    vec4 _3133 = vec4(world + (n * (_3113 * sqrt(1.0 - (_3066 * _3066)))), 1.0);\n    float _3137 = dot(_3039, _3133);\n    float _3140 = _3049.y;\n    if (_3137 < _3140)\n    {\n        return 1.0;\n    }\n    vec2 _3155 = vec2(dot(fa_light_texel(param_4), _3133), dot(fa_light_texel(param_5), _3133)) / vec2(_3137);\n    float _3157 = _3155.x;\n    bool _3160 = _3157 < _3044.x;\n    bool _3169;\n    if (!_3160)\n    {\n        _3169 = _3157 > _3044.z;\n    }\n    else\n    {\n        _3169 = _3160;\n    }\n    bool _3178;\n    if (!_3169)\n    {\n        _3178 = _3155.y < _3044.y;\n    }\n    else\n    {\n        _3178 = _3169;\n    }\n    bool _3187;\n    if (!_3178)\n    {\n        _3187 = _3155.y > _3044.w;\n    }\n    else\n    {\n        _3187 = _3178;\n    }\n    if (_3187)\n    {\n        return 1.0;\n    }\n    float _3193 = _2981.x;\n    float _3195;\n    if (_3193 > 0.0)\n    {\n        _3195 = _3193;\n    }\n    else\n    {\n        _3195 = 1.5 * _3061;\n    }\n    vec2 param_9 = _3155;\n    vec4 param_10 = _3044;\n    float param_11 = _3137 - (_3195 * (1.0 + (0.5 * _3108)));\n    float param_12 = _3061;\n    float param_13 = 1.0;\n    float param_14 = _3049.z * 0.25;\n    float param_15 = (_3061 * min(_3108, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3140, _3049.z);\n    int param_17 = int(_2976.z + 0.5);\n    float param_18 = _2976.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3985 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3991;\n    if (_3985)\n    {\n        _3991 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3991 = _3985;\n    }\n    bool _3997;\n    if (_3991)\n    {\n        _3997 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3997 = _3991;\n    }\n    if (_3997)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4009 = fa_light_texel(param);\n        float _4010 = _4009.z;\n        if (_4010 > 0.5)\n        {\n            traced = true;\n            float _4023 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4028 = fa_rt_slope;\n            float _4029 = ((0.00200000009499490261077880859375 * _4023) + 0.00999999977648258209228515625) + _4028;\n            vec4 _4035 = vec4(world, 1.0);\n            float _4040 = dot(fa_mesh_fs_params[28], _4035);\n            if (_4040 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4057 = vec2(dot(fa_mesh_fs_params[26], _4035), dot(fa_mesh_fs_params[27], _4035)) / vec2(_4040);\n                float _4062 = (_4057.x * 0.5) + 0.5;\n                float _4066;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4066 = (_4057.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4066 = 0.5 - (_4057.y * 0.5);\n                }\n                bool _4082 = _4062 >= 0.0;\n                bool _4088;\n                if (_4082)\n                {\n                    _4088 = _4062 < 1.0;\n                }\n                else\n                {\n                    _4088 = _4082;\n                }\n                bool _4094;\n                if (_4088)\n                {\n                    _4094 = _4066 >= 0.0;\n                }\n                else\n                {\n                    _4094 = _4088;\n                }\n                bool _4100;\n                if (_4094)\n                {\n                    _4100 = _4066 < 1.0;\n                }\n                else\n                {\n                    _4100 = _4094;\n                }\n                if (_4100)\n                {\n                    ivec2 _4107 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4118 = clamp(ivec2(vec2(_4062, _4066) * fa_mesh_fs_params[24].zw), ivec2(0), _4107 - ivec2(1));\n                    float _4122;\n                    if (_4010 < 1.5)\n                    {\n                        _4122 = 1.0;\n                    }\n                    else\n                    {\n                        _4122 = (_4010 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4137 = texelFetch(fa_screen_tex_fa_shadow_smp, _4118, 0);\n                    bool _4140 = _4137.w > 0.5;\n                    bool _4150;\n                    if (_4140)\n                    {\n                        _4150 = abs(_4023 - _4137.x) <= _4029;\n                    }\n                    else\n                    {\n                        _4150 = _4140;\n                    }\n                    if (_4150)\n                    {\n                        best = mod(floor(_4137.z / _4122), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _4118;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4118 + ivec2(-1);\n                        ivec2 param_2 = _4107;\n                        float param_3 = _4023;\n                        float param_4 = _4029;\n                        float param_5 = _4122;\n                        float param_6 = best;\n                        float _4175 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4175;\n                        ivec2 param_7 = _4118 + ivec2(0, -1);\n                        ivec2 param_8 = _4107;\n                        float param_9 = _4023;\n                        float param_10 = _4029;\n                        float param_11 = _4122;\n                        float param_12 = _4175;\n                        float _4189 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4189;\n                        ivec2 param_13 = _4118 + ivec2(1, -1);\n                        ivec2 param_14 = _4107;\n                        float param_15 = _4023;\n                        float param_16 = _4029;\n                        float param_17 = _4122;\n                        float param_18 = _4189;\n                        float _4203 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4203;\n                        ivec2 param_19 = _4118 + ivec2(-1, 0);\n                        ivec2 param_20 = _4107;\n                        float param_21 = _4023;\n                        float param_22 = _4029;\n                        float param_23 = _4122;\n                        float param_24 = _4203;\n                        float _4217 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4217;\n                        ivec2 param_25 = _4118 + ivec2(1, 0);\n                        ivec2 param_26 = _4107;\n                        float param_27 = _4023;\n                        float param_28 = _4029;\n                        float param_29 = _4122;\n                        float param_30 = _4217;\n                        float _4231 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4231;\n                        ivec2 param_31 = _4118 + ivec2(-1, 1);\n                        ivec2 param_32 = _4107;\n                        float param_33 = _4023;\n                        float param_34 = _4029;\n                        float param_35 = _4122;\n                        float param_36 = _4231;\n                        float _4245 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4245;\n                        ivec2 param_37 = _4118 + ivec2(0, 1);\n                        ivec2 param_38 = _4107;\n                        float param_39 = _4023;\n                        float param_40 = _4029;\n                        float param_41 = _4122;\n                        float param_42 = _4245;\n                        float _4259 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4259;\n                        ivec2 param_43 = _4118 + ivec2(1);\n                        ivec2 param_44 = _4107;\n                        float param_45 = _4023;\n                        float param_46 = _4029;\n                        float param_47 = _4122;\n                        float param_48 = _4259;\n                        float _4273 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4273;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4276 = !traced;\n    bool _4283;\n    if (!_4276)\n    {\n        _4283 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4283 = _4276;\n    }\n    if (_4283)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        m = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6434 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6441;\n    if (!_6434)\n    {\n        _6441 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6441 = _6434;\n    }\n    if (_6441)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6454 = fa_light_texel(param);\n    float _6455 = _6454.y;\n    float len = _6455;\n    if (_6455 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6465 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6473;\n    if (_6465)\n    {\n        _6473 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6473 = _6465;\n    }\n    vec4 _6474;\n    if (_6473)\n    {\n        _6474 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6474 = fa_mesh_fs_params[0];\n    }\n    float _6485 = length(world - _6474.xyz);\n    float _6494 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6485);\n    if (_6494 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6500 = len;\n    float _6503 = min(_6500, 0.89999997615814208984375 * dist);\n    len = _6503;\n    float _6508 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6485);\n    float _6513 = _6508 + (0.5 * _6503);\n    vec3 _6519 = world + (gn * _6508);\n    float _6521 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6582;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6536 = (float(k) + _6521) * 0.083333335816860198974609375;\n        vec3 _6544 = _6519 + (l * (_6536 * len));\n        vec4 _6550 = vec4(_6544, 1.0);\n        float _6555 = dot(fa_mesh_fs_params[28], _6550);\n        if (_6555 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6573 = vec2(dot(fa_mesh_fs_params[26], _6550), dot(fa_mesh_fs_params[27], _6550)) / vec2(_6555);\n        float _6577 = _6573.x * 0.5;\n        float _6578 = _6577 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6582 = (_6573.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6582 = 0.5 - (_6573.y * 0.5);\n        }\n        bool _6598 = _6578 < 0.0;\n        bool _6605;\n        if (!_6598)\n        {\n            _6605 = _6578 >= 1.0;\n        }\n        else\n        {\n            _6605 = _6598;\n        }\n        bool _6612;\n        if (!_6605)\n        {\n            _6612 = _6582 < 0.0;\n        }\n        else\n        {\n            _6612 = _6605;\n        }\n        bool _6619;\n        if (!_6612)\n        {\n            _6619 = _6582 >= 1.0;\n        }\n        else\n        {\n            _6619 = _6612;\n        }\n        if (_6619)\n        {\n            break;\n        }\n        vec4 _6643 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6578, _6582) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6643.w < 0.5)\n        {\n            continue;\n        }\n        float _6661 = (dot(fa_mesh_fs_params[29].xyz, _6544) + fa_mesh_fs_params[29].w) - _6643.x;\n        if ((_6661 > _6508) && (_6661 < _6513))\n        {\n            occ = max(occ, (1.0 - (_6536 * _6536)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6578, 0.5 - _6577), min(_6582, 1.0 - _6582))));\n        }\n    }\n    return 1.0 - (occ * _6494);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7321 = fa_baked_keep(param);\n    if (_7321 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7347 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11846 = _7347.color;\n    float _11847 = _7347.attenuation;\n    float _11848 = _7347.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7350 = _7347.type == 0;\n    if (_7350 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7347.direction;\n        float _7361 = fa_shadow_factor(param_5, param_6);\n        _11848 = _7361;\n        _11846 = (_11846 * _7361) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7374 = _7347.type != 0;\n        bool _7380;\n        if (_7374)\n        {\n            _7380 = _11847 > 0.0;\n        }\n        else\n        {\n            _7380 = _7374;\n        }\n        if (_7380)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7347.direction;\n            float _7399 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11848 = _7399;\n            _11846 = (_11846 * _7399) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7414 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7420;\n    if (_7414)\n    {\n        _7420 = _11847 > 0.0;\n    }\n    else\n    {\n        _7420 = _7414;\n    }\n    if (_7420)\n    {\n        float _7427;\n        if (_7350)\n        {\n            _7427 = 1000000000.0;\n        }\n        else\n        {\n            _7427 = _7347._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7347.direction;\n        float param_18 = _7427;\n        float _7445 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11848 *= _7445;\n        _11846 *= _7445;\n    }\n    float _7458 = _11847;\n    float _7459 = _7458 * _7321;\n    _11847 = _7459;\n    vec3 _7463 = _11846;\n    vec3 _7464 = _7463 * _7321;\n    _11846 = _7464;\n    return LightSample(_7347.direction, _7464, _7459, _11848, _7347._distance, _7347.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7535 = v - (n * dot(v, n));\n    vec3 t = _7535;\n    float _7539 = dot(_7535, _7535);\n    float l2 = _7539;\n    if (_7539 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7549;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7549 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7549 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7549;\n        l2 = dot(_7549, _7549);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7936;\n    if ((j == 0) || (j == 7))\n    {\n        _7936 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7946;\n        if ((j == 3) || (j == 4))\n        {\n            _7946 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7946 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7936 = _7946;\n    }\n    float _7967;\n    if ((j == 1) || (j == 2))\n    {\n        _7967 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7976;\n        if ((j == 5) || (j == 6))\n        {\n            _7976 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7976 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7967 = _7976;\n    }\n    return (pc + (ex * _7936)) + (ey * _7967);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7584 = dot(a, a);\n    float _7588 = dot(b, b);\n    if ((_7584 < 1.0000000195414813782625560981111e-24) || (_7588 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7602 = a * inversesqrt(_7584);\n    vec3 _7607 = b * inversesqrt(_7588);\n    float _7611 = dot(_7602, _7607);\n    float _7614 = abs(_7611);\n    float g = (((((((((((0.0416471660137176513671875 * _7614) - 0.1924748718738555908203125) * _7614) + 0.4179156124591827392578125) * _7614) - 0.616057217121124267578125) * _7614) + 0.777722418308258056640625) * _7614) - 0.999542415142059326171875) * _7614) + 1.570791721343994140625;\n    if (_7611 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7611 * _7611), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7602, _7607) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7671 = a.z > 0.0;\n    bool _7675 = b.z > 0.0;\n    if (_7671 && _7675)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7671 != _7675)\n        {\n            vec3 _7710 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7710.z = 0.0;\n            if (_7671)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7710;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7710;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7710;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7710;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7759 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7785 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7811 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7837 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7759;\n    vec3 param_1 = _7785;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7785;\n    vec3 param_7 = _7811;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7811;\n    vec3 param_13 = _7837;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7837;\n    vec3 param_19 = _7759;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8005 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8023;\n    for (int k = 0; k < (2 * _8005); k++)\n    {\n        bool _8020 = k >= _8005;\n        if (_8020)\n        {\n            _8023 = k - _8005;\n        }\n        else\n        {\n            _8023 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8005 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8069 = 2 * _8023;\n            int param_4 = _8069 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8069 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8069 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8106 = bvec4(_8020);\n        vec4 param_16 = vec4(_8106.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8106.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8106.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8106.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8117 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8020)\n        {\n            vec2 _12124 = sum;\n            _12124.y = _12124.y + _8117;\n            sum = _12124;\n        }\n        else\n        {\n            vec2 _12127 = sum;\n            _12127.x = _12127.x + _8117;\n            sum = _12127;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8141 = fa_light_base(param);\n    int param_1 = _8141;\n    int param_2 = _8141 + 1;\n    int param_3 = _8141 + 2;\n    int param_4 = _8141 + 4;\n    vec4 _8163 = fa_light_texel(param_4);\n    int param_5 = _8141 + 5;\n    vec4 _8168 = fa_light_texel(param_5);\n    int param_6 = _8141 + 6;\n    vec4 _8173 = fa_light_texel(param_6);\n    float _8174 = _8173.w;\n    vec3 _8179 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8181 = _8174 < 1.5;\n    bool _8188;\n    if (_8181)\n    {\n        _8188 = dot(normalize(fa_light_texel(param_3).xyz), _8179) >= 0.0;\n    }\n    else\n    {\n        _8188 = _8181;\n    }\n    if (_8188)\n    {\n        return vec3(0.0);\n    }\n    bool _8197 = (_8174 > 0.5) && _8181;\n    float _8201 = _8197 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8204 = _8163.xyz;\n    float _8206 = _8163.w;\n    vec3 _8212 = _8168.xyz;\n    float _8214 = _8168.w;\n    vec3 up = _8212 * (_8214 * _8201);\n    float _8220;\n    if (_8197)\n    {\n        _8220 = (3.1415927410125732421875 * _8206) * _8206;\n    }\n    else\n    {\n        _8220 = (4.0 * _8206) * _8214;\n    }\n    if (_8174 > 1.5)\n    {\n        vec3 _8246 = cross(_8204, -_8179);\n        vec3 perp = _8246;\n        float _8250 = dot(_8246, _8246);\n        vec3 _8253;\n        if (_8250 > 1.0000000133514319600180897396058e-10)\n        {\n            _8253 = perp * inversesqrt(_8250);\n        }\n        else\n        {\n            _8253 = _8212;\n        }\n        perp = _8253;\n        up = _8253 * _8214;\n    }\n    float _8274 = max(_8220, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8284 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8284;\n    vec3 param_10 = n;\n    vec3 param_11 = _8179;\n    vec3 param_12 = _8284;\n    vec3 param_13 = n;\n    vec3 param_14 = _8204 * (_8206 * _8201);\n    vec3 param_15 = _8284;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8315 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8315;\n    vec2 param_21 = _8315 + vec2(64.0, 0.0);\n    vec4 _8325 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8174;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8337 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8337.x) + (((f0 * _8325.x) + ((vec3(f90) - f0) * _8325.y)) * _8337.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8179, _8179)) + _8274) / _8274) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6045 = 1.0 / alpha;\n    return ((2.0 + _6045) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6045)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6080 = max(dot(L.nc, l), 0.0);\n    float _6086 = max(dot(L.nc, h), 0.0);\n    float _6095 = ((_6086 * _6086) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6095) * _6095)) * (0.5 / max(mix((2.0 * _6080) * L.coat_ndv, _6080 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6080)) * _6080;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8374;\n    if (L.sheen_on)\n    {\n        _8374 = L.sheen_scale;\n    }\n    else\n    {\n        _8374 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8374);\n    vec3 _8387 = normalize(l + v);\n    int param = li;\n    vec3 _8398 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8407 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8387), 0.0);\n        float param_3 = _8407;\n        float param_4 = ndv;\n        result += ((L.sheen * _8398) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8407)) * _8407) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8387;\n        float param_8 = max(dot(v, _8387), 0.0);\n        result += (_8398 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5948 = tdh / at;\n    float _5952 = bdh / ab;\n    float _5964 = ((_5948 * _5948) + (_5952 * _5952)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5964) * _5964);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6148 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6152 = max(_6148 * 0.25, 1.0);\n    float _6174 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6178 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6174) * pow(sqrt(max(1.0 - (_6174 * _6174), 0.0)), _6148)) * (_6148 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6178) * pow(sqrt(max(1.0 - (_6178 * _6178), 0.0)), _6152)) * (_6152 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6225 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6238 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6304 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6304) * _6304);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6238 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6225);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6238;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6238 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6225, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6225));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _3757 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3764 = texelFetch(fa_screen_tex_fa_shadow_smp, _3757, 0);\n    float _3770 = abs(d - _3764.x);\n    if ((_3764.w > 0.5) && (_3770 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _3770;\n        fa_rt_many_px = _3757;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _3787 = vec4(world, 1.0);\n    vec2 _3806 = vec2(dot(fa_mesh_fs_params[26], _3787), dot(fa_mesh_fs_params[27], _3787)) / vec2(max(dot(fa_mesh_fs_params[28], _3787), 9.9999997473787516355514526367188e-05));\n    float _3815;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _3815 = (_3806.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _3815 = 0.5 - (_3806.y * 0.5);\n    }\n    ivec2 _3833 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _3844 = clamp(ivec2(vec2((_3806.x * 0.5) + 0.5, _3815) * fa_mesh_fs_params[24].zw), ivec2(0), _3833 - ivec2(1));\n    float _3853 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _3844;\n    ivec2 param_1 = _3833;\n    float param_2 = _3853;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _3853)))\n    {\n        ivec2 param_3 = _3844 + ivec2(-1, 0);\n        ivec2 param_4 = _3833;\n        float param_5 = _3853;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _3844 + ivec2(1, 0);\n        ivec2 param_7 = _3833;\n        float param_8 = _3853;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _3844 + ivec2(0, -1);\n        ivec2 param_10 = _3833;\n        float param_11 = _3853;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _3844 + ivec2(0, 1);\n        ivec2 param_13 = _3833;\n        float param_14 = _3853;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _3844 + ivec2(-1);\n        ivec2 param_16 = _3833;\n        float param_17 = _3853;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _3844 + ivec2(1, -1);\n        ivec2 param_19 = _3833;\n        float param_20 = _3853;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _3844 + ivec2(-1, 1);\n        ivec2 param_22 = _3833;\n        float param_23 = _3853;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _3844 + ivec2(1);\n        ivec2 param_25 = _3833;\n        float param_26 = _3853;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _3953 = _3833.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _3953, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_3953, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5211 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5214 = _5211.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5214 * _5214, exp2((-9.27999973297119140625) * ndv)) * _5214) + _5211.y)) + _5211.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4642 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4649 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4656 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4662 = dot(bx.xyz, d);\n    float _4666 = dot(by.xyz, d);\n    float _4670 = dot(bz.xyz, d);\n    float _4676;\n    if (_4662 > 9.9999999747524270787835121154785e-07)\n    {\n        _4676 = (1.0 - _4642) / _4662;\n    }\n    else\n    {\n        float _4690;\n        if (_4662 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4690 = ((-1.0) - _4642) / _4662;\n        }\n        else\n        {\n            _4690 = 1000000015047466219876688855040.0;\n        }\n        _4676 = _4690;\n    }\n    float tx = _4676;\n    float _4707;\n    if (_4666 > 9.9999999747524270787835121154785e-07)\n    {\n        _4707 = (1.0 - _4649) / _4666;\n    }\n    else\n    {\n        float _4720;\n        if (_4666 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4720 = ((-1.0) - _4649) / _4666;\n        }\n        else\n        {\n            _4720 = 1000000015047466219876688855040.0;\n        }\n        _4707 = _4720;\n    }\n    float ty = _4707;\n    float _4736;\n    if (_4670 > 9.9999999747524270787835121154785e-07)\n    {\n        _4736 = (1.0 - _4656) / _4670;\n    }\n    else\n    {\n        float _4749;\n        if (_4670 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4749 = ((-1.0) - _4656) / _4670;\n        }\n        else\n        {\n            _4749 = 1000000015047466219876688855040.0;\n        }\n        _4736 = _4749;\n    }\n    float _4761 = tx;\n    float _4764 = (_4761 > 0.0) ? _4761 : 1000000015047466219876688855040.0;\n    tx = _4764;\n    float _4765 = ty;\n    float _4768 = (_4765 > 0.0) ? _4765 : 1000000015047466219876688855040.0;\n    ty = _4768;\n    float _4778 = min(_4764, min(_4768, (_4736 > 0.0) ? _4736 : 1000000015047466219876688855040.0));\n    if (_4778 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4794 = (fa_world_pos + (d * _4778)) - posw.xyz;\n    vec3 _4799;\n    if (dot(_4794, _4794) > 1.0000000133514319600180897396058e-10)\n    {\n        _4799 = normalize(_4794);\n    }\n    else\n    {\n        _4799 = d;\n    }\n    return _4799;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4474;\n    if (lv == 0)\n    {\n        _4474 = 0.0;\n    }\n    else\n    {\n        _4474 = res + 2.0;\n    }\n    float _4484;\n    if (lv == 0)\n    {\n        _4484 = 0.0;\n    }\n    else\n    {\n        _4484 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4474, _4484)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4530;\n    if (res > 64.5)\n    {\n        _4530 = 5.0;\n    }\n    else\n    {\n        _4530 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4545 = clamp(rough, 0.0, 1.0) * (_4530 - 1.0);\n    int _4552 = int(min(floor(_4545), _4530 - 2.0));\n    float _4557 = _4545 - float(_4552);\n    vec3 param = d;\n    vec2 _4561 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4552;\n    vec2 param_4 = _4561;\n    vec3 _4571 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4557 < 0.00200000009499490261077880859375)\n    {\n        return _4571;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4552 + 1;\n    vec2 param_8 = _4561;\n    return mix(_4571, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4557));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4825 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4829 = _4825 > 0.0005000000237487256526947021484375;\n    bool _4836;\n    if (_4829)\n    {\n        _4836 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4836 = _4829;\n    }\n    if (_4836)\n    {\n        float _4842 = rough * rough;\n        float _4873 = 0.60000002384185791015625 * _4842;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4842)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4873, 0.0500000007450580596923828125 + _4873, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4842 * 0.60000002384185791015625)) * _4825;\n    }\n    vec4 _4937;\n    vec4 _4958;\n    vec4 _4972;\n    vec4 _4986;\n    vec4 _5000;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4825;\n        bool _4927;\n        if (_4829)\n        {\n            _4927 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4927 = _4829;\n        }\n        bool run = _4927;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4937 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4937 = fa_mesh_fs_params[47];\n            }\n            origin = _4937.xy;\n            res = _4937.z;\n            wgt = _4937.w;\n            run = _4937.w > 0.0;\n            if (t == 1)\n            {\n                _4958 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4958 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4972 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4972 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4986 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4986 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5000 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5000 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4958;\n                vec4 param_2 = _4972;\n                vec4 param_3 = _4986;\n                vec4 param_4 = _5000;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5768 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5768, _5768) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5768), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5796;\n            if (L.aniso >= 0.0)\n            {\n                _5796 = L.b;\n            }\n            else\n            {\n                _5796 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5796, v), _5796), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5827 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5827.x) + (vec3(L.f90) * _5827.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5897 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5897.x) + _5897.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6765 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6769 = fa_xm_origin(param_1);\n    vec2 _6775 = (uv * _6765) - vec2(0.5);\n    vec2 _6778 = fract(_6775);\n    vec2 _6781 = floor(_6775);\n    vec2 param_2 = _6765;\n    vec2 param_3 = _6769;\n    vec2 param_4 = _6781;\n    vec2 param_5 = _6765;\n    vec2 param_6 = _6769;\n    vec2 param_7 = _6781 + vec2(1.0, 0.0);\n    vec2 param_8 = _6765;\n    vec2 param_9 = _6769;\n    vec2 param_10 = _6781 + vec2(0.0, 1.0);\n    vec2 param_11 = _6765;\n    vec2 param_12 = _6769;\n    vec2 param_13 = _6781 + vec2(1.0);\n    vec3 _6823 = vec3(_6778.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6823), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6823), vec3(_6778.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6842 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6846 = clamp(lod, 0.0, _6842);\n    int _6850 = int(floor(_6846));\n    int param = _6850;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6860 = float(_6850);\n    float _6861 = _6846 - _6860;\n    bool _6863 = _6861 > 0.001000000047497451305389404296875;\n    bool _6870;\n    if (_6863)\n    {\n        _6870 = _6860 < _6842;\n    }\n    else\n    {\n        _6870 = _6863;\n    }\n    if (_6870)\n    {\n        int param_2 = _6850 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6861));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6896 = fa_env_brdf(param, param_1);\n    vec3 _6920 = ((vec3(1.0) - clamp((f0 * _6896.x) + (vec3(f90) * _6896.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6920;\n    float _6926 = max(s.thickness, 0.0);\n    bool _6931 = _6926 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6931)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6926);\n    }\n    bool _6956 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6962;\n    if (_6956)\n    {\n        _6962 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6962 = _6956;\n    }\n    bool _6969;\n    if (!_6962)\n    {\n        _6969 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6969 = _6962;\n    }\n    if (_6969)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6984 = vec4(fa_world_pos, 1.0);\n    float _6989 = dot(fa_mesh_fs_params[28], _6984);\n    vec2 uv0 = vec2(0.5);\n    if (_6989 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7007 = vec2(dot(fa_mesh_fs_params[26], _6984), dot(fa_mesh_fs_params[27], _6984)) / vec2(_6989);\n        float _7015;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7015 = (_7007.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7015 = 0.5 - (_7007.y * 0.5);\n        }\n        uv0 = vec2((_7007.x * 0.5) + 0.5, _7015);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7036 = fa_xm_size(param_2);\n        vec2 _7044 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7036);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7044), 0).w > 0.5)\n        {\n            int _7064 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7087 = abs(dx) > _7064;\n                    bool _7095;\n                    if (!_7087)\n                    {\n                        _7095 = abs(dy) > _7064;\n                    }\n                    else\n                    {\n                        _7095 = _7087;\n                    }\n                    if (_7095)\n                    {\n                        continue;\n                    }\n                    vec4 _7116 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7044 + vec2(float(dx), float(dy)), vec2(0.0), _7036 - vec2(1.0))), 0);\n                    if (_7116.w > 0.5)\n                    {\n                        acc += _7116.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6920 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6931)\n    {\n        vec4 _7164 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6926), 1.0);\n        float _7169 = dot(fa_mesh_fs_params[28], _7164);\n        uv = vec2(0.5);\n        if (_7169 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7186 = vec2(dot(fa_mesh_fs_params[26], _7164), dot(fa_mesh_fs_params[27], _7164)) / vec2(_7169);\n            float _7194;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7194 = (_7186.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7194 = 0.5 - (_7186.y * 0.5);\n            }\n            uv = vec2((_7186.x * 0.5) + 0.5, _7194);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3449 = int(fa_shadows[25].x + 0.5);\n    float _3459 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3464 = _3449 > 0;\n    bool _3473;\n    if (_3464)\n    {\n        int param = _3449 - 1;\n        _3473 = _3459 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3473 = _3464;\n    }\n    if (_3473)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3479 = _3449 > 1;\n        bool _3486;\n        if (_3479)\n        {\n            _3486 = _3459 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3486 = _3479;\n        }\n        if (_3486)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3492 = _3449 > 2;\n        bool _3499;\n        if (_3492)\n        {\n            _3499 = _3459 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3499 = _3492;\n        }\n        if (_3499)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3505 = _3449 > 3;\n        bool _3512;\n        if (_3505)\n        {\n            _3512 = _3459 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3512 = _3505;\n        }\n        if (_3512)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8554 = ivec2(frag) & ivec2(3);\n    int _8557 = _8554.x;\n    int _8560 = _8554.y;\n    int _8561 = _8560 & 1;\n    int _8574 = _8560 >> 1;\n    return (float((4 * ((2 * ((_8557 & 1) ^ _8561)) + _8561)) + ((2 * ((_8557 >> 1) ^ _8574)) + _8574)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8597 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8597)\n    {\n        vec3 param = c;\n        vec3 _8602 = fa_linear_to_srgb(param);\n        c = _8602;\n    }\n    float _8607 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8612;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8622;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8622 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8622 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8622, 0.0);\n        _8612 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8612 = 0.5;\n    }\n    c = floor((c * _8607) + vec3(_8612)) / vec3(_8607);\n    if (_8597)\n    {\n        vec3 param_2 = c;\n        vec3 _8652 = fa_srgb_to_linear(param_2);\n        c = _8652;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11367 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11367 = -_11367;\n    }\n    vec2 param = fa_uv;\n    vec2 _10468 = fa_retro_uv(param);\n    bool _10475 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10483;\n    if (_10475)\n    {\n        _10483 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10483 = _10475;\n    }\n    vec4 _10484;\n    if (_10483)\n    {\n        _10484 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10484 = fa_mesh_fs_params[0];\n    }\n    vec3 _10496 = normalize(_10484.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11367, fa_world_tangent, _10468, fa_vertex_color, _10496, gl_FrontFacing);\n    Surface _10504 = fa_standard_surface(param_2);\n    vec3 _11398 = _10504.albedo;\n    float _11399 = _10504.alpha;\n    vec3 _11400 = _10504.normal;\n    float _11401 = _10504.metallic;\n    float _11402 = _10504.roughness;\n    float _11403 = _10504.occlusion;\n    vec3 _11404 = _10504.emission;\n    float _11405 = _10504.clearcoat;\n    float _11406 = _10504.clearcoat_roughness;\n    vec3 _11407 = _10504.sheen_color;\n    float _11408 = _10504.sheen_roughness;\n    float _11409 = _10504.anisotropy;\n    float _11410 = _10504.anisotropy_rotation;\n    float _11411 = _10504.specular;\n    float _11412 = _10504.ior;\n    vec3 _11413 = _10504.specular_color;\n    float _11414 = _10504.transmission;\n    float _11415 = _10504.thickness;\n    vec3 _11416 = _10504.attenuation_color;\n    float _11417 = _10504.attenuation_distance;\n    float _11418 = _10504.hair;\n    float _11419 = _10504.hair_shift;\n    float _11420 = _10504.hair_secondary_shift;\n    vec3 _11421 = _10504.hair_secondary_color;\n    float _11422 = _10504.hair_wrap;\n    vec2 _11423 = _10504.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11367, fa_world_tangent, _10468, fa_vertex_color, _10496, gl_FrontFacing);\n    Surface param_4 = _10504;\n    surface(param_3, param_4);\n    _11398 = param_4.albedo;\n    _11399 = param_4.alpha;\n    _11400 = param_4.normal;\n    _11401 = param_4.metallic;\n    _11402 = param_4.roughness;\n    _11403 = param_4.occlusion;\n    _11404 = param_4.emission;\n    _11405 = param_4.clearcoat;\n    _11406 = param_4.clearcoat_roughness;\n    _11407 = param_4.sheen_color;\n    _11408 = param_4.sheen_roughness;\n    _11409 = param_4.anisotropy;\n    _11410 = param_4.anisotropy_rotation;\n    _11411 = param_4.specular;\n    _11412 = param_4.ior;\n    _11413 = param_4.specular_color;\n    _11414 = param_4.transmission;\n    _11415 = param_4.thickness;\n    _11416 = param_4.attenuation_color;\n    _11417 = param_4.attenuation_distance;\n    _11418 = param_4.hair;\n    _11419 = param_4.hair_shift;\n    _11420 = param_4.hair_secondary_shift;\n    _11421 = param_4.hair_secondary_color;\n    _11422 = param_4.hair_wrap;\n    _11423 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11367;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11398 = param_7;\n    _11400 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11398, _11399, _11400, _11401, _11402, _11403, _11404, _11405, _11406, _11407, _11408, _11409, _11410, _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423);\n        vec3 param_10 = _11367;\n        fa_apply_weather(param_9, param_10);\n        _11398 = param_9.albedo;\n        _11399 = param_9.alpha;\n        _11400 = param_9.normal;\n        _11401 = param_9.metallic;\n        _11402 = param_9.roughness;\n        _11403 = param_9.occlusion;\n        _11404 = param_9.emission;\n        _11405 = param_9.clearcoat;\n        _11406 = param_9.clearcoat_roughness;\n        _11407 = param_9.sheen_color;\n        _11408 = param_9.sheen_roughness;\n        _11409 = param_9.anisotropy;\n        _11410 = param_9.anisotropy_rotation;\n        _11411 = param_9.specular;\n        _11412 = param_9.ior;\n        _11413 = param_9.specular_color;\n        _11414 = param_9.transmission;\n        _11415 = param_9.thickness;\n        _11416 = param_9.attenuation_color;\n        _11417 = param_9.attenuation_distance;\n        _11418 = param_9.hair;\n        _11419 = param_9.hair_shift;\n        _11420 = param_9.hair_secondary_shift;\n        _11421 = param_9.hair_secondary_color;\n        _11422 = param_9.hair_wrap;\n        _11423 = param_9.hair_flow;\n    }\n    float param_11 = _11399;\n    float _10543 = fa_alpha_clip(param_11);\n    _11399 = _10543;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11398;\n    }\n    else\n    {\n        vec3 _10562 = normalize(_11400);\n        float _10569 = clamp(_11401, 0.0, 1.0);\n        float _10573 = clamp(_11402, 0.0500000007450580596923828125, 1.0);\n        float _10577 = _10573 * _10573;\n        float _10581 = _10577 * _10577;\n        float _10586 = max(dot(_10562, _10496), 9.9999997473787516355514526367188e-05);\n        float _10592 = 1.0 - _10569;\n        float _10593 = clamp(_11414, 0.0, 1.0) * _10592;\n        vec3 _10602 = (_11398 * _10592) * (1.0 - _10593);\n        vec3 _10609 = mix(vec3(0.039999999105930328369140625), _11398, vec3(_10569));\n        vec3 f0 = _10609;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _11367, fa_world_tangent, _10468, fa_vertex_color, _10496, gl_FrontFacing);\n        Surface param_13 = Surface(_11398, _11399, _11400, _11401, _11402, _11403, _11404, _11405, _11406, _11407, _11408, _11409, _11410, _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423);\n        vec3 param_14 = _10562;\n        vec3 param_15 = _10496;\n        float param_16 = _10569;\n        float param_17 = _10573;\n        vec3 param_18 = _10609;\n        FaLayers _10625 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n        f0 = param_18;\n        vec3 param_19 = _10562;\n        vec3 lit = (fa_indirect_diffuse(param_19) * _10602) * _11403;\n        if (_10625.on)\n        {\n            lit *= _10625.base_scale;\n        }\n        int _10647 = fa_cl_ndir + fa_cl_local;\n        float _10752;\n        for (int ln = 0; ln < _10647; ln++)\n        {\n            int param_20 = ln;\n            int _10660 = fa_cl_light(param_20);\n            int param_21 = _10660;\n            if (fa_baked_keep(param_21) <= 0.0)\n            {\n                continue;\n            }\n            bool _10674 = (fa_mesh_fs_params[53].y > 0.5) && (ln >= fa_cl_ndir);\n            bool _10681;\n            if (_10674)\n            {\n                int param_22 = _10660;\n                _10681 = !fa_light_baked(param_22);\n            }\n            else\n            {\n                _10681 = _10674;\n            }\n            if (_10681)\n            {\n                continue;\n            }\n            vec3 sgn = _11367;\n            bool _10690 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10697;\n            if (_10690)\n            {\n                int param_23 = _10660;\n                _10697 = fa_light_type(param_23) < 2.5;\n            }\n            else\n            {\n                _10697 = _10690;\n            }\n            if (_10697)\n            {\n                int param_24 = _10660;\n                vec3 param_25 = fa_world_pos;\n                vec3 param_26 = _11367;\n                sgn = fa_leaf_shadow_normal(param_24, param_25, param_26);\n            }\n            int param_27 = _10660;\n            vec3 param_28 = fa_world_pos;\n            vec3 param_29 = sgn;\n            LightSample _10716 = fa_light_shadowed(param_27, param_28, param_29);\n            float _10723 = dot(_10562, _10716.direction);\n            float _10724 = max(_10723, 0.0);\n            float _10730 = _10716.attenuation * _10716.shadow;\n            vec3 _10735 = normalize(_10716.direction + _10496);\n            float _10740 = max(dot(_10562, _10735), 0.0);\n            float _10745 = max(dot(_10496, _10735), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10625.on)\n                {\n                    _10752 = _10625.f90;\n                }\n                else\n                {\n                    _10752 = 1.0;\n                }\n                int param_30 = _10660;\n                vec3 param_31 = fa_world_pos;\n                vec3 param_32 = _10562;\n                vec3 param_33 = _10496;\n                vec3 param_34 = _10602;\n                vec3 param_35 = f0;\n                float param_36 = _10752;\n                float param_37 = _10573;\n                float param_38 = _10586;\n                float param_39 = _10730;\n                vec3 area = fa_area_shade(param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39);\n                if (_10625.on)\n                {\n                    FaLayers param_40 = _10625;\n                    vec3 param_41 = area;\n                    int param_42 = _10660;\n                    vec3 param_43 = _10562;\n                    vec3 param_44 = _10496;\n                    vec3 param_45 = _10716.direction;\n                    float param_46 = _10586;\n                    float param_47 = _10730;\n                    area = fa_area_layers(param_40, param_41, param_42, param_43, param_44, param_45, param_46, param_47);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_10625.on)\n                {\n                    FaLayers param_48 = _10625;\n                    vec3 param_49 = _10602;\n                    vec3 param_50 = f0;\n                    vec3 param_51 = _10562;\n                    vec3 param_52 = _10496;\n                    vec3 param_53 = _10716.direction;\n                    vec3 param_54 = _10735;\n                    float param_55 = _10724;\n                    float param_56 = _10586;\n                    float param_57 = _10740;\n                    float param_58 = _10745;\n                    float param_59 = _10577;\n                    float param_60 = _10581;\n                    int param_61 = _10660;\n                    lit += (fa_layers_light(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60) * ((fa_light_rgb(param_61) * fa_light_tint) * _10730));\n                }\n                else\n                {\n                    float _10856 = ((_10740 * _10740) * (_10581 - 1.0)) + 1.0;\n                    int param_62 = _10660;\n                    lit += (((_10602 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10745, 5.0))) * (((_10581 / ((3.1415927410125732421875 * _10856) * _10856)) * (0.5 / max(mix((2.0 * _10724) * _10586, _10724 + _10586, _10577), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10724))) * (fa_light_rgb(param_62) * fa_light_tint)) * (_10724 * _10730));\n                }\n            }\n            if (_10690 && (!fa_light_is_area))\n            {\n                float _10924 = clamp(-_10723, 0.0, 1.0);\n                if (_10924 > 0.0)\n                {\n                    int param_63 = _10660;\n                    lit += (((_10602 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_63) * fa_light_tint)) * (((_10730 * _10924) * pow(clamp(dot(_10496, -_10716.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].y > 0.5)\n        {\n            vec3 param_64 = fa_world_pos;\n            vec3 param_65 = _10602;\n            vec3 param_66 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _10976 = fa_rt_many(param_64, param_65, param_66);\n            lit += _10976;\n        }\n        FaLayers param_67 = _10625;\n        vec3 param_68 = _10562;\n        vec3 param_69 = _10496;\n        vec3 param_70 = f0;\n        float param_71 = _10573;\n        float param_72 = _11403;\n        lit += fa_layers_ibl(param_67, param_68, param_69, param_70, param_71, param_72);\n        if (_10593 > 0.0)\n        {\n            float _11001;\n            if (_10625.on)\n            {\n                _11001 = _10625.f90;\n            }\n            else\n            {\n                _11001 = 1.0;\n            }\n            float _11009;\n            if (_10625.on)\n            {\n                _11009 = _10625.base_scale;\n            }\n            else\n            {\n                _11009 = 1.0;\n            }\n            Surface param_73 = Surface(_11398, _11399, _11400, _11401, _11402, _11403, _11404, _11405, _11406, _11407, _11408, _11409, _11410, _11411, _11412, _11413, _11414, _11415, _11416, _11417, _11418, _11419, _11420, _11421, _11422, _11423);\n            vec3 param_74 = _10562;\n            vec3 param_75 = _10496;\n            float param_76 = _10573;\n            vec3 param_77 = f0;\n            float param_78 = _11001;\n            float param_79 = _11009;\n            float param_80 = _10593;\n            float param_81 = fa_tr_blend;\n            vec3 _11033 = fa_transmitted(param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80, param_81);\n            fa_tr_blend = param_81;\n            lit += _11033;\n        }\n        result = lit;\n    }\n    vec3 _11040 = result;\n    vec3 _11041 = _11040 + _11404;\n    result = _11041;\n    vec3 param_82 = _11041;\n    vec3 param_83 = fa_world_pos;\n    result = fa_shadow_debug(param_82, param_83);\n    bool _11050 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11057;\n    if (!_11050)\n    {\n        _11057 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11057 = _11050;\n    }\n    if (_11057)\n    {\n        bool _11073;\n        if (_10475)\n        {\n            _11073 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11073 = _10475;\n        }\n        vec4 _11074;\n        if (_11073)\n        {\n            _11074 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11074 = fa_mesh_fs_params[0];\n        }\n        vec3 _11084 = fa_world_pos - _11074.xyz;\n        float _11090 = dot(_11084, fa_mesh_fs_params[9].xyz);\n        bool _11094 = fa_mesh_fs_params[9].w > 0.5;\n        float _11095;\n        if (_11094)\n        {\n            _11095 = _11090;\n        }\n        else\n        {\n            _11095 = length(_11084);\n        }\n        float _11107 = _11095 - fa_mesh_fs_params[8].x;\n        if (_11107 > 0.0)\n        {\n            float _11116 = fa_mesh_fs_params[7].w * _11107;\n            float tau = _11116 * _11116;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11132;\n                if (_11094)\n                {\n                    _11132 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11090);\n                }\n                else\n                {\n                    bool _11152;\n                    if (_10475)\n                    {\n                        _11152 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11152 = _10475;\n                    }\n                    vec4 _11153;\n                    if (_11152)\n                    {\n                        _11153 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11153 = fa_mesh_fs_params[0];\n                    }\n                    _11132 = _11153.y;\n                }\n                float _11172 = mix(_11132, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11095, 0.0, 1.0));\n                float _11176 = fa_world_pos.y - _11172;\n                float _11181 = _11172 - fa_mesh_fs_params[8].z;\n                float _11186 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11189 = _11181 <= 0.0;\n                bool _11190 = !_11189;\n                bool _11196;\n                if (_11190)\n                {\n                    _11196 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11196 = _11189;\n                }\n                float _11197;\n                if (_11196)\n                {\n                    _11197 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11197 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11181, 80.0));\n                }\n                bool _11224;\n                if (_11190)\n                {\n                    _11224 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11224 = _11189;\n                }\n                float _11225;\n                if (_11224)\n                {\n                    _11225 = fa_mesh_fs_params[8].y * _11181;\n                }\n                else\n                {\n                    _11225 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11181, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11250 = _11186 <= 0.0;\n                bool _11257;\n                if (!_11250)\n                {\n                    _11257 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11257 = _11250;\n                }\n                float _11258;\n                if (_11257)\n                {\n                    _11258 = fa_mesh_fs_params[8].y * _11186;\n                }\n                else\n                {\n                    _11258 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11186, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11285;\n                if (abs(_11176) < 0.001000000047497451305389404296875)\n                {\n                    _11285 = _11197;\n                }\n                else\n                {\n                    _11285 = (_11258 - _11225) / _11176;\n                }\n                tau += (_11107 * max(_11285, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11095 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11338 = 1.0 - fa_tr_blend;\n        result /= vec3(_11338);\n        _11399 *= _11338;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_84 = result;\n        vec3 _11355 = fa_retro_depth(param_84);\n        result = _11355;\n    }\n    fa_frag_color = vec4(result, _11399);\n}\n\n",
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
            "inst_name": "_705",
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
            "inst_name": "_2490",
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
            "inst_name": "_8476",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _738 = _574.world_pos;\n    fa_world_pos = _738;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_738, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_705",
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
            "inst_name": "_2490",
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
            "inst_name": "_8476",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _725 = _566.world_pos;\n    fa_world_pos = _725;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_725, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_705",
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
            "inst_name": "_2490",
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
            "inst_name": "_8476",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1007 = _833.world_pos;\n    fa_world_pos = _1007;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1007, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_705",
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
            "inst_name": "_2490",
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
            "inst_name": "_8476",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 14,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _621 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_621, 1.0);\n    fa_world_pos = _621;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_621 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _304;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _304 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _304 = uv;\n    }\n    return _304;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _287 = fa_linear_to_srgb(param);\n        c = _287;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _296 = fa_srgb_to_linear(param_1);\n            c = _296;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _75;\n    if (i.front_facing)\n    {\n        _75 = i.world_normal;\n    }\n    else\n    {\n        _75 = -i.world_normal;\n    }\n    vec3 _100 = normalize(i.world_tangent.xyz - (_75 * dot(_75, i.world_tangent.xyz)));\n    vec3 _128 = normalize(((_100 * m.x) + ((cross(_75, _100) * i.world_tangent.w) * m.y)) + (_75 * m.z));\n    vec3 _131;\n    if (i.front_facing)\n    {\n        _131 = _128;\n    }\n    else\n    {\n        _131 = -_128;\n    }\n    return _131;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _348 = fa_tex_fix(param_2, param_3);\n    vec4 _1063 = base_t;\n    _1063.x = _348.x;\n    _1063.y = _348.y;\n    _1063.z = _348.z;\n    base_t = _1063;\n    vec4 _364 = (_1063 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1006 = i.world_normal;\n    vec2 _1029 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _402 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_402 * 2.0) - vec3(1.0);\n        bool _409 = fa_mesh_fs_params[57].w > 0.5;\n        bool _416;\n        if (_409)\n        {\n            _416 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _416 = _409;\n        }\n        if (_416)\n        {\n            _1029 = m.xy;\n        }\n        else\n        {\n            vec3 _425 = m;\n            vec2 _427 = _425.xy * fa_mesh_fs_params[6].x;\n            vec3 _1071 = _425;\n            _1071.x = _427.x;\n            _1071.y = _427.y;\n            m = _1071;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1071;\n            _1006 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _458 = fa_tex_fix(param_12, param_13);\n    vec4 _1074 = mrt;\n    _1074.x = _458.x;\n    _1074.y = _458.y;\n    _1074.z = _458.z;\n    mrt = _1074;\n    vec4 _490 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _490.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _502 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _534 = fa_tex_fix(param_20, param_21);\n    float _1011 = fa_mesh_fs_params[20].x;\n    float _1012 = fa_mesh_fs_params[20].y;\n    float _1015 = fa_mesh_fs_params[20].z;\n    float _1014 = fa_mesh_fs_params[21].w;\n    float _1017 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1011 *= _502.y;\n            _1012 *= _502.z;\n            _1014 *= _490.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1015 *= mrt.x;\n            _1017 *= mrt.w;\n        }\n    }\n    return Surface(_364.xyz, _364.w, _1006, clamp(fa_mesh_fs_params[5].x * _458.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _458.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_502.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _534), _1011, _1012, fa_mesh_fs_params[21].xyz, _1014, _1015, fa_mesh_fs_params[20].w, _1017, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _1029);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _160;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _160 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _160 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_160, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _188 = fa_dither_noise();\n        bool _191;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _191 = _188 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _191 = _188 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_191)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _877 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _877 = -_877;\n    }\n    vec2 param = fa_uv;\n    vec2 _704 = fa_retro_uv(param);\n    bool _711 = fa_mesh_fs_params[65].x > 0.0;\n    bool _719;\n    if (_711)\n    {\n        _719 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _719 = _711;\n    }\n    vec4 _720;\n    if (_719)\n    {\n        _720 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _720 = fa_mesh_fs_params[0];\n    }\n    vec3 _733 = normalize(_720.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _877, fa_world_tangent, _704, fa_vertex_color, _733, gl_FrontFacing);\n    Surface _738 = fa_standard_surface(param_1);\n    vec3 _901 = _738.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _877, fa_world_tangent, _704, fa_vertex_color, _733, gl_FrontFacing);\n    Surface param_3 = _738;\n    surface(param_2, param_3);\n    _901 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _748 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _754 = normalize(_901);\n    vec3 _769 = normalize(vec3(dot(fa_pre_r0, _754), dot(fa_pre_r1, _754), dot(fa_pre_r2, _754)));\n    float _781 = _769.z;\n    vec2 e = _769.xy / vec2((abs(_769.x) + abs(_769.y)) + abs(_781));\n    if (_781 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _824 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _831;\n    if (_824)\n    {\n        _831 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _831 = _824;\n    }\n    if (_831)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1093 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1093, 1.0);\n    fa_world_pos = _1093;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1093 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1155 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1155, 1.0);\n    fa_world_pos = _1155;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1155 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1592 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1592, 1.0);\n    fa_world_pos = _1592;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1592 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_154",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_227",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _313 = _264.world_pos;\n    fa_world_pos = _313;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_313, 1.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _193 = fa_linear_to_srgb(param);\n        c = _193;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _202 = fa_srgb_to_linear(param_1);\n            c = _202;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _59;\n    if (i.front_facing)\n    {\n        _59 = i.world_normal;\n    }\n    else\n    {\n        _59 = -i.world_normal;\n    }\n    vec3 _84 = normalize(i.world_tangent.xyz - (_59 * dot(_59, i.world_tangent.xyz)));\n    vec3 _112 = normalize(((_84 * m.x) + ((cross(_59, _84) * i.world_tangent.w) * m.y)) + (_59 * m.z));\n    vec3 _115;\n    if (i.front_facing)\n    {\n        _115 = _112;\n    }\n    else\n    {\n        _115 = -_112;\n    }\n    return _115;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _244 = fa_tex_fix(param_2, param_3);\n    vec4 _839 = base_t;\n    _839.x = _244.x;\n    _839.y = _244.y;\n    _839.z = _244.z;\n    base_t = _839;\n    vec4 _260 = (_839 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _788 = i.world_normal;\n    vec2 _811 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _299 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_299 * 2.0) - vec3(1.0);\n        bool _306 = fa_mesh_fs_params[57].w > 0.5;\n        bool _313;\n        if (_306)\n        {\n            _313 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _313 = _306;\n        }\n        if (_313)\n        {\n            _811 = m.xy;\n        }\n        else\n        {\n            vec3 _322 = m;\n            vec2 _324 = _322.xy * fa_mesh_fs_params[6].x;\n            vec3 _847 = _322;\n            _847.x = _324.x;\n            _847.y = _324.y;\n            m = _847;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _847;\n            _788 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _355 = fa_tex_fix(param_12, param_13);\n    vec4 _850 = mrt;\n    _850.x = _355.x;\n    _850.y = _355.y;\n    _850.z = _355.z;\n    mrt = _850;\n    vec4 _387 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _387.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _399 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _431 = fa_tex_fix(param_20, param_21);\n    float _793 = fa_mesh_fs_params[20].x;\n    float _794 = fa_mesh_fs_params[20].y;\n    float _797 = fa_mesh_fs_params[20].z;\n    float _796 = fa_mesh_fs_params[21].w;\n    float _799 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _793 *= _399.y;\n            _794 *= _399.z;\n            _796 *= _387.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _797 *= mrt.x;\n            _799 *= mrt.w;\n        }\n    }\n    return Surface(_260.xyz, _260.w, _788, clamp(fa_mesh_fs_params[5].x * _355.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _355.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_399.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _431), _793, _794, fa_mesh_fs_params[21].xyz, _796, _797, fa_mesh_fs_params[20].w, _799, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _811);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _659 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _659 = -_659;\n    }\n    bool _598 = fa_mesh_fs_params[65].x > 0.0;\n    bool _608;\n    if (_598)\n    {\n        _608 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _608 = _598;\n    }\n    vec4 _609;\n    if (_608)\n    {\n        _609 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _609 = fa_mesh_fs_params[0];\n    }\n    vec3 _622 = normalize(_609.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _659, fa_world_tangent, fa_uv, fa_vertex_color, _622, gl_FrontFacing);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _659, fa_world_tangent, fa_uv, fa_vertex_color, _622, gl_FrontFacing);\n    Surface param_2 = fa_standard_surface(param);\n    surface(param_1, param_2);\n    if (param_2.alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "inst_name": "_162",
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
            "inst_name": "_228",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(fa_skin[0].y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    vec4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexID >= _290)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        vec4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexID) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _424 = tangent;\n    vec3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            vec4 _456 = tangent;\n            vec4 _458 = tangent;\n            vec4 _463 = tangent;\n            vec3 _465 = _463.xyz * inversesqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _625 = _580.world_pos;\n    fa_world_pos = _625;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_625, 1.0);\n}\n\n",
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
            "inst_name": "_192",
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
            "inst_name": "_257",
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
            "inst_name": "_228",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _282 = int(fa_skin[1].x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = uintBitsToFloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            vec4 _415 = vec4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _543;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _611 = _566.world_pos;\n    fa_world_pos = _611;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_611, 1.0);\n}\n\n",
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
            "inst_name": "_181",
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
            "inst_name": "_268",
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
            "inst_name": "_228",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _308 = int(fa_skin[1].x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = uintBitsToFloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            vec4 _441 = vec4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(fa_skin[0].y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    vec4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexID >= _549)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        vec4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexID) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _683 = tangent;\n    vec3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            vec4 _715 = tangent;\n            vec4 _717 = tangent;\n            vec4 _722 = tangent;\n            vec3 _724 = _722.xyz * inversesqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _810 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _810;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _894 = _849.world_pos;\n    fa_world_pos = _894;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_894, 1.0);\n}\n\n",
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
            "inst_name": "_207",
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
            "inst_name": "_294",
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
            "inst_name": "_228",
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
            "slot": 5,
            "stage": "fragment",
            "size": 16,
            "struct_name": "fa_material",
            "inst_name": "_638",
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
              "slot": 6,
              "stage": "fragment",
              "name": "mask",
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
            "slot": 2,
            "stage": "fragment",
            "name": "mask_smp",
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
            "name": "mask_mask_smp",
            "view_name": "mask",
            "sampler_name": "mask_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "mask_mask_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
