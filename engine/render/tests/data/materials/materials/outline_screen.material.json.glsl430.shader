{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
  "slang": "glsl430",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [
    "outlineMask"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nlayout(binding = 0) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _146 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_146 >> 16) & 255), float((_146 >> 8) & 255), float(_146 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _195 = cross(model[1].xyz, model[2].xyz);\n    float _199 = (dot(model[0].xyz, _195) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_195 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _199, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _199), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _293 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _297 = length(v.world_normal);\n    if ((_293 <= 0.0) || (_297 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _323 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_297), 0.0);\n    vec2 _335 = (_323.xy * clip.w) - (clip.xy * _323.w);\n    float _340 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _335.x = _335.x * _340;\n    float _348 = length(_335);\n    if (_348 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _362 = ((_335 / vec2(_348)) * _293) * 2.0;\n        _362.x = _362.x / _340;\n        float _370 = clip.w;\n        vec4 _372 = clip;\n        vec2 _374 = _372.xy + (_362 * _370);\n        clip.x = _374.x;\n        clip.y = _374.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _73 = fa_mesh_vs_params[11].x > 0.0;\n    bool _80;\n    if (_73)\n    {\n        _80 = p.w > 0.0;\n    }\n    else\n    {\n        _80 = _73;\n    }\n    if (_80)\n    {\n        vec2 _94 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _95 = p;\n        float _98 = p.w;\n        float _109 = p.w;\n        vec2 _110 = (floor(((_95.xy / vec2(_98)) * _94) + vec2(0.5)) / _94) * _109;\n        p.x = _110.x;\n        p.y = _110.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _122;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _122 = uv * p.w;\n    }\n    else\n    {\n        _122 = uv;\n    }\n    return _122;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _395 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _559 = _395.world_pos;\n    fa_world_pos = _559;\n    fa_world_normal = _395.world_normal;\n    fa_world_tangent = _395.world_tangent;\n    fa_vertex_color = _395.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_559, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _395;\n        vec4 param_7 = clip;\n        vec3 param_8 = _559;\n        vec4 _437 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _437;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _448 = fa_retro_snap(param_9);\n    clip = _448;\n    vec2 param_10 = _395.uv;\n    vec4 param_11 = _448;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6552[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9782;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9782 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9782 = uv;\n    }\n    return _9782;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1837 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1844;\n    if (!_1837)\n    {\n        _1844 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1844 = _1837;\n    }\n    bool _1852;\n    if (!_1844)\n    {\n        _1852 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1852 = _1844;\n    }\n    bool _1859;\n    if (!_1852)\n    {\n        _1859 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1859 = _1852;\n    }\n    bool _1866;\n    if (!_1859)\n    {\n        _1866 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1866 = _1859;\n    }\n    if (_1866)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1876 = vec4(world_pos, 1.0);\n    float _1882 = dot(fa_mesh_fs_params[16], _1876);\n    if (!(_1882 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1904 = vec2(dot(fa_mesh_fs_params[14], _1876), dot(fa_mesh_fs_params[15], _1876)) / vec2(_1882);\n    int _1908 = int(fa_mesh_fs_params[18].x);\n    int _1912 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1912) + clamp(int(floor(((_1904.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1912 - 1)) * _1908)) + clamp(int(floor(((_1904.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1908 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1988 = fa_cluster_texel(param);\n    return ivec2(int(_1988.x), int(_1988.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _8501 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _8504 = fwidth(_8501);\n    bool _8507 = fa_mesh_fs_params[25].y > 0.5;\n    bool _8514;\n    if (!_8507)\n    {\n        _8514 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _8514 = _8507;\n    }\n    if (_8514)\n    {\n        fa_rt_slope = min(1.5 * _8504, 0.100000001490116119384765625 * _8501);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _8529 = fa_cluster_lookup(param);\n    fa_cl_slot = _8529.x;\n    fa_cl_local = _8529.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9766 = fa_linear_to_srgb(param);\n        c = _9766;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9774 = fa_srgb_to_linear(param_1);\n            c = _9774;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _659;\n    if (i.front_facing)\n    {\n        _659 = i.world_normal;\n    }\n    else\n    {\n        _659 = -i.world_normal;\n    }\n    vec3 _683 = normalize(i.world_tangent.xyz - (_659 * dot(_659, i.world_tangent.xyz)));\n    vec3 _710 = normalize(((_683 * m.x) + ((cross(_659, _683) * i.world_tangent.w) * m.y)) + (_659 * m.z));\n    vec3 _713;\n    if (i.front_facing)\n    {\n        _713 = _710;\n    }\n    else\n    {\n        _713 = -_710;\n    }\n    return _713;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9928 = fa_tex_fix(param_2, param_3);\n    vec4 _13466 = base_t;\n    _13466.x = _9928.x;\n    _13466.y = _9928.y;\n    _13466.z = _9928.z;\n    base_t = _13466;\n    vec4 _9942 = (_13466 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _13139 = i.world_normal;\n    vec2 _13162 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9977 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9977 * 2.0) - vec3(1.0);\n        bool _9984 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9991;\n        if (_9984)\n        {\n            _9991 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9991 = _9984;\n        }\n        if (_9991)\n        {\n            _13162 = m.xy;\n        }\n        else\n        {\n            vec3 _10000 = m;\n            vec2 _10002 = _10000.xy * fa_mesh_fs_params[6].x;\n            vec3 _13474 = _10000;\n            _13474.x = _10002.x;\n            _13474.y = _10002.y;\n            m = _13474;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _13474;\n            _13139 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _10032 = fa_tex_fix(param_12, param_13);\n    vec4 _13477 = mrt;\n    _13477.x = _10032.x;\n    _13477.y = _10032.y;\n    _13477.z = _10032.z;\n    mrt = _13477;\n    vec4 _10062 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _10062.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _10073 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _10105 = fa_tex_fix(param_20, param_21);\n    float _13144 = fa_mesh_fs_params[20].x;\n    float _13145 = fa_mesh_fs_params[20].y;\n    float _13148 = fa_mesh_fs_params[20].z;\n    float _13147 = fa_mesh_fs_params[21].w;\n    float _13150 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _13144 *= _10073.y;\n            _13145 *= _10073.z;\n            _13147 *= _10062.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _13148 *= mrt.x;\n            _13150 *= mrt.w;\n        }\n    }\n    return Surface(_9942.xyz, _9942.w, _13139, clamp(fa_mesh_fs_params[5].x * _10032.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _10032.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_10073.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _10105), _13144, _13145, fa_mesh_fs_params[21].xyz, _13147, _13148, fa_mesh_fs_params[20].w, _13150, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _13162);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2068 = rect.zw - rect.xy;\n    vec2 _2072 = _2068 * atlas;\n    vec2 _2076 = ddx * _2072;\n    vec2 _2080 = ddy * _2072;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2068), clamp(0.5 * log2(max(max(dot(_2076, _2076), dot(_2080, _2080)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2113 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2120;\n    if (!_2113)\n    {\n        _2120 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2120 = _2113;\n    }\n    if (_2120)\n    {\n        return;\n    }\n    vec3 _2126 = dFdx(world_pos);\n    vec3 _2129 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2133 = fa_cluster_texel(param);\n    int _2137 = int(_2133.w);\n    if (_2137 < 1)\n    {\n        return;\n    }\n    int _2147 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2147;\n    vec4 _2151 = fa_light_texel(param_1);\n    vec2 _2154 = _2151.yz;\n    int _2158 = int(_2151.w);\n    int param_2 = _2147 + 1;\n    vec4 _2163 = fa_light_texel(param_2);\n    float _2164 = _2163.x;\n    int _2170 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2174 = int(_2133.z);\n    vec3 _2439;\n    for (int k = 0; k < _2137; k++)\n    {\n        int _2187 = _2174 + k;\n        int param_3 = _2158 + (_2187 >> 2);\n        int _2204 = (_2147 + 2) + (int(fa_light_texel(param_3)[_2187 & 3]) * 7);\n        int param_4 = _2204 + 6;\n        vec4 _2209 = fa_light_texel(param_4);\n        if (((int(_2209.w + 0.5) >> _2170) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2204;\n        vec4 _2224 = fa_light_texel(param_5);\n        int param_6 = _2204 + 1;\n        vec4 _2229 = fa_light_texel(param_6);\n        int param_7 = _2204 + 2;\n        vec4 _2234 = fa_light_texel(param_7);\n        vec3 _2237 = _2224.xyz;\n        float _2242 = dot(_2237, world_pos) + _2224.w;\n        vec3 _2244 = _2229.xyz;\n        float _2249 = dot(_2244, world_pos) + _2229.w;\n        vec3 _2251 = _2234.xyz;\n        float _2256 = dot(_2251, world_pos) + _2234.w;\n        bool _2261 = abs(_2242) > 0.5;\n        bool _2269;\n        if (!_2261)\n        {\n            _2269 = abs(_2249) > 0.5;\n        }\n        else\n        {\n            _2269 = _2261;\n        }\n        bool _2277;\n        if (!_2269)\n        {\n            _2277 = abs(_2256) > 0.5;\n        }\n        else\n        {\n            _2277 = _2269;\n        }\n        if (_2277)\n        {\n            continue;\n        }\n        float _2292 = clamp(dot(geo_normal, normalize(_2251)) * _2209.z, 0.0, 1.0);\n        if (_2292 <= 0.0)\n        {\n            continue;\n        }\n        float _2312 = (clamp((0.5 - abs(_2256)) * 10.0, 0.0, 1.0) * _2292) * _2209.x;\n        vec2 _2320 = vec2(_2242 + 0.5, 0.5 - _2249);\n        vec2 _2330 = vec2(dot(_2237, _2126), dot(_2244, _2126));\n        vec2 _2340 = vec2(dot(_2237, _2129), dot(_2244, _2129));\n        int param_8 = _2204 + 5;\n        vec4 _2345 = fa_light_texel(param_8);\n        int param_9 = _2204 + 3;\n        vec4 _2350 = fa_light_texel(param_9);\n        int param_10 = _2204 + 4;\n        vec4 _2355 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2345.xyz;\n        bool _2365 = _2350.z > _2350.x;\n        if (_2365)\n        {\n            vec4 param_11 = _2350;\n            vec2 param_12 = _2320;\n            vec2 param_13 = _2154;\n            vec2 param_14 = _2330;\n            vec2 param_15 = _2340;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2164 > 0.5) && (_2164 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2391 = fa_dc_to_linear(param_16);\n                vec4 _13240 = tx;\n                _13240.x = _2391.x;\n                _13240.y = _2391.y;\n                _13240.z = _2391.z;\n                tx = _13240;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2312 * tex_a) * _2345.w, 0.0, 1.0)));\n        if (_2355.z > _2355.x)\n        {\n            vec4 param_17 = _2355;\n            vec2 param_18 = _2320;\n            vec2 param_19 = _2154;\n            vec2 param_20 = _2330;\n            vec2 param_21 = _2340;\n            vec4 _2435 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2164 > 1.5)\n            {\n                vec3 param_22 = _2435.xyz;\n                vec3 _2445 = fa_dc_to_srgb(param_22);\n                _2439 = _2445;\n            }\n            else\n            {\n                _2439 = _2435.xyz;\n            }\n            vec3 _2454 = (_2439 * 2.0) - vec3(1.0);\n            vec2 _2459 = _2454.xy * _2209.y;\n            vec3 _2481 = (normalize(_2237) * _2459.x) + (normalize(_2244) * _2459.y);\n            vec3 _2484 = normalize(normal);\n            normal = normalize(mix(_2484, normalize((_2484 * max(_2454.z, 0.0500000007450580596923828125)) + (_2481 - (_2484 * dot(_2484, _2481)))), vec3(clamp(_2312 * (_2365 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _10434 = ix < org.x;\n    bool _10443;\n    if (!_10434)\n    {\n        _10443 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _10443 = _10434;\n    }\n    bool _10451;\n    if (!_10443)\n    {\n        _10451 = iz < org.y;\n    }\n    else\n    {\n        _10451 = _10443;\n    }\n    bool _10460;\n    if (!_10451)\n    {\n        _10460 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _10460 = _10451;\n    }\n    if (_10460)\n    {\n        return 0.0;\n    }\n    int _10470 = ((ix & 31) * 32) + (iz & 31);\n    int _10475 = base + (_10470 >> 2);\n    vec4 _10486 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_10475 & 1023, _10475 >> 10), 0);\n    int _10489 = _10470 & 3;\n    float _10493;\n    if (_10489 == 0)\n    {\n        _10493 = _10486.x;\n    }\n    else\n    {\n        float _10501;\n        if (_10489 == 1)\n        {\n            _10501 = _10486.y;\n        }\n        else\n        {\n            float _10509;\n            if (_10489 == 2)\n            {\n                _10509 = _10486.z;\n            }\n            else\n            {\n                _10509 = _10486.w;\n            }\n            _10501 = _10509;\n        }\n        _10493 = _10501;\n    }\n    return float(y < (_10493 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _10539 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _10544 = _10539.xz - vec2(0.5);\n    vec2 _10547 = floor(_10544);\n    vec2 _10551 = _10544 - _10547;\n    int _10555 = int(_10547.x);\n    int _10559 = int(_10547.y);\n    int _10563 = int(fa_mesh_fs_params[62].x);\n    ivec2 _10571 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _10555;\n    int param_1 = _10559;\n    float _10579 = _10539.y;\n    float param_2 = _10579;\n    int param_3 = _10563;\n    ivec2 param_4 = _10571;\n    int _10587 = _10555 + 1;\n    int param_5 = _10587;\n    int param_6 = _10559;\n    float param_7 = _10579;\n    int param_8 = _10563;\n    ivec2 param_9 = _10571;\n    int _10601 = _10559 + 1;\n    int param_10 = _10555;\n    int param_11 = _10601;\n    float param_12 = _10579;\n    int param_13 = _10563;\n    ivec2 param_14 = _10571;\n    int param_15 = _10587;\n    int param_16 = _10601;\n    float param_17 = _10579;\n    int param_18 = _10563;\n    ivec2 param_19 = _10571;\n    float _10631 = _10551.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _10631), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _10631), _10551.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _10221 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _10231 = _10221 + vec3(dot(_10221, _10221.yzx + vec3(33.3300018310546875)));\n    return fract((_10231.x + _10231.y) * _10231.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _10245 = floor(p);\n    vec2 _10248 = fract(p);\n    vec2 _10256 = (_10248 * _10248) * (vec2(3.0) - (_10248 * 2.0));\n    vec2 _10261 = mod(_10245, vec2(period));\n    vec2 _10268 = mod(_10245 + vec2(1.0), vec2(period));\n    vec2 param = _10261;\n    vec2 param_1 = vec2(_10268.x, _10261.y);\n    float _10280 = _10256.x;\n    vec2 param_2 = vec2(_10261.x, _10268.y);\n    vec2 param_3 = _10268;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _10280), mix(fa_hash21(param_2), fa_hash21(param_3), _10280), _10256.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _10323 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_10323 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _10331 = xz * 3.0;\n    vec2 _10337 = mod(floor(_10331), vec2(3840.0));\n    vec2 param = _10337 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _10355 = fract(_10331) - vec2(0.5);\n    vec2 param_1 = _10337 + vec2(3.0);\n    vec2 param_2 = _10337 + vec2(29.0);\n    vec2 _10373 = _10355 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _10337 + vec2(17.0);\n    float _10385 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _10388 = length(_10373);\n    float _10393 = _10388 - (_10385 * 0.3499999940395355224609375);\n    return (_10373 / vec2(max(_10388, 9.9999997473787516355514526367188e-05))) * ((sin(_10393 * 70.0) * (((1.0 - _10385) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_10393)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_10355.x), abs(_10355.y))))) * _10323);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _10647 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _10647;\n    float _10651 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _10651;\n    float _10655 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _10655;\n    if (((_10647 <= 0.0) && (_10651 <= 0.0)) && (_10655 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _10673 = 1.0 - fa_shelter(param);\n    float _10675 = wet;\n    float _10676 = _10675 * _10673;\n    wet = _10676;\n    float _10678 = snow;\n    float _10679 = _10678 * _10673;\n    snow = _10679;\n    float _10681 = pud;\n    float _10682 = _10681 * _10673;\n    pud = _10682;\n    if (((_10676 <= 0.0) && (_10679 <= 0.0)) && (_10682 <= 0.0))\n    {\n        return;\n    }\n    vec3 _10697 = s.normal;\n    float _10701 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_10697).y);\n    float _10704 = s.metallic;\n    float _10706 = 1.0 - clamp(_10704, 0.0, 1.0);\n    float _10710 = 1.0 - _10701;\n    float _10711 = wet * _10710;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _10711) * _10706));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _10711);\n    float _10734 = (0.300000011920928955078125 * _10711) * _10706;\n    if (_10734 > s.clearcoat)\n    {\n        s.clearcoat = _10734;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _10747;\n    if (pud > 0.0)\n    {\n        _10747 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _10747 = 0.0;\n    }\n    if (_10747 > 0.0)\n    {\n        vec2 _10765 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10765 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10765 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10798 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _10747) * _10710;\n        if (_10798 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10798));\n            float _10813 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10813 > 0.0)\n            {\n                vec2 param_5 = _10765;\n                float param_6 = _10813;\n                float param_7 = fa_footprint;\n                vec2 _10825 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10825.x, 0.0, _10825.y) * _10798);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10798));\n            s.metallic *= (1.0 - _10798);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10798);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10798);\n            s.clearcoat = max(s.clearcoat, _10798);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_10701 * 0.949999988079071044921875));\n    s.metallic *= _10710;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _10701);\n    s.clearcoat *= _10710;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6477 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6485 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6488 = int(_6477);\n    int _6491 = int(_6485);\n    float _6501 = _6485 - float(_6491);\n    int _6556 = (_6488 * 9) + _6491;\n    int _6576 = ((_6488 + 1) * 9) + _6491;\n    return mix(mix(_6552[_6556], _6552[_6556 + 1], _6501), mix(_6552[_6576], _6552[_6576 + 1], _6501), _6477 - float(_6488));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _13048 = false;\n    float _13049 = 1.0;\n    float _13050 = 1.0;\n    float _13051 = 1.0;\n    float _13052 = 0.0;\n    float _13053 = 0.0;\n    float _13054 = 0.0;\n    float _13055 = 0.0;\n    float _13057 = 1.0;\n    bool _13058 = false;\n    vec3 _13059 = vec3(0.0);\n    float _13060 = 1.0;\n    float _13061 = 1.0;\n    float _13062 = 1.0;\n    float _13063 = 0.0;\n    float _13064 = 0.0;\n    vec3 _13065 = vec3(1.0, 0.0, 0.0);\n    vec3 _13066 = vec3(0.0, 0.0, 1.0);\n    float _13067 = 1.0;\n    float _13068 = 1.0;\n    bool _13069 = false;\n    float _13070 = 0.0;\n    vec3 _13071 = vec3(1.0, 0.0, 0.0);\n    float _13072 = 0.0;\n    float _13073 = 0.0;\n    vec3 _13074 = vec3(1.0);\n    float _13075 = 0.0;\n    float _6635 = clamp(s.specular, 0.0, 1.0);\n    float _6639 = clamp(s.ior, 1.0, 3.0);\n    bool _6644 = (_6635 != 1.0) || (_6639 != 1.5);\n    bool _6652;\n    if (!_6644)\n    {\n        _6652 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6652 = _6644;\n    }\n    if (_6652)\n    {\n        float _6660 = (_6639 - 1.0) / (_6639 + 1.0);\n        f0 = mix(min(vec3(_6660 * _6660) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6635, s.albedo, vec3(metallic));\n        _13049 = mix(_6635, 1.0, metallic);\n        _13048 = true;\n    }\n    float _6687 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6687 > 0.0)\n    {\n        float _6695 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _13052 = _6687;\n        _13053 = _6695;\n        float _6702 = _6695 * _6695;\n        _13054 = _6702;\n        _13055 = _6702 * _6702;\n        float _6714 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _13057 = _6714;\n        _13050 = 1.0 - (_6687 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6714, 0.0, 1.0), 5.0))));\n        _13048 = true;\n    }\n    vec3 _6733 = max(s.sheen_color, vec3(0.0));\n    float _6742 = max(_6733.x, max(_6733.y, _6733.z));\n    if (_6742 > 0.0)\n    {\n        float _6750 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _13058 = true;\n        _13059 = _6733;\n        _13060 = _6750;\n        _13061 = _6750 * _6750;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6750;\n        float _6767 = fa_sheen_albedo(param, param_1);\n        _13063 = _6767;\n        _13062 = 1.0 - min(_6742 * _6767, 1.0);\n        _13048 = true;\n    }\n    _13051 = _13050 * _13062;\n    float _6786 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6786 != 0.0)\n    {\n        vec3 _6801 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6801;\n        if (dot(_6801, _6801) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6813 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6813.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6813.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6813.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6817 = t;\n        vec3 _6818 = normalize(_6817);\n        t = _6818;\n        vec3 _6843 = normalize((_6818 * cos(s.anisotropy_rotation)) + ((cross(n, _6818) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _13065 = _6843;\n        _13066 = cross(n, _6843);\n        float _6853 = roughness * roughness;\n        float _6859 = mix(_6853, 1.0, _6786 * _6786);\n        bool _6861 = _6786 > 0.0;\n        _13067 = _6861 ? _6859 : _6853;\n        _13068 = _6861 ? _6853 : _6859;\n        _13064 = _6786;\n        _13048 = true;\n    }\n    float _6878 = clamp(s.hair, 0.0, 1.0);\n    if (_6878 > 0.0)\n    {\n        vec3 _6893 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6893;\n        if (dot(_6893, _6893) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6904 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6904.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6904.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6904.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6908 = t_1;\n        vec3 _6909 = normalize(_6908);\n        t_1 = _6909;\n        vec3 _6918 = cross(n, _6909) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _13071 = normalize((t_1 * s.hair_flow.x) + (_6918 * s.hair_flow.y));\n        }\n        else\n        {\n            _13071 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6918 * sin(s.anisotropy_rotation)));\n        }\n        _13069 = true;\n        _13070 = _6878;\n        _13072 = clamp(s.hair_shift, -1.0, 1.0);\n        _13073 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _13074 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _13075 = clamp(s.hair_wrap, 0.0, 1.0) * _6878;\n        _13048 = true;\n    }\n    return FaLayers(_13048, _13049, _13050, _13051, _13052, _13053, _13054, _13055, i.world_normal, _13057, _13058, _13059, _13060, _13061, _13062, _13063, _13064, _13065, _13066, _13067, _13068, _13069, _13070, _13071, _13072, _13073, _13074, _13075);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5637 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5637;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6289 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6294 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6289 > 0.0005000000237487256526947021484375)\n    {\n        if (_6294)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6289;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6289;\n        }\n    }\n    bool _6344 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6344)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6375 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6375)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6294 || _6344) || _6375)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5657 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5660 = _5657.x;\n    float _5662 = _5657.z;\n    vec2 e = vec2(_5660, _5662);\n    if (_5657.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5662)) * ((_5660 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5660)) * ((_5662 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10913 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10918 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10923 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10928 = fa_light_texel(param_3);\n    bool _10931 = _10928.z < 0.5;\n    bool _10939;\n    if (!_10931)\n    {\n        _10939 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10939 = _10931;\n    }\n    if (_10939)\n    {\n        return vec3(0.0);\n    }\n    float _10946 = max(_10913.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10949 = _10918.xyz;\n    vec3 _10953 = _10913.xyz;\n    vec3 _10957 = (fa_world_pos - _10953) / vec3(_10946);\n    vec3 _10966 = min(_10957 + vec3(0.5), (_10949 - vec3(0.5)) - _10957);\n    float _10975 = min(_10966.x, min(_10966.y, _10966.z));\n    if (!(_10975 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10990 = _10949 - vec3(1.0);\n    vec3 _10991 = clamp(_10957, vec3(0.0), _10990);\n    vec3 _10999 = min(floor(_10991), max(_10949 - vec3(2.0), vec3(0.0)));\n    vec3 _11003 = _10991 - _10999;\n    vec3 _11014 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10946));\n    int _11019 = int(_10923.y + 0.5);\n    float _11024 = 0.3257350027561187744140625 * n.y;\n    float _11028 = 0.3257350027561187744140625 * n.z;\n    float _11032 = 0.3257350027561187744140625 * n.x;\n    float _11039 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _11046 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _11055 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _11062 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _11075 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _11082 = 8 + int(_10928.w);\n    float _11109;\n    float _11122;\n    float _11136;\n    for (int k = 0; k < _11082; k++)\n    {\n        float _11095 = float(k & 1);\n        float _11099 = float((k >> 1) & 1);\n        float _11103 = float((k >> 2) & 1);\n        if (_11095 > 0.5)\n        {\n            _11109 = _11003.x;\n        }\n        else\n        {\n            _11109 = 1.0 - _11003.x;\n        }\n        if (_11099 > 0.5)\n        {\n            _11122 = _11003.y;\n        }\n        else\n        {\n            _11122 = 1.0 - _11003.y;\n        }\n        if (_11103 > 0.5)\n        {\n            _11136 = _11003.z;\n        }\n        else\n        {\n            _11136 = 1.0 - _11003.z;\n        }\n        float _11146 = (_11109 * _11122) * _11136;\n        if (!(_11146 > 0.0))\n        {\n            continue;\n        }\n        vec3 _11159 = min(_10999 + vec3(_11095, _11099, _11103), _10990);\n        int _11179 = int(((_10923.x + _11159.x) + (_10918.x * (_11159.y + (_10918.y * _11159.z)))) + 0.5);\n        vec2 _11193 = vec2(float(_11179 % _11019) * 10.0, 1024.0 + (float(_11179 / _11019) * 11.0));\n        vec2 param_4 = _11193 + vec2(9.5, 10.5);\n        vec4 _11201 = fa_gi_fetch(param_4);\n        bool _11204 = _11201.y < 0.5;\n        bool _11213;\n        if (!_11204)\n        {\n            _11213 = _11201.x > _10928.y;\n        }\n        else\n        {\n            _11213 = _11204;\n        }\n        if (_11213)\n        {\n            continue;\n        }\n        vec3 _11225 = _11014 - (_10953 + (_11159 * _10946));\n        float _11228 = length(_11225);\n        vec3 _11234 = _11225 / vec3(max(_11228, 9.9999997473787516355514526367188e-05));\n        float _11244 = max(9.9999997473787516355514526367188e-05, (dot(-_11234, n) + 1.0) * 0.5);\n        float w = _11146 * (_11244 * _11244);\n        vec3 param_5 = _11234;\n        vec2 param_6 = (_11193 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _11263 = fa_gi_fetch(param_6);\n        float _11270 = _11228 / max(_10923.z, 9.9999997473787516355514526367188e-05);\n        float _11273 = _11263.x;\n        if (_11270 > _11273)\n        {\n            float _11286 = max(_11263.y - (_11273 * _11273), 0.0);\n            float _11291 = _11270 - _11273;\n            float _11300 = _11286 / max(_11286 + (_11291 * _11291), 9.9999999600419720025001879548654e-13);\n            w *= ((_11300 * _11300) * _11300);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _11193 + vec2(0.5, 10.5);\n        vec2 param_8 = _11193 + vec2(1.5, 10.5);\n        vec2 param_9 = _11193 + vec2(2.5, 10.5);\n        vec2 param_10 = _11193 + vec2(3.5, 10.5);\n        vec2 param_11 = _11193 + vec2(4.5, 10.5);\n        vec2 param_12 = _11193 + vec2(5.5, 10.5);\n        vec2 param_13 = _11193 + vec2(6.5, 10.5);\n        vec2 param_14 = _11193 + vec2(7.5, 10.5);\n        vec2 param_15 = _11193 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _11024)) + (fa_gi_fetch(param_9).xyz * _11028)) + (fa_gi_fetch(param_10).xyz * _11032)) + (fa_gi_fetch(param_11).xyz * _11039)) + (fa_gi_fetch(param_12).xyz * _11046)) + (fa_gi_fetch(param_13).xyz * _11055)) + (fa_gi_fetch(param_14).xyz * _11062)) + (fa_gi_fetch(param_15).xyz * _11075)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10975 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _11424;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _11424 = _10928.x;\n    }\n    else\n    {\n        _11424 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10923.w * _11424);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _11445 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11453;\n    if (_11445)\n    {\n        _11453 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11453 = _11445;\n    }\n    vec4 _11454;\n    if (_11453)\n    {\n        _11454 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11454 = fa_mesh_fs_params[0];\n    }\n    vec3 _11466 = normalize(_11454.xyz - fa_world_pos);\n    int _11471 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _11476 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _11476) && (k < 8); k++)\n    {\n        int param = _11471 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _11466;\n        vec3 _11501 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _11506 = param_3 * left;\n        acc += (_11501 * _11506);\n        left -= _11506;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _11535 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _11535;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _11576 = vec4(fa_world_pos, 1.0);\n        vec2 _11595 = vec2(dot(fa_mesh_fs_params[26], _11576), dot(fa_mesh_fs_params[27], _11576)) / vec2(max(dot(fa_mesh_fs_params[28], _11576), 9.9999997473787516355514526367188e-05));\n        float _11604;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _11604 = (_11595.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _11604 = 0.5 - (_11595.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_11595.x * 0.5) + 0.5, _11604) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (fa_mesh_fs_params[53].y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) != 0;\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    int param = li;\n    if (!fa_light_reaches(param))\n    {\n        return 0.0;\n    }\n    float _8472;\n    if (fa_lm.z > 0.5)\n    {\n        _8472 = 0.0;\n    }\n    else\n    {\n        _8472 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _8482 = _8472 < 1.0;\n    bool _8488;\n    if (_8482)\n    {\n        int param_1 = li;\n        _8488 = fa_light_baked(param_1);\n    }\n    else\n    {\n        _8488 = _8482;\n    }\n    return _8488 ? _8472 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _8743 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _8749;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _8749 = normalize(_8743);\n    }\n    else\n    {\n        _8749 = normalize(_8743 - world_pos);\n    }\n    vec3 _8764;\n    if (dot(gn, _8749) < 0.0)\n    {\n        _8764 = -gn;\n    }\n    else\n    {\n        _8764 = gn;\n    }\n    return _8764;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1064 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1077 = (c - (ru * hx)) - p;\n        vec3 _1083 = ru * (2.0 * hx);\n        float _1089 = max(dot(_1083, _1083), 9.9999999392252902907785028219223e-09);\n        float _1093 = dot(_1077, _1083);\n        float t = clamp((-_1093) / _1089, 0.0, 1.0);\n        if (_1064)\n        {\n            float _1108 = dot(r, _1083);\n            float _1114 = _1089 - (_1108 * _1108);\n            if (abs(_1114) > (9.9999997473787516355514526367188e-06 * _1089))\n            {\n                t = clamp(((dot(r, _1077) * _1108) - _1093) / _1114, 0.0, 1.0);\n            }\n        }\n        return (p + _1077) + (_1083 * t);\n    }\n    vec3 q = p;\n    float _1146 = dot(r, axis);\n    bool _1154;\n    if (_1064)\n    {\n        _1154 = abs(_1146) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1154 = _1064;\n    }\n    if (_1154)\n    {\n        float _1164 = dot(c - p, axis) / _1146;\n        if (_1164 > 0.0)\n        {\n            q = p + (r * _1164);\n        }\n    }\n    vec3 _1177 = q - c;\n    vec2 xy = vec2(dot(_1177, ru), dot(_1177, uu));\n    if (shape > 0.5)\n    {\n        float _1192 = length(xy);\n        if (_1192 > hx)\n        {\n            xy *= (hx / _1192);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _725 = abs(d);\n    float _727 = _725.x;\n    float _729 = _725.y;\n    bool _730 = _727 >= _729;\n    bool _738;\n    if (_730)\n    {\n        _738 = _727 >= _725.z;\n    }\n    else\n    {\n        _738 = _730;\n    }\n    int _739;\n    if (_738)\n    {\n        _739 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _753;\n        if (_729 >= _725.z)\n        {\n            _753 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _753 = (d.z > 0.0) ? 4 : 5;\n        }\n        _739 = _753;\n    }\n    return _739;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _984 = dot(d, right);\n    float _988 = dot(d, up);\n    float _999;\n    if (((_984 * _984) + (_988 * _988)) > 1.0000000133514319600180897396058e-10)\n    {\n        _999 = atan(_988, _984) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _999 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_999 - floor(_999)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1230 = fa_light_base(param);\n    bool _1234 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1230;\n    vec4 _1238 = fa_light_texel(param_1);\n    int param_2 = _1230 + 1;\n    vec4 _1243 = fa_light_texel(param_2);\n    float _1246 = _1243.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1258 = _1234 && (_1246 > 2.5);\n    fa_light_is_area = _1258;\n    bool _1260 = _1246 < 0.5;\n    vec3 l;\n    if (_1260)\n    {\n        l = normalize(_1238.xyz);\n        if (_1234)\n        {\n            int param_3 = _1230 + 6;\n            vec4 _1274 = fa_light_texel(param_3);\n            if (_1274.z > 0.5)\n            {\n                int param_4 = _1230 + 4;\n                vec4 _1284 = fa_light_texel(param_4);\n                int param_5 = _1230 + 5;\n                vec4 _1289 = fa_light_texel(param_5);\n                vec2 param_6 = _1274.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1284.xyz) * _1284.w, (-dot(world_pos, _1289.xyz)) * _1289.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1319 = _1238.xyz;\n        vec3 _1321 = _1319 - world_pos;\n        vec3 to_light = _1321;\n        float _1324 = length(_1321);\n        float reach = _1324;\n        bool front = true;\n        if (_1258)\n        {\n            int param_8 = _1230 + 7;\n            reach = max(_1324 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1230 + 4;\n            vec4 _1347 = fa_light_texel(param_9);\n            int param_10 = _1230 + 5;\n            vec4 _1352 = fa_light_texel(param_10);\n            int param_11 = _1230 + 6;\n            vec4 _1357 = fa_light_texel(param_11);\n            float _1358 = _1357.w;\n            int param_12 = _1230 + 2;\n            vec3 _1365 = normalize(fa_light_texel(param_12).xyz);\n            bool _1367 = _1358 > 1.5;\n            bool _1375;\n            if (!_1367)\n            {\n                _1375 = dot(_1365, to_light) < 0.0;\n            }\n            else\n            {\n                _1375 = _1367;\n            }\n            front = _1375;\n            vec3 r = vec3(0.0);\n            bool _1382 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1393;\n            if (_1382)\n            {\n                _1393 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1393 = _1382;\n            }\n            vec4 _1394;\n            if (_1393)\n            {\n                _1394 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1394 = fa_mesh_fs_params[0];\n            }\n            vec3 _1407 = _1394.xyz - world_pos;\n            bool _1411 = dot(n, n) > 0.5;\n            bool _1419;\n            if (_1411)\n            {\n                _1419 = dot(_1407, _1407) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1419 = _1411;\n            }\n            if (_1419)\n            {\n                r = reflect(-normalize(_1407), normalize(n));\n            }\n            vec3 param_13 = _1319;\n            vec3 param_14 = _1365;\n            vec3 param_15 = _1347.xyz;\n            vec3 param_16 = _1352.xyz;\n            float param_17 = _1347.w;\n            float param_18 = _1352.w;\n            float param_19 = _1358;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1455 = length(to_light);\n        dist = _1455;\n        l = to_light / vec3(max(_1455, 9.9999997473787516355514526367188e-05));\n        float _1469 = reach / max(_1238.w, 0.001000000047497451305389404296875);\n        float _1475 = clamp(1.0 - (_1469 * _1469), 0.0, 1.0);\n        float _1477;\n        if (front)\n        {\n            _1477 = _1475 * _1475;\n        }\n        else\n        {\n            _1477 = 0.0;\n        }\n        atten = _1477;\n        bool _1488 = _1246 < 2.5;\n        if ((_1246 > 1.5) && _1488)\n        {\n            int param_22 = _1230 + 2;\n            vec4 _1496 = fa_light_texel(param_22);\n            float _1506 = _1496.w;\n            int param_23 = _1230 + 3;\n            vec4 _1511 = fa_light_texel(param_23);\n            float _1512 = _1511.x;\n            float cos_inner = _1512;\n            if (_1512 > 1.5)\n            {\n                cos_inner = mix(_1506, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1506, cos_inner, dot(-l, normalize(_1496.xyz)));\n        }\n        if (_1234 && (_1246 < 1.5))\n        {\n            int param_24 = _1230 + 6;\n            vec4 _1536 = fa_light_texel(param_24);\n            if (_1536.z > 0.5)\n            {\n                vec3 _1544 = -to_light;\n                int param_25 = _1230 + 4;\n                int param_26 = _1230 + 5;\n                vec3 _1558 = fa_light_texel(param_25).xyz;\n                vec3 _1562 = fa_light_texel(param_26).xyz;\n                vec3 _1571 = vec3(dot(_1544, _1558), dot(_1544, _1562), dot(_1544, cross(_1558, _1562)));\n                vec3 param_27 = _1571;\n                int _1575 = fa_cube_face(param_27);\n                int param_28 = _1575;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1602 = vec2(dot(_1571, cross(param_29, param_30)), dot(_1571, param_30)) / vec2(max(dot(_1571, param_29), 9.9999997473787516355514526367188e-05));\n                int _1606 = _1575 / 3;\n                vec2 param_31 = _1536.xy + (vec2(float(_1575 - (_1606 * 3)), float(_1606)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1602.x), 0.5 - (0.5 * _1602.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1230 + 7;\n            vec4 _1636 = fa_light_texel(param_33);\n            if (_1636.z > 0.5)\n            {\n                int param_34 = _1230 + 2;\n                int param_35 = _1230 + 4;\n                int param_36 = _1230 + 5;\n                vec2 param_37 = _1636.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1234 && _1488)\n            {\n                int param_42 = _1230 + 6;\n                vec4 _1683 = fa_light_texel(param_42);\n                int param_43 = _1230 + 7;\n                vec4 _1688 = fa_light_texel(param_43);\n                bool _1691 = _1683.z > 0.5;\n                bool _1698;\n                if (!_1691)\n                {\n                    _1698 = _1688.z > 0.5;\n                }\n                else\n                {\n                    _1698 = _1691;\n                }\n                if (_1698)\n                {\n                    int param_44 = _1230 + 2;\n                    vec4 _1705 = fa_light_texel(param_44);\n                    vec3 _1709 = normalize(_1705.xyz);\n                    int param_45 = _1230 + 4;\n                    vec4 _1714 = fa_light_texel(param_45);\n                    int param_46 = _1230 + 5;\n                    vec4 _1719 = fa_light_texel(param_46);\n                    if (_1691)\n                    {\n                        vec3 _1727 = -to_light;\n                        float _1734 = _1705.w;\n                        float _1750 = 0.5 / max(dot(_1727, _1709) * (sqrt(max(1.0 - (_1734 * _1734), 0.0)) / max(_1734, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1683.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1727, _1714.xyz) * _1750), 0.5 - (dot(_1727, _1719.xyz) * _1750));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1688.z > 0.5)\n                    {\n                        vec2 param_49 = _1688.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1709;\n                        vec3 param_52 = _1714.xyz;\n                        vec3 param_53 = _1719.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _13036 = _1243.xyz * atten;\n    if (_1234)\n    {\n        _13036 *= fa_light_tint;\n    }\n    int _1819;\n    if (_1260)\n    {\n        _1819 = 0;\n    }\n    else\n    {\n        _1819 = ((_1246 > 1.5) && (_1246 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _13036, atten, 1.0, dist, _1819);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2563;\n    if (i == 0)\n    {\n        _2563 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2581;\n        if (i == 1)\n        {\n            _2581 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2589;\n            if (i == 2)\n            {\n                _2589 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2589 = fa_shadows[24].w;\n            }\n            _2581 = _2589;\n        }\n        _2563 = _2581;\n    }\n    return _2563;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3032 = fa_vsm_texel(param);\n    int _3035 = entry & 3;\n    float _3038;\n    if (_3035 == 0)\n    {\n        _3038 = _3032.x;\n    }\n    else\n    {\n        float _3046;\n        if (_3035 == 1)\n        {\n            _3046 = _3032.y;\n        }\n        else\n        {\n            float _3054;\n            if (_3035 == 2)\n            {\n                _3054 = _3032.z;\n            }\n            else\n            {\n                _3054 = _3032.w;\n            }\n            _3046 = _3054;\n        }\n        _3038 = _3046;\n    }\n    return _3038;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3081 = 0.125 * exp2(float(level));\n    float _3087 = exp2(float(got - level));\n    float _3110 = _3081 * _3087;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3081)) + vec2(0.5))) / vec2(_3087)) * _3110), _3110, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3129 = 0.125 * exp2(float(level));\n    vec2 _3138 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3129));\n    float _3140 = _3138.x;\n    bool _3141 = _3140 < 0.0;\n    bool _3148;\n    if (!_3141)\n    {\n        _3148 = _3138.y < 0.0;\n    }\n    else\n    {\n        _3148 = _3141;\n    }\n    bool _3155;\n    if (!_3148)\n    {\n        _3155 = _3140 >= 64.0;\n    }\n    else\n    {\n        _3155 = _3148;\n    }\n    bool _3162;\n    if (!_3155)\n    {\n        _3162 = _3138.y >= 64.0;\n    }\n    else\n    {\n        _3162 = _3155;\n    }\n    if (_3162)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3178 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3138)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3178.y * 64) + _3178.x;\n    float _3190 = fa_vsm_entry(param, param_1);\n    if (_3190 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3202 = (int(_3190 + 0.5) >> 14) & 15;\n    if (_3202 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3202;\n        vec2 param_4 = _3138;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3190);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3138 * _3129), _3129, _3190);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3239 = int(found.w + 0.5);\n    int _3247 = (_3239 & 16383) - 1;\n    int _3253 = int(fa_shadows[44].w + 0.5);\n    float _3257 = found.z * 0.0078125;\n    float _3262;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3262 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3262 = found.z * 0.01171875;\n    }\n    float _3275 = _3262 * b.z;\n    int _3301 = _3247 / _3253;\n    vec2 _3312 = vec2(float(_3247 - (_3301 * _3253)), float(_3301)) * 136.0;\n    uv = ((_3312 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3275)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3312 + vec2(0.5)) / fa_shadows[46].xy, (_3312 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3346 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3351;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3351 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3351 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3275)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3351 * (1.0 + (0.5 * b.w))) / _3346), _3257, _3346, ((_3257 * min(b.w, 3.0)) * 0.5) / _3346);\n    fa_vsm_fresh = float(_3239 >> 18);\n    return (_3239 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2879 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2884 = clamp(dot(n, l), 0.0, 1.0);\n    float _2890 = sqrt(1.0 - (_2884 * _2884));\n    float _2898 = min(_2890 / max(_2884, 0.20000000298023223876953125), 4.0);\n    float _2903;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2903 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2903 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2928 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2903 * _2890)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2928.xy;\n    z = vec4(0.0);\n    float _2936 = _2928.x;\n    bool _2939 = _2936 < rect.x;\n    bool _2948;\n    if (!_2939)\n    {\n        _2948 = _2936 > rect.z;\n    }\n    else\n    {\n        _2948 = _2939;\n    }\n    bool _2957;\n    if (!_2948)\n    {\n        _2957 = _2928.y < rect.y;\n    }\n    else\n    {\n        _2957 = _2948;\n    }\n    bool _2966;\n    if (!_2957)\n    {\n        _2966 = _2928.y > rect.w;\n    }\n    else\n    {\n        _2966 = _2957;\n    }\n    bool _2973;\n    if (!_2966)\n    {\n        _2973 = _2928.z > 1.0;\n    }\n    else\n    {\n        _2973 = _2966;\n    }\n    if (_2973)\n    {\n        return false;\n    }\n    float _2982;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2982 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2982 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2928.z - ((_2982 * (1.0 + (0.5 * _2898))) / _2879), fa_shadows[ci * 1 + 20].x, _2879, ((fa_shadows[ci * 1 + 20].x * min(_2898, 3.0)) * 0.5) / _2879);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2622 = fa_shadow_depth(param, param_1);\n    float _2626;\n    if (conv.x < 0.5)\n    {\n        _2626 = _2622;\n    }\n    else\n    {\n        _2626 = (conv.y * conv.z) / (conv.z - (_2622 * (conv.z - conv.y)));\n    }\n    return _2626;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2524;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2524 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2524 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2524, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2672 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2678 = vec2(cos(_2672), sin(_2672));\n    vec2 dir = _2678;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2687;\n        if (k < 0.0)\n        {\n            _2687 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2687 = k;\n        }\n        float _2710 = clamp((_2687 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2728 = sqrt((float(i) + 0.5) * 0.0625) * _2710;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2728));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2742 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2742 < (zr - (_2728 * plane)))\n            {\n                sum += _2742;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2770 = sum / cnt;\n        float _2780;\n        if (k < 0.0)\n        {\n            _2780 = (-k) / max(_2770, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2780 = k;\n        }\n        fa_shadow_want = ((max(zr - _2770, 0.0) * unit) * _2780) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2678;\n    }\n    float lit = 0.0;\n    int _2814 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2814; i_1++)\n    {\n        float _2833 = sqrt((float(i_1) + 0.5) / float(_2814)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2833));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2833 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2814);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4335 = int(fa_shadows[25].x + 0.5);\n    if (_4335 < 1)\n    {\n        return 1.0;\n    }\n    bool _4344 = fa_shadows[29].y > 0.5;\n    float _4354 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4357;\n    if (_4344)\n    {\n        _4357 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4335 - 1;\n        _4357 = fa_shadow_split_at(param);\n    }\n    if (_4354 > _4357)\n    {\n        return 1.0;\n    }\n    int _4379 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4344)\n    {\n        int _4396 = int(fa_shadows[45].w + 0.5);\n        float _4411 = log2(max(((fa_shadows[45].x * _4354) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4416 = clamp(int(floor(_4411)), 0, _4396);\n        own = _4416;\n        if (((fa_shadows[25].y > 0.0) && (_4411 > 0.0)) && (_4416 < _4396))\n        {\n            t = clamp((fract(_4411) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4441 = (_4379 == 2) && (own < _4396);\n        wide = _4441;\n        int _4443;\n        if (_4441)\n        {\n            _4443 = min((own + 2), _4396);\n        }\n        else\n        {\n            _4443 = own;\n        }\n        m = _4443;\n        end = _4396 + 1;\n        tries = _4396 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4459 = _4335 > 1;\n        bool _4466;\n        if (_4459)\n        {\n            _4466 = _4354 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4466 = _4459;\n        }\n        if (_4466)\n        {\n            m = 1;\n        }\n        bool _4470 = _4335 > 2;\n        bool _4477;\n        if (_4470)\n        {\n            _4477 = _4354 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4477 = _4470;\n        }\n        if (_4477)\n        {\n            m = 2;\n        }\n        bool _4481 = _4335 > 3;\n        bool _4488;\n        if (_4481)\n        {\n            _4488 = _4354 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4488 = _4481;\n        }\n        if (_4488)\n        {\n            m = 3;\n        }\n        int _4492 = min(_4335, 4);\n        end = _4492;\n        tries = _4492;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4344)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4528 = clamp(dot(n, l), 0.0, 1.0);\n        float _4534 = sqrt(1.0 - (_4528 * _4528));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4534, min(_4534 / max(_4528, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4627;\n    int _4698;\n    float _4726;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4344)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4581 = fa_vsm_page_at(param_1, param_2);\n            float _4583 = _4581.w;\n            bool _4584 = _4583 >= 0.0;\n            has = _4584;\n            none = (_4583 > (-1.5)) && (!_4584);\n            if (_4584)\n            {\n                vec4 param_3 = _4581;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4604 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4604;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4620 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4620;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4627 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4627 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4379;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4627;\n            float _4669 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4669;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4698 = end;\n            }\n            else\n            {\n                _4698 = m + 1;\n            }\n            m = _4698;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4344)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4726 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4726 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4745 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4726, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4354 - (fa_shadow_split_at(param_29) - _4745)) / _4745, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4344)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4344)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4794 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4354 - (fa_shadows[24].x - _4794)) / _4794, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4815;\n        if ((found + 1) < _4335)\n        {\n            _4815 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4815 = 1.0;\n        }\n        s = mix(s, _4815, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4987 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4993;\n    if (_4987)\n    {\n        _4993 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4993 = _4987;\n    }\n    if (_4993)\n    {\n        float _5007 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5015 = vec4(fa_world_pos, 1.0);\n        float _5021 = dot(fa_mesh_fs_params[28], _5015);\n        if (_5021 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5040 = vec2(dot(fa_mesh_fs_params[26], _5015), dot(fa_mesh_fs_params[27], _5015)) / vec2(_5021);\n            float _5045 = (_5040.x * 0.5) + 0.5;\n            float _5049;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5049 = (_5040.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5049 = 0.5 - (_5040.y * 0.5);\n            }\n            bool _5065 = _5045 >= 0.0;\n            bool _5071;\n            if (_5065)\n            {\n                _5071 = _5045 < 1.0;\n            }\n            else\n            {\n                _5071 = _5065;\n            }\n            bool _5077;\n            if (_5071)\n            {\n                _5077 = _5049 >= 0.0;\n            }\n            else\n            {\n                _5077 = _5071;\n            }\n            bool _5083;\n            if (_5077)\n            {\n                _5083 = _5049 < 1.0;\n            }\n            else\n            {\n                _5083 = _5077;\n            }\n            if (_5083)\n            {\n                vec4 _5108 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5045, _5049) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5111 = _5108.w > 0.5;\n                bool _5127;\n                if (_5111)\n                {\n                    _5127 = abs(_5007 - _5108.x) <= (((0.00200000009499490261077880859375 * _5007) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5127 = _5111;\n                }\n                if (_5127)\n                {\n                    rt_hit = true;\n                    rt_vis = _5108.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5134 = !rt_hit;\n    bool _5141;\n    if (!_5134)\n    {\n        _5141 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5141 = _5134;\n    }\n    if (_5141)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5150 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5150;\n    }\n    if (rt_hit)\n    {\n        float _5157;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _5157 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5157 = rt_vis;\n        }\n        return _5157;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5180 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5183 = _5180.w > 0.5;\n    bool _5193;\n    if (_5183)\n    {\n        _5193 = abs(d - _5180.x) <= tol;\n    }\n    else\n    {\n        _5193 = _5183;\n    }\n    if (_5193)\n    {\n        best = min(best, mod(floor(_5180.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3410 = int(face.y + 0.5);\n    int _3421 = 32 >> _3410;\n    int _3424 = 32 >> ((want < _3410) ? _3410 : want);\n    int n = _3424;\n    vec2 _3436 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3448 = ivec2(clamp(floor(_3436 * float(_3424)), vec2(0.0), vec2(float(_3424 - 1))));\n    ivec2 page = _3448;\n    int _3466 = (((((_3421 * _3421) - (_3424 * _3424)) * 4) / 3) + (_3448.y * _3424)) + _3448.x;\n    int param = int(face.x + 0.5) + (_3466 >> 2);\n    vec4 _3476 = fa_light_texel(param);\n    int _3479 = _3466 & 3;\n    float _3483;\n    if (_3479 == 0)\n    {\n        _3483 = _3476.x;\n    }\n    else\n    {\n        float _3491;\n        if (_3479 == 1)\n        {\n            _3491 = _3476.y;\n        }\n        else\n        {\n            float _3499;\n            if (_3479 == 2)\n            {\n                _3499 = _3476.z;\n            }\n            else\n            {\n                _3499 = _3476.w;\n            }\n            _3491 = _3499;\n        }\n        _3483 = _3491;\n    }\n    if (_3483 < 0.5)\n    {\n        return -1;\n    }\n    int _3518 = int(_3483 + 0.5);\n    int _3522 = (_3518 >> 14) & 15;\n    int _3524 = 32 >> _3522;\n    n = _3524;\n    float _3527 = float(_3524);\n    page = ivec2(clamp(floor(_3436 * _3527), vec2(0.0), vec2(float(_3524 - 1))));\n    int _3539 = (_3518 & 16383) - 1;\n    int _3544 = int(fa_shadows[44].w + 0.5);\n    float _3555 = ((2.0 * face.z) * q.z) / (_3527 * 128.0);\n    float _3560;\n    if (biases.y > 0.0)\n    {\n        _3560 = biases.y;\n    }\n    else\n    {\n        _3560 = 1.5 * _3555;\n    }\n    vec3 _3574 = q + (dq * _3560);\n    float _3582 = _3574.z;\n    int _3602 = _3539 / _3544;\n    vec2 _3612 = vec2(float(_3539 - (_3602 * _3544)), float(_3602)) * 136.0;\n    uv = ((_3612 + vec2(4.0)) + clamp(((((_3574.xy / vec2((2.0 * face.z) * max(_3582, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3612 + vec2(0.5)) / fa_shadows[46].xy, (_3612 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3642;\n    if (biases.x > 0.0)\n    {\n        _3642 = biases.x;\n    }\n    else\n    {\n        _3642 = 1.5 * _3555;\n    }\n    z = vec4(_3582 - (_3642 * (1.0 + (0.5 * biases.z))), _3555, (_3555 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3518 >> 18);\n    return _3522;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3676 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3683;\n    if (!_3676)\n    {\n        _3683 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3683 = _3676;\n    }\n    if (_3683)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3696 = fa_light_texel(param);\n    float _3697 = _3696.x;\n    if (_3697 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3706 = int(_3697 + 0.5);\n    int param_1 = _3706;\n    vec4 _3710 = fa_light_texel(param_1);\n    int param_2 = _3706 + 1;\n    vec4 _3715 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3718 = _3710.y;\n    if (_3718 > 0.0)\n    {\n        float _3735 = 1.0 - smoothstep(0.75 * _3718, _3718, length(world - fa_shadows[27].xyz));\n        fade = _3735;\n        if (_3735 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3743 = _3710.x;\n    bool _3744 = _3743 > 2.5;\n    int face = 0;\n    bool _3748 = _3743 > 3.5;\n    bool _3760;\n    if (!_3748)\n    {\n        bool _3753 = !_3744;\n        bool _3759;\n        if (_3753)\n        {\n            _3759 = _3743 > 1.5;\n        }\n        else\n        {\n            _3759 = _3753;\n        }\n        _3760 = _3759;\n    }\n    else\n    {\n        _3760 = _3748;\n    }\n    if (_3760)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3774 = clamp(dot(n, l), 0.0, 1.0);\n    float _3780 = sqrt(1.0 - (_3774 * _3774));\n    int _3785 = int(_3710.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3744)\n    {\n        int param_4 = _3706 + 2;\n        vec4 _3804 = fa_light_texel(param_4);\n        int param_5 = (_3706 + 3) + face;\n        vec4 _3811 = fa_light_texel(param_5);\n        if (_3811.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3822 = world - lpos;\n        vec3 axis;\n        if (_3748)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3822;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3780;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3706 + 4;\n            vec3 _3852 = fa_light_texel(param_12).xyz;\n            int param_13 = _3706 + 5;\n            vec3 _3858 = fa_light_texel(param_13).xyz;\n            int param_14 = _3706 + 6;\n            vec3 _3864 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3822, _3852), dot(_3822, _3858), dot(_3822, _3864));\n            vec3 _3884 = vec3(dot(n, _3852), dot(n, _3858), dot(n, _3864));\n            axis = _3884;\n            dq = _3884 * _3780;\n        }\n        planes = _3804.xy;\n        bool _3894 = q.z < _3804.x;\n        bool _3903;\n        if (!_3894)\n        {\n            _3903 = q.z > planes.y;\n        }\n        else\n        {\n            _3903 = _3894;\n        }\n        bool _3916;\n        if (!_3903)\n        {\n            _3916 = abs(q.x) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3916 = _3903;\n        }\n        bool _3929;\n        if (!_3916)\n        {\n            _3929 = abs(q.y) > (_3804.w * q.z);\n        }\n        else\n        {\n            _3929 = _3916;\n        }\n        if (_3929)\n        {\n            return 1.0;\n        }\n        float _3936 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3715.xy, min(sqrt(1.0 - (_3936 * _3936)) / max(abs(dot(n, _3822)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3811.xy, _3804.w, 0.0);\n        int _4009 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3804.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3715.z)), int(_3811.z + 0.5), 5);\n        own = _4009;\n        bool _4014 = (_3785 == 2) && (_4009 < 5);\n        wide = _4014;\n        tries = _4014 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4023 = (_3706 + 2) + (face * 6);\n        int param_15 = _4023;\n        int param_16 = _4023 + 1;\n        int param_17 = _4023 + 3;\n        vec4 _4037 = fa_light_texel(param_17);\n        int param_18 = _4023 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4023 + 5;\n        vec4 _4046 = fa_light_texel(param_19);\n        float _4058 = _4046.x * max(dot(_4037, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4075 = clamp(dot(n, _4037.xyz), -1.0, 1.0);\n        float _4094 = min(sqrt(1.0 - (_4075 * _4075)) / max(abs(dot(n, world - lpos)) / max(dot(_4037, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4097 = _3715.y;\n        float _4099;\n        if (_4097 > 0.0)\n        {\n            _4099 = _4097;\n        }\n        else\n        {\n            _4099 = 1.5 * _4058;\n        }\n        vec4 _4119 = vec4(world + (n * (_4099 * _3780)), 1.0);\n        float _4123 = dot(_4037, _4119);\n        if (_4123 < _4046.y)\n        {\n            return 1.0;\n        }\n        vec2 _4140 = vec2(dot(fa_light_texel(param_15), _4119), dot(fa_light_texel(param_16), _4119)) / vec2(_4123);\n        uv = _4140;\n        bool _4145 = _4140.x < rect.x;\n        bool _4154;\n        if (!_4145)\n        {\n            _4154 = uv.x > rect.z;\n        }\n        else\n        {\n            _4154 = _4145;\n        }\n        bool _4163;\n        if (!_4154)\n        {\n            _4163 = uv.y < rect.y;\n        }\n        else\n        {\n            _4163 = _4154;\n        }\n        bool _4172;\n        if (!_4163)\n        {\n            _4172 = uv.y > rect.w;\n        }\n        else\n        {\n            _4172 = _4163;\n        }\n        if (_4172)\n        {\n            return 1.0;\n        }\n        float _4178 = _3715.x;\n        float _4180;\n        if (_4178 > 0.0)\n        {\n            _4180 = _4178;\n        }\n        else\n        {\n            _4180 = 1.5 * _4058;\n        }\n        z = vec4(_4123 - (_4180 * (1.0 + (0.5 * _4094))), _4058, (_4058 * min(_4094, 3.0)) * 0.5, 0.0);\n        planes = _4046.yz;\n    }\n    float s = -1.0;\n    int _4220;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4252;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3744)\n        {\n            if (wide)\n            {\n                _4220 = min((own + 2), 5);\n            }\n            else\n            {\n                _4220 = own;\n            }\n            int param_20 = _4220;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4241 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4241;\n            if (_4241 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4252 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4252 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3785;\n        float param_37 = _3710.w;\n        float param_38 = _4252;\n        float _4295 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4295 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4295;\n        if (_3744)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4315;\n    if (s < 0.0)\n    {\n        _4315 = 1.0;\n    }\n    else\n    {\n        _4315 = mix(1.0, s, fade);\n    }\n    return _4315;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5213 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5219;\n    if (_5213)\n    {\n        _5219 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5219 = _5213;\n    }\n    bool _5225;\n    if (_5219)\n    {\n        _5225 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5225 = _5219;\n    }\n    if (_5225)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5237 = fa_light_texel(param);\n        float _5238 = _5237.z;\n        if (_5238 > 0.5)\n        {\n            traced = true;\n            float _5251 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5257 = ((0.00200000009499490261077880859375 * _5251) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5263 = vec4(world, 1.0);\n            float _5268 = dot(fa_mesh_fs_params[28], _5263);\n            if (_5268 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5285 = vec2(dot(fa_mesh_fs_params[26], _5263), dot(fa_mesh_fs_params[27], _5263)) / vec2(_5268);\n                float _5290 = (_5285.x * 0.5) + 0.5;\n                float _5294;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5294 = (_5285.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5294 = 0.5 - (_5285.y * 0.5);\n                }\n                bool _5310 = _5290 >= 0.0;\n                bool _5316;\n                if (_5310)\n                {\n                    _5316 = _5290 < 1.0;\n                }\n                else\n                {\n                    _5316 = _5310;\n                }\n                bool _5322;\n                if (_5316)\n                {\n                    _5322 = _5294 >= 0.0;\n                }\n                else\n                {\n                    _5322 = _5316;\n                }\n                bool _5328;\n                if (_5322)\n                {\n                    _5328 = _5294 < 1.0;\n                }\n                else\n                {\n                    _5328 = _5322;\n                }\n                if (_5328)\n                {\n                    ivec2 _5335 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5346 = clamp(ivec2(vec2(_5290, _5294) * fa_mesh_fs_params[24].zw), ivec2(0), _5335 - ivec2(1));\n                    float _5350;\n                    if (_5238 < 1.5)\n                    {\n                        _5350 = 1.0;\n                    }\n                    else\n                    {\n                        _5350 = (_5238 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5365 = texelFetch(fa_screen_tex_fa_shadow_smp, _5346, 0);\n                    bool _5368 = _5365.w > 0.5;\n                    bool _5378;\n                    if (_5368)\n                    {\n                        _5378 = abs(_5251 - _5365.x) <= _5257;\n                    }\n                    else\n                    {\n                        _5378 = _5368;\n                    }\n                    if (_5378)\n                    {\n                        best = mod(floor(_5365.z / _5350), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5346 + ivec2(-1);\n                        ivec2 param_2 = _5335;\n                        float param_3 = _5251;\n                        float param_4 = _5257;\n                        float param_5 = _5350;\n                        float param_6 = best;\n                        float _5403 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5403;\n                        ivec2 param_7 = _5346 + ivec2(0, -1);\n                        ivec2 param_8 = _5335;\n                        float param_9 = _5251;\n                        float param_10 = _5257;\n                        float param_11 = _5350;\n                        float param_12 = _5403;\n                        float _5418 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5418;\n                        ivec2 param_13 = _5346 + ivec2(1, -1);\n                        ivec2 param_14 = _5335;\n                        float param_15 = _5251;\n                        float param_16 = _5257;\n                        float param_17 = _5350;\n                        float param_18 = _5418;\n                        float _5433 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5433;\n                        ivec2 param_19 = _5346 + ivec2(-1, 0);\n                        ivec2 param_20 = _5335;\n                        float param_21 = _5251;\n                        float param_22 = _5257;\n                        float param_23 = _5350;\n                        float param_24 = _5433;\n                        float _5448 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5448;\n                        ivec2 param_25 = _5346 + ivec2(1, 0);\n                        ivec2 param_26 = _5335;\n                        float param_27 = _5251;\n                        float param_28 = _5257;\n                        float param_29 = _5350;\n                        float param_30 = _5448;\n                        float _5463 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5463;\n                        ivec2 param_31 = _5346 + ivec2(-1, 1);\n                        ivec2 param_32 = _5335;\n                        float param_33 = _5251;\n                        float param_34 = _5257;\n                        float param_35 = _5350;\n                        float param_36 = _5463;\n                        float _5478 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5478;\n                        ivec2 param_37 = _5346 + ivec2(0, 1);\n                        ivec2 param_38 = _5335;\n                        float param_39 = _5251;\n                        float param_40 = _5257;\n                        float param_41 = _5350;\n                        float param_42 = _5478;\n                        float _5493 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5493;\n                        ivec2 param_43 = _5346 + ivec2(1);\n                        ivec2 param_44 = _5335;\n                        float param_45 = _5251;\n                        float param_46 = _5257;\n                        float param_47 = _5350;\n                        float param_48 = _5493;\n                        float _5508 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5508;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5511 = !traced;\n    bool _5518;\n    if (!_5511)\n    {\n        _5518 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5518 = _5511;\n    }\n    if (_5518)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5531 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5531;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7663 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7670;\n    if (!_7663)\n    {\n        _7670 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7670 = _7663;\n    }\n    if (_7670)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7683 = fa_light_texel(param);\n    float _7684 = _7683.y;\n    float len = _7684;\n    if (_7684 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7694 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7702;\n    if (_7694)\n    {\n        _7702 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7702 = _7694;\n    }\n    vec4 _7703;\n    if (_7702)\n    {\n        _7703 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7703 = fa_mesh_fs_params[0];\n    }\n    float _7714 = length(world - _7703.xyz);\n    float _7723 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7714);\n    if (_7723 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7729 = len;\n    float _7732 = min(_7729, 0.89999997615814208984375 * dist);\n    len = _7732;\n    float _7737 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7714);\n    float _7742 = _7737 + (0.5 * _7732);\n    vec3 _7748 = world + (gn * _7737);\n    float _7750 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7811;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7765 = (float(k) + _7750) * 0.083333335816860198974609375;\n        vec3 _7773 = _7748 + (l * (_7765 * len));\n        vec4 _7779 = vec4(_7773, 1.0);\n        float _7784 = dot(fa_mesh_fs_params[28], _7779);\n        if (_7784 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7802 = vec2(dot(fa_mesh_fs_params[26], _7779), dot(fa_mesh_fs_params[27], _7779)) / vec2(_7784);\n        float _7806 = _7802.x * 0.5;\n        float _7807 = _7806 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7811 = (_7802.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7811 = 0.5 - (_7802.y * 0.5);\n        }\n        bool _7827 = _7807 < 0.0;\n        bool _7834;\n        if (!_7827)\n        {\n            _7834 = _7807 >= 1.0;\n        }\n        else\n        {\n            _7834 = _7827;\n        }\n        bool _7841;\n        if (!_7834)\n        {\n            _7841 = _7811 < 0.0;\n        }\n        else\n        {\n            _7841 = _7834;\n        }\n        bool _7848;\n        if (!_7841)\n        {\n            _7848 = _7811 >= 1.0;\n        }\n        else\n        {\n            _7848 = _7841;\n        }\n        if (_7848)\n        {\n            break;\n        }\n        vec4 _7872 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7807, _7811) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7872.w < 0.5)\n        {\n            continue;\n        }\n        float _7890 = (dot(fa_mesh_fs_params[29].xyz, _7773) + fa_mesh_fs_params[29].w) - _7872.x;\n        if ((_7890 > _7737) && (_7890 < _7742))\n        {\n            occ = max(occ, (1.0 - (_7765 * _7765)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7807, 0.5 - _7806), min(_7811, 1.0 - _7811))));\n        }\n    }\n    return 1.0 - (occ * _7723);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _8555 = fa_baked_keep(param);\n    if (_8555 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _8581 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _13119 = _8581.color;\n    float _13120 = _8581.attenuation;\n    float _13121 = _8581.shadow;\n    bool _8585 = shadow_always || fa_light_is_area;\n    bool _8592;\n    if (!_8585)\n    {\n        _8592 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _8592 = _8585;\n    }\n    bool _8601;\n    if (!_8592)\n    {\n        _8601 = dot(seen, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8601 = _8592;\n    }\n    bool _8610;\n    if (!_8601)\n    {\n        _8610 = dot(coat, _8581.direction) > 0.0;\n    }\n    else\n    {\n        _8610 = _8601;\n    }\n    bool _8617;\n    if (_8610)\n    {\n        _8617 = _8581.type == 0;\n    }\n    else\n    {\n        _8617 = _8610;\n    }\n    if (_8617 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _8581.direction;\n        float _8628 = fa_shadow_factor(param_5, param_6);\n        _13121 = _8628;\n        _13119 *= _8628;\n    }\n    else\n    {\n        bool _8643;\n        if (_8610)\n        {\n            _8643 = _8581.type != 0;\n        }\n        else\n        {\n            _8643 = _8610;\n        }\n        bool _8649;\n        if (_8643)\n        {\n            _8649 = _13120 > 0.0;\n        }\n        else\n        {\n            _8649 = _8643;\n        }\n        if (_8649)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _8581.direction;\n            float _8668 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _13121 = _8668;\n            _13119 *= _8668;\n        }\n    }\n    bool _8682;\n    if (_8610)\n    {\n        _8682 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _8682 = _8610;\n    }\n    bool _8688;\n    if (_8682)\n    {\n        _8688 = _13120 > 0.0;\n    }\n    else\n    {\n        _8688 = _8682;\n    }\n    if (_8688)\n    {\n        float _8695;\n        if (_8581.type == 0)\n        {\n            _8695 = 1000000000.0;\n        }\n        else\n        {\n            _8695 = _8581._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _8581.direction;\n        float param_18 = _8695;\n        float _8713 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _13121 *= _8713;\n        _13119 *= _8713;\n    }\n    float _8726 = _13120;\n    float _8727 = _8726 * _8555;\n    _13120 = _8727;\n    vec3 _8731 = _13119;\n    vec3 _8732 = _8731 * _8555;\n    _13119 = _8732;\n    return LightSample(_8581.direction, _8732, _8727, _13121, _8581._distance, _8581.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8803 = v - (n * dot(v, n));\n    vec3 t = _8803;\n    float _8807 = dot(_8803, _8803);\n    float l2 = _8807;\n    if (_8807 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8817;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8817 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8817 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8817;\n        l2 = dot(_8817, _8817);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9204;\n    if ((j == 0) || (j == 7))\n    {\n        _9204 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9214;\n        if ((j == 3) || (j == 4))\n        {\n            _9214 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9214 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9204 = _9214;\n    }\n    float _9235;\n    if ((j == 1) || (j == 2))\n    {\n        _9235 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9244;\n        if ((j == 5) || (j == 6))\n        {\n            _9244 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9244 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9235 = _9244;\n    }\n    return (pc + (ex * _9204)) + (ey * _9235);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8852 = dot(a, a);\n    float _8856 = dot(b, b);\n    if ((_8852 < 1.0000000195414813782625560981111e-24) || (_8856 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8870 = a * inversesqrt(_8852);\n    vec3 _8875 = b * inversesqrt(_8856);\n    float _8879 = dot(_8870, _8875);\n    float _8882 = abs(_8879);\n    float g = (((((((((((0.0416471660137176513671875 * _8882) - 0.1924748718738555908203125) * _8882) + 0.4179156124591827392578125) * _8882) - 0.616057217121124267578125) * _8882) + 0.777722418308258056640625) * _8882) - 0.999542415142059326171875) * _8882) + 1.570791721343994140625;\n    if (_8879 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8879 * _8879), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8870, _8875) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8939 = a.z > 0.0;\n    bool _8943 = b.z > 0.0;\n    if (_8939 && _8943)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8939 != _8943)\n        {\n            vec3 _8978 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8978.z = 0.0;\n            if (_8939)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8978;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8978;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8978;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8978;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9027 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9053 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9079 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9105 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9027;\n    vec3 param_1 = _9053;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9053;\n    vec3 param_7 = _9079;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9079;\n    vec3 param_13 = _9105;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9105;\n    vec3 param_19 = _9027;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9273 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9291;\n    for (int k = 0; k < (2 * _9273); k++)\n    {\n        bool _9288 = k >= _9273;\n        if (_9288)\n        {\n            _9291 = k - _9273;\n        }\n        else\n        {\n            _9291 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9273 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9337 = 2 * _9291;\n            int param_4 = _9337 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9337 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9337 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9374 = bvec4(_9288);\n        vec4 param_16 = vec4(_9374.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9374.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9374.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9374.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9385 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9288)\n        {\n            vec2 _13443 = sum;\n            _13443.y = _13443.y + _9385;\n            sum = _13443;\n        }\n        else\n        {\n            vec2 _13446 = sum;\n            _13446.x = _13446.x + _9385;\n            sum = _13446;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9409 = fa_light_base(param);\n    int param_1 = _9409;\n    int param_2 = _9409 + 1;\n    int param_3 = _9409 + 2;\n    int param_4 = _9409 + 4;\n    vec4 _9431 = fa_light_texel(param_4);\n    int param_5 = _9409 + 5;\n    vec4 _9436 = fa_light_texel(param_5);\n    int param_6 = _9409 + 6;\n    vec4 _9441 = fa_light_texel(param_6);\n    float _9442 = _9441.w;\n    vec3 _9447 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9449 = _9442 < 1.5;\n    bool _9456;\n    if (_9449)\n    {\n        _9456 = dot(normalize(fa_light_texel(param_3).xyz), _9447) >= 0.0;\n    }\n    else\n    {\n        _9456 = _9449;\n    }\n    if (_9456)\n    {\n        return vec3(0.0);\n    }\n    bool _9465 = (_9442 > 0.5) && _9449;\n    float _9469 = _9465 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9472 = _9431.xyz;\n    float _9474 = _9431.w;\n    vec3 _9480 = _9436.xyz;\n    float _9482 = _9436.w;\n    vec3 up = _9480 * (_9482 * _9469);\n    float _9488;\n    if (_9465)\n    {\n        _9488 = (3.1415927410125732421875 * _9474) * _9474;\n    }\n    else\n    {\n        _9488 = (4.0 * _9474) * _9482;\n    }\n    if (_9442 > 1.5)\n    {\n        vec3 _9514 = cross(_9472, -_9447);\n        vec3 perp = _9514;\n        float _9518 = dot(_9514, _9514);\n        vec3 _9521;\n        if (_9518 > 1.0000000133514319600180897396058e-10)\n        {\n            _9521 = perp * inversesqrt(_9518);\n        }\n        else\n        {\n            _9521 = _9480;\n        }\n        perp = _9521;\n        up = _9521 * _9482;\n    }\n    float _9542 = max(_9488, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _9552 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _9552;\n    vec3 param_10 = n;\n    vec3 param_11 = _9447;\n    vec3 param_12 = _9552;\n    vec3 param_13 = n;\n    vec3 param_14 = _9472 * (_9474 * _9469);\n    vec3 param_15 = _9552;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _9583 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _9583;\n    vec2 param_21 = _9583 + vec2(64.0, 0.0);\n    vec4 _9593 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9442;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _9605 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _9605.x) + (((f0 * _9593.x) + ((vec3(f90) - f0) * _9593.y)) * _9605.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9447, _9447)) + _9542) / _9542) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7274 = 1.0 / alpha;\n    return ((2.0 + _7274) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7274)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7309 = max(dot(L.nc, l), 0.0);\n    float _7315 = max(dot(L.nc, h), 0.0);\n    float _7324 = ((_7315 * _7315) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7324) * _7324)) * (0.5 / max(mix((2.0 * _7309) * L.coat_ndv, _7309 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7309)) * _7309;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _9642;\n    if (L.sheen_on)\n    {\n        _9642 = L.sheen_scale;\n    }\n    else\n    {\n        _9642 = 1.0;\n    }\n    vec3 result = base * (L.keep * _9642);\n    vec3 _9655 = normalize(l + v);\n    int param = li;\n    vec3 _9666 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _9675 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _9655), 0.0);\n        float param_3 = _9675;\n        float param_4 = ndv;\n        result += ((L.sheen * _9666) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _9675)) * _9675) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _9655;\n        float param_8 = max(dot(v, _9655), 0.0);\n        result += (_9666 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7177 = tdh / at;\n    float _7181 = bdh / ab;\n    float _7193 = ((_7177 * _7177) + (_7181 * _7181)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7193) * _7193);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7377 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7381 = max(_7377 * 0.25, 1.0);\n    float _7403 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7407 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7403) * pow(sqrt(max(1.0 - (_7403 * _7403), 0.0)), _7377)) * (_7377 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7407) * pow(sqrt(max(1.0 - (_7407 * _7407), 0.0)), _7381)) * (_7381 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7454 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7467 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _7533 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _7533) * _7533);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7467;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7467 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7454, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7454));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6441 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6444 = _6441.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6444 * _6444, exp2((-9.27999973297119140625) * ndv)) * _6444) + _6441.y)) + _6441.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5876 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5883 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5890 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5896 = dot(bx.xyz, d);\n    float _5900 = dot(by.xyz, d);\n    float _5904 = dot(bz.xyz, d);\n    float _5910;\n    if (_5896 > 9.9999999747524270787835121154785e-07)\n    {\n        _5910 = (1.0 - _5876) / _5896;\n    }\n    else\n    {\n        float _5924;\n        if (_5896 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5924 = ((-1.0) - _5876) / _5896;\n        }\n        else\n        {\n            _5924 = 1000000015047466219876688855040.0;\n        }\n        _5910 = _5924;\n    }\n    float tx = _5910;\n    float _5941;\n    if (_5900 > 9.9999999747524270787835121154785e-07)\n    {\n        _5941 = (1.0 - _5883) / _5900;\n    }\n    else\n    {\n        float _5954;\n        if (_5900 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5954 = ((-1.0) - _5883) / _5900;\n        }\n        else\n        {\n            _5954 = 1000000015047466219876688855040.0;\n        }\n        _5941 = _5954;\n    }\n    float ty = _5941;\n    float _5970;\n    if (_5904 > 9.9999999747524270787835121154785e-07)\n    {\n        _5970 = (1.0 - _5890) / _5904;\n    }\n    else\n    {\n        float _5983;\n        if (_5904 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5983 = ((-1.0) - _5890) / _5904;\n        }\n        else\n        {\n            _5983 = 1000000015047466219876688855040.0;\n        }\n        _5970 = _5983;\n    }\n    float _5995 = tx;\n    float _5998 = (_5995 > 0.0) ? _5995 : 1000000015047466219876688855040.0;\n    tx = _5998;\n    float _5999 = ty;\n    float _6002 = (_5999 > 0.0) ? _5999 : 1000000015047466219876688855040.0;\n    ty = _6002;\n    float _6012 = min(_5998, min(_6002, (_5970 > 0.0) ? _5970 : 1000000015047466219876688855040.0));\n    if (_6012 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6028 = (fa_world_pos + (d * _6012)) - posw.xyz;\n    vec3 _6033;\n    if (dot(_6028, _6028) > 1.0000000133514319600180897396058e-10)\n    {\n        _6033 = normalize(_6028);\n    }\n    else\n    {\n        _6033 = d;\n    }\n    return _6033;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5709;\n    if (lv == 0)\n    {\n        _5709 = 0.0;\n    }\n    else\n    {\n        _5709 = res + 2.0;\n    }\n    float _5719;\n    if (lv == 0)\n    {\n        _5719 = 0.0;\n    }\n    else\n    {\n        _5719 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5709, _5719)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5765;\n    if (res > 64.5)\n    {\n        _5765 = 5.0;\n    }\n    else\n    {\n        _5765 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5780 = clamp(rough, 0.0, 1.0) * (_5765 - 1.0);\n    int _5787 = int(min(floor(_5780), _5765 - 2.0));\n    float _5792 = _5780 - float(_5787);\n    vec3 param = d;\n    vec2 _5796 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5787;\n    vec2 param_4 = _5796;\n    vec3 _5806 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5792 < 0.00200000009499490261077880859375)\n    {\n        return _5806;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5787 + 1;\n    vec2 param_8 = _5796;\n    return mix(_5806, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5792));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6059 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6063 = _6059 > 0.0005000000237487256526947021484375;\n    bool _6069;\n    if (_6063)\n    {\n        _6069 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6069 = _6063;\n    }\n    if (_6069)\n    {\n        float _6075 = rough * rough;\n        float _6104 = 0.60000002384185791015625 * _6075;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6075)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6104, 0.0500000007450580596923828125 + _6104, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6075 * 0.60000002384185791015625)) * _6059;\n    }\n    vec4 _6168;\n    vec4 _6189;\n    vec4 _6203;\n    vec4 _6217;\n    vec4 _6231;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6059;\n        bool _6158;\n        if (_6063)\n        {\n            _6158 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6158 = _6063;\n        }\n        bool run = _6158;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6168 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6168 = fa_mesh_fs_params[47];\n            }\n            origin = _6168.xy;\n            res = _6168.z;\n            wgt = _6168.w;\n            run = _6168.w > 0.0;\n            if (t == 1)\n            {\n                _6189 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6189 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6203 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6203 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6217 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6217 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6231 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6231 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6189;\n                vec4 param_2 = _6203;\n                vec4 param_3 = _6217;\n                vec4 param_4 = _6231;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6997 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6997, _6997) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6997), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7025;\n            if (L.aniso >= 0.0)\n            {\n                _7025 = L.b;\n            }\n            else\n            {\n                _7025 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7025, v), _7025), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7056 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7056.x) + (vec3(L.f90) * _7056.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7126 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7126.x) + _7126.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7993 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7997 = fa_xm_origin(param_1);\n    vec2 _8003 = (uv * _7993) - vec2(0.5);\n    vec2 _8006 = fract(_8003);\n    vec2 _8009 = floor(_8003);\n    vec2 param_2 = _7993;\n    vec2 param_3 = _7997;\n    vec2 param_4 = _8009;\n    vec2 param_5 = _7993;\n    vec2 param_6 = _7997;\n    vec2 param_7 = _8009 + vec2(1.0, 0.0);\n    vec2 param_8 = _7993;\n    vec2 param_9 = _7997;\n    vec2 param_10 = _8009 + vec2(0.0, 1.0);\n    vec2 param_11 = _7993;\n    vec2 param_12 = _7997;\n    vec2 param_13 = _8009 + vec2(1.0);\n    vec3 _8051 = vec3(_8006.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8051), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8051), vec3(_8006.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8070 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8074 = clamp(lod, 0.0, _8070);\n    int _8078 = int(floor(_8074));\n    int param = _8078;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8088 = float(_8078);\n    float _8089 = _8074 - _8088;\n    bool _8091 = _8089 > 0.001000000047497451305389404296875;\n    bool _8098;\n    if (_8091)\n    {\n        _8098 = _8088 < _8070;\n    }\n    else\n    {\n        _8098 = _8091;\n    }\n    if (_8098)\n    {\n        int param_2 = _8078 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8089));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8124 = fa_env_brdf(param, param_1);\n    vec3 _8148 = ((vec3(1.0) - clamp((f0 * _8124.x) + (vec3(f90) * _8124.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8148;\n    float _8154 = max(s.thickness, 0.0);\n    bool _8159 = _8154 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8159)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8154);\n    }\n    bool _8184 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8190;\n    if (_8184)\n    {\n        _8190 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8190 = _8184;\n    }\n    bool _8197;\n    if (!_8190)\n    {\n        _8197 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8197 = _8190;\n    }\n    if (_8197)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8212 = vec4(fa_world_pos, 1.0);\n    float _8217 = dot(fa_mesh_fs_params[28], _8212);\n    vec2 uv0 = vec2(0.5);\n    if (_8217 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8235 = vec2(dot(fa_mesh_fs_params[26], _8212), dot(fa_mesh_fs_params[27], _8212)) / vec2(_8217);\n        float _8243;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8243 = (_8235.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8243 = 0.5 - (_8235.y * 0.5);\n        }\n        uv0 = vec2((_8235.x * 0.5) + 0.5, _8243);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8264 = fa_xm_size(param_2);\n        vec2 _8272 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8264);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8272), 0).w > 0.5)\n        {\n            int _8292 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8315 = abs(dx) > _8292;\n                    bool _8323;\n                    if (!_8315)\n                    {\n                        _8323 = abs(dy) > _8292;\n                    }\n                    else\n                    {\n                        _8323 = _8315;\n                    }\n                    if (_8323)\n                    {\n                        continue;\n                    }\n                    vec4 _8344 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8272 + vec2(float(dx), float(dy)), vec2(0.0), _8264 - vec2(1.0))), 0);\n                    if (_8344.w > 0.5)\n                    {\n                        acc += _8344.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8148 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8159)\n    {\n        vec4 _8392 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8154), 1.0);\n        float _8397 = dot(fa_mesh_fs_params[28], _8392);\n        uv = vec2(0.5);\n        if (_8397 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8414 = vec2(dot(fa_mesh_fs_params[26], _8392), dot(fa_mesh_fs_params[27], _8392)) / vec2(_8397);\n            float _8422;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8422 = (_8414.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8422 = 0.5 - (_8414.y * 0.5);\n            }\n            uv = vec2((_8414.x * 0.5) + 0.5, _8422);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4859 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4862;\n            if (_4859 == 0)\n            {\n                _4862 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4870;\n                if (_4859 == 1)\n                {\n                    _4870 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4878;\n                    if (_4859 == 2)\n                    {\n                        _4878 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4886;\n                        if (_4859 == 3)\n                        {\n                            _4886 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4896 = bvec3(_4859 == 4);\n                            _4886 = vec3(_4896.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4896.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4896.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4878 = _4886;\n                    }\n                    _4870 = _4878;\n                }\n                _4862 = _4870;\n            }\n            paint = mix(_4862, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4918 = int(fa_shadows[25].x + 0.5);\n    float _4928 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4931 = _4918 > 0;\n    bool _4940;\n    if (_4931)\n    {\n        int param = _4918 - 1;\n        _4940 = _4928 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4940 = _4931;\n    }\n    if (_4940)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4944 = _4918 > 1;\n        bool _4951;\n        if (_4944)\n        {\n            _4951 = _4928 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4951 = _4944;\n        }\n        if (_4951)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4955 = _4918 > 2;\n        bool _4962;\n        if (_4955)\n        {\n            _4962 = _4928 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4962 = _4955;\n        }\n        if (_4962)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4966 = _4918 > 3;\n        bool _4973;\n        if (_4966)\n        {\n            _4973 = _4928 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4973 = _4966;\n        }\n        if (_4973)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9798 = ivec2(frag) & ivec2(3);\n    int _9801 = _9798.x;\n    int _9804 = _9798.y;\n    int _9805 = _9804 & 1;\n    int _9818 = _9804 >> 1;\n    return (float((4 * ((2 * ((_9801 & 1) ^ _9805)) + _9805)) + ((2 * ((_9801 >> 1) ^ _9818)) + _9818)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9841 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9841)\n    {\n        vec3 param = c;\n        vec3 _9846 = fa_linear_to_srgb(param);\n        c = _9846;\n    }\n    float _9851 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9856;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9866;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9866 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9866 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9866, 0.0);\n        _9856 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9856 = 0.5;\n    }\n    c = floor((c * _9851) + vec3(_9856)) / vec3(_9851);\n    if (_9841)\n    {\n        vec3 param_2 = c;\n        vec3 _9896 = fa_srgb_to_linear(param_2);\n        c = _9896;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _12640 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _12640 = -_12640;\n    }\n    vec2 param = fa_uv;\n    vec2 _11710 = fa_retro_uv(param);\n    vec4 _12643 = fa_vertex_color;\n    bool _11718 = fa_vertex_color.w < (-0.5);\n    if (_11718)\n    {\n        _12643 = vec4(1.0);\n    }\n    bool _11726 = fa_mesh_fs_params[65].x > 0.0;\n    bool _11734;\n    if (_11726)\n    {\n        _11734 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _11734 = _11726;\n    }\n    vec4 _11735;\n    if (_11734)\n    {\n        _11735 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _11735 = fa_mesh_fs_params[0];\n    }\n    vec3 _11747 = normalize(_11735.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _12640, fa_world_tangent, _11710, _12643, _11747, gl_FrontFacing);\n    Surface _11755 = fa_standard_surface(param_2);\n    vec3 _12671 = _11755.albedo;\n    float _12672 = _11755.alpha;\n    vec3 _12673 = _11755.normal;\n    float _12674 = _11755.metallic;\n    float _12675 = _11755.roughness;\n    float _12676 = _11755.occlusion;\n    vec3 _12677 = _11755.emission;\n    float _12678 = _11755.clearcoat;\n    float _12679 = _11755.clearcoat_roughness;\n    vec3 _12680 = _11755.sheen_color;\n    float _12681 = _11755.sheen_roughness;\n    float _12682 = _11755.anisotropy;\n    float _12683 = _11755.anisotropy_rotation;\n    float _12684 = _11755.specular;\n    float _12685 = _11755.ior;\n    vec3 _12686 = _11755.specular_color;\n    float _12687 = _11755.transmission;\n    float _12688 = _11755.thickness;\n    vec3 _12689 = _11755.attenuation_color;\n    float _12690 = _11755.attenuation_distance;\n    float _12691 = _11755.hair;\n    float _12692 = _11755.hair_shift;\n    float _12693 = _11755.hair_secondary_shift;\n    vec3 _12694 = _11755.hair_secondary_color;\n    float _12695 = _11755.hair_wrap;\n    vec2 _12696 = _11755.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _12640, fa_world_tangent, _11710, _12643, _11747, gl_FrontFacing);\n    Surface param_4 = _11755;\n    surface(param_3, param_4);\n    _12671 = param_4.albedo;\n    _12672 = param_4.alpha;\n    _12673 = param_4.normal;\n    _12674 = param_4.metallic;\n    _12675 = param_4.roughness;\n    _12676 = param_4.occlusion;\n    _12677 = param_4.emission;\n    _12678 = param_4.clearcoat;\n    _12679 = param_4.clearcoat_roughness;\n    _12680 = param_4.sheen_color;\n    _12681 = param_4.sheen_roughness;\n    _12682 = param_4.anisotropy;\n    _12683 = param_4.anisotropy_rotation;\n    _12684 = param_4.specular;\n    _12685 = param_4.ior;\n    _12686 = param_4.specular_color;\n    _12687 = param_4.transmission;\n    _12688 = param_4.thickness;\n    _12689 = param_4.attenuation_color;\n    _12690 = param_4.attenuation_distance;\n    _12691 = param_4.hair;\n    _12692 = param_4.hair_shift;\n    _12693 = param_4.hair_secondary_shift;\n    _12694 = param_4.hair_secondary_color;\n    _12695 = param_4.hair_wrap;\n    _12696 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _12640;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _12671 = param_7;\n    _12673 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696);\n        vec3 param_10 = _12640;\n        fa_apply_weather(param_9, param_10);\n        _12671 = param_9.albedo;\n        _12672 = param_9.alpha;\n        _12673 = param_9.normal;\n        _12674 = param_9.metallic;\n        _12675 = param_9.roughness;\n        _12676 = param_9.occlusion;\n        _12677 = param_9.emission;\n        _12678 = param_9.clearcoat;\n        _12679 = param_9.clearcoat_roughness;\n        _12680 = param_9.sheen_color;\n        _12681 = param_9.sheen_roughness;\n        _12682 = param_9.anisotropy;\n        _12683 = param_9.anisotropy_rotation;\n        _12684 = param_9.specular;\n        _12685 = param_9.ior;\n        _12686 = param_9.specular_color;\n        _12687 = param_9.transmission;\n        _12688 = param_9.thickness;\n        _12689 = param_9.attenuation_color;\n        _12690 = param_9.attenuation_distance;\n        _12691 = param_9.hair;\n        _12692 = param_9.hair_shift;\n        _12693 = param_9.hair_secondary_shift;\n        _12694 = param_9.hair_secondary_color;\n        _12695 = param_9.hair_wrap;\n        _12696 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (_11718)\n    {\n        vec3 _11799;\n        if (fa_mesh_fs_params[54].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _11805 = fa_srgb_to_linear(param_11);\n            _11799 = _11805;\n        }\n        else\n        {\n            _11799 = fa_vertex_color.xyz;\n        }\n        result = _11799;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _12671;\n        }\n        else\n        {\n            vec3 _11825 = normalize(_12673);\n            float _11832 = clamp(_12674, 0.0, 1.0);\n            float _11836 = clamp(_12675, 0.0500000007450580596923828125, 1.0);\n            float _11840 = _11836 * _11836;\n            float _11844 = _11840 * _11840;\n            float _11849 = max(dot(_11825, _11747), 9.9999997473787516355514526367188e-05);\n            float _11855 = 1.0 - _11832;\n            float _11856 = clamp(_12687, 0.0, 1.0) * _11855;\n            vec3 _11865 = (_12671 * _11855) * (1.0 - _11856);\n            vec3 _11872 = mix(vec3(0.039999999105930328369140625), _12671, vec3(_11832));\n            vec3 f0 = _11872;\n            SurfaceInput param_12 = SurfaceInput(fa_world_pos, _12640, fa_world_tangent, _11710, _12643, _11747, gl_FrontFacing);\n            Surface param_13 = Surface(_12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696);\n            vec3 param_14 = _11825;\n            vec3 param_15 = _11747;\n            float param_16 = _11832;\n            float param_17 = _11836;\n            vec3 param_18 = _11872;\n            FaLayers _11888 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            vec3 param_19 = _11825;\n            vec3 lit = (fa_indirect_diffuse(param_19) * _11865) * _12676;\n            if (_11888.on)\n            {\n                lit *= _11888.base_scale;\n            }\n            int _11910 = fa_cl_ndir + fa_cl_local;\n            vec3 _11963;\n            float _12034;\n            for (int ln = 0; ln < _11910; ln++)\n            {\n                int param_20 = ln;\n                int _11923 = fa_cl_light(param_20);\n                int param_21 = _11923;\n                if (fa_baked_keep(param_21) <= 0.0)\n                {\n                    continue;\n                }\n                vec3 sgn = _12640;\n                bool _11936 = fa_mesh_fs_params[58].x > 0.0;\n                bool _11943;\n                if (_11936)\n                {\n                    int param_22 = _11923;\n                    _11943 = fa_light_type(param_22) < 2.5;\n                }\n                else\n                {\n                    _11943 = _11936;\n                }\n                if (_11943)\n                {\n                    int param_23 = _11923;\n                    vec3 param_24 = fa_world_pos;\n                    vec3 param_25 = _12640;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                bool _11962;\n                if (_11888.on)\n                {\n                    _11962 = _11888.coat > 0.0;\n                }\n                else\n                {\n                    _11962 = _11888.on;\n                }\n                if (_11962)\n                {\n                    _11963 = _11888.nc;\n                }\n                else\n                {\n                    _11963 = _11825;\n                }\n                bool _11983;\n                if (!_11936)\n                {\n                    _11983 = _11888.on && _11888.hair_on;\n                }\n                else\n                {\n                    _11983 = _11936;\n                }\n                int param_26 = _11923;\n                vec3 param_27 = fa_world_pos;\n                vec3 param_28 = sgn;\n                vec3 param_29 = _11825;\n                vec3 param_30 = _11963;\n                bool param_31 = _11983;\n                LightSample _11998 = fa_light_shadowed(param_26, param_27, param_28, param_29, param_30, param_31);\n                float _12005 = dot(_11825, _11998.direction);\n                float _12006 = max(_12005, 0.0);\n                float _12012 = _11998.attenuation * _11998.shadow;\n                vec3 _12017 = normalize(_11998.direction + _11747);\n                float _12022 = max(dot(_11825, _12017), 0.0);\n                float _12027 = max(dot(_11747, _12017), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_11888.on)\n                    {\n                        _12034 = _11888.f90;\n                    }\n                    else\n                    {\n                        _12034 = 1.0;\n                    }\n                    int param_32 = _11923;\n                    vec3 param_33 = fa_world_pos;\n                    vec3 param_34 = _11825;\n                    vec3 param_35 = _11747;\n                    vec3 param_36 = _11865;\n                    vec3 param_37 = f0;\n                    float param_38 = _12034;\n                    float param_39 = _11836;\n                    float param_40 = _11849;\n                    float param_41 = _12012;\n                    vec3 area = fa_area_shade(param_32, param_33, param_34, param_35, param_36, param_37, param_38, param_39, param_40, param_41);\n                    if (_11888.on)\n                    {\n                        FaLayers param_42 = _11888;\n                        vec3 param_43 = area;\n                        int param_44 = _11923;\n                        vec3 param_45 = _11825;\n                        vec3 param_46 = _11747;\n                        vec3 param_47 = _11998.direction;\n                        float param_48 = _11849;\n                        float param_49 = _12012;\n                        area = fa_area_layers(param_42, param_43, param_44, param_45, param_46, param_47, param_48, param_49);\n                    }\n                    lit += area;\n                }\n                else\n                {\n                    if (_11888.on)\n                    {\n                        FaLayers param_50 = _11888;\n                        vec3 param_51 = _11865;\n                        vec3 param_52 = f0;\n                        vec3 param_53 = _11825;\n                        vec3 param_54 = _11747;\n                        vec3 param_55 = _11998.direction;\n                        vec3 param_56 = _12017;\n                        float param_57 = _12006;\n                        float param_58 = _11849;\n                        float param_59 = _12022;\n                        float param_60 = _12027;\n                        float param_61 = _11840;\n                        float param_62 = _11844;\n                        int param_63 = _11923;\n                        lit += (fa_layers_light(param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62) * ((fa_light_rgb(param_63) * fa_light_tint) * _12012));\n                    }\n                    else\n                    {\n                        float _12136 = ((_12022 * _12022) * (_11844 - 1.0)) + 1.0;\n                        int param_64 = _11923;\n                        lit += (((_11865 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _12027, 5.0))) * (((_11844 / ((3.1415927410125732421875 * _12136) * _12136)) * (0.5 / max(mix((2.0 * _12006) * _11849, _12006 + _11849, _11840), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _12006))) * (fa_light_rgb(param_64) * fa_light_tint)) * (_12006 * _12012));\n                    }\n                }\n                if (_11936 && (!fa_light_is_area))\n                {\n                    float _12204 = clamp(-_12005, 0.0, 1.0);\n                    if (_12204 > 0.0)\n                    {\n                        int param_65 = _11923;\n                        lit += (((_11865 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_65) * fa_light_tint)) * (((_12012 * _12204) * pow(clamp(dot(_11747, -_11998.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                    }\n                }\n            }\n            FaLayers param_66 = _11888;\n            vec3 param_67 = _11825;\n            vec3 param_68 = _11747;\n            vec3 param_69 = f0;\n            float param_70 = _11836;\n            float param_71 = _12676;\n            lit += fa_layers_ibl(param_66, param_67, param_68, param_69, param_70, param_71);\n            if (_11856 > 0.0)\n            {\n                float _12265;\n                if (_11888.on)\n                {\n                    _12265 = _11888.f90;\n                }\n                else\n                {\n                    _12265 = 1.0;\n                }\n                float _12273;\n                if (_11888.on)\n                {\n                    _12273 = _11888.base_scale;\n                }\n                else\n                {\n                    _12273 = 1.0;\n                }\n                Surface param_72 = Surface(_12671, _12672, _12673, _12674, _12675, _12676, _12677, _12678, _12679, _12680, _12681, _12682, _12683, _12684, _12685, _12686, _12687, _12688, _12689, _12690, _12691, _12692, _12693, _12694, _12695, _12696);\n                vec3 param_73 = _11825;\n                vec3 param_74 = _11747;\n                float param_75 = _11836;\n                vec3 param_76 = f0;\n                float param_77 = _12265;\n                float param_78 = _12273;\n                float param_79 = _11856;\n                float param_80 = fa_tr_blend;\n                vec3 _12297 = fa_transmitted(param_72, param_73, param_74, param_75, param_76, param_77, param_78, param_79, param_80);\n                fa_tr_blend = param_80;\n                lit += _12297;\n            }\n            result = lit;\n        }\n    }\n    if (!_11718)\n    {\n        result += _12677;\n    }\n    vec3 param_81 = result;\n    vec3 param_82 = fa_world_pos;\n    result = fa_shadow_debug(param_81, param_82);\n    bool _12318 = fa_mesh_fs_params[7].w > 0.0;\n    bool _12325;\n    if (!_12318)\n    {\n        _12325 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _12325 = _12318;\n    }\n    if (_12325)\n    {\n        bool _12341;\n        if (_11726)\n        {\n            _12341 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _12341 = _11726;\n        }\n        vec4 _12342;\n        if (_12341)\n        {\n            _12342 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _12342 = fa_mesh_fs_params[0];\n        }\n        vec3 _12352 = fa_world_pos - _12342.xyz;\n        float _12358 = dot(_12352, fa_mesh_fs_params[9].xyz);\n        bool _12362 = fa_mesh_fs_params[9].w > 0.5;\n        float _12363;\n        if (_12362)\n        {\n            _12363 = _12358;\n        }\n        else\n        {\n            _12363 = length(_12352);\n        }\n        float _12375 = _12363 - fa_mesh_fs_params[8].x;\n        if (_12375 > 0.0)\n        {\n            float _12384 = fa_mesh_fs_params[7].w * _12375;\n            float tau = _12384 * _12384;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _12400;\n                if (_12362)\n                {\n                    _12400 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _12358);\n                }\n                else\n                {\n                    bool _12420;\n                    if (_11726)\n                    {\n                        _12420 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _12420 = _11726;\n                    }\n                    vec4 _12421;\n                    if (_12420)\n                    {\n                        _12421 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _12421 = fa_mesh_fs_params[0];\n                    }\n                    _12400 = _12421.y;\n                }\n                float _12440 = mix(_12400, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _12363, 0.0, 1.0));\n                float _12444 = fa_world_pos.y - _12440;\n                float _12449 = _12440 - fa_mesh_fs_params[8].z;\n                float _12454 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _12457 = _12449 <= 0.0;\n                bool _12458 = !_12457;\n                bool _12464;\n                if (_12458)\n                {\n                    _12464 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12464 = _12457;\n                }\n                float _12465;\n                if (_12464)\n                {\n                    _12465 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _12465 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _12449, 80.0));\n                }\n                bool _12492;\n                if (_12458)\n                {\n                    _12492 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12492 = _12457;\n                }\n                float _12493;\n                if (_12492)\n                {\n                    _12493 = fa_mesh_fs_params[8].y * _12449;\n                }\n                else\n                {\n                    _12493 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12449, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _12518 = _12454 <= 0.0;\n                bool _12525;\n                if (!_12518)\n                {\n                    _12525 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _12525 = _12518;\n                }\n                float _12526;\n                if (_12525)\n                {\n                    _12526 = fa_mesh_fs_params[8].y * _12454;\n                }\n                else\n                {\n                    _12526 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _12454, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _12553;\n                if (abs(_12444) < 0.001000000047497451305389404296875)\n                {\n                    _12553 = _12465;\n                }\n                else\n                {\n                    _12553 = (_12526 - _12493) / _12444;\n                }\n                tau += (_12375 * max(_12553, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_12363 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _12606 = 1.0 - fa_tr_blend;\n        result /= vec3(_12606);\n        _12672 *= _12606;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_83 = result;\n        vec3 _12623 = fa_retro_depth(param_83);\n        result = _12623;\n    }\n    fa_frag_color = vec4(result, _12672);\n}\n\n",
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
            "inst_name": "_64",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_274",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _450 = int(fa_skin[0].y);\n    return (_450 == (-2)) ? fa_anim_header : _450;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _460 = fa_morph_header();\n    if (_460 < 0)\n    {\n        return;\n    }\n    int param = _460;\n    vec4 _469 = fa_pal_texel(param);\n    int _475 = min(int(_469.x), 64);\n    int _479 = int(_469.y);\n    int _484 = max(int(_469.z), 1);\n    int _488 = int(_469.w);\n    int _491 = _488 & 1;\n    int _492 = 1 + _491;\n    int _496 = _492 + ((_488 >> 1) & 1);\n    if (gl_VertexID >= _479)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _536;\n    for (int i = 0; i < _475; i++)\n    {\n        int param_1 = (_460 + 1) + (i >> 1);\n        vec4 _531 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _536 = _531.xy;\n        }\n        else\n        {\n            _536 = _531.zw;\n        }\n        int _554 = ((int(_536.x) * _479) + gl_VertexID) * _496;\n        int param_2 = _554;\n        int param_3 = _484;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _536.y);\n        if (shading)\n        {\n            if (_491 != 0)\n            {\n                int param_4 = _554 + 1;\n                int param_5 = _484;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _536.y);\n            }\n            if ((_488 & 2) != 0)\n            {\n                int param_6 = _554 + _492;\n                int param_7 = _484;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _536.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _613 = tangent;\n    vec3 _615 = _613.xyz + dt;\n    tangent.x = _615.x;\n    tangent.y = _615.y;\n    tangent.z = _615.z;\n    bool _629;\n    if (shading)\n    {\n        _629 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _629 = shading;\n    }\n    if (_629)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_488 & 2) != 0)\n        {\n            vec4 _645 = tangent;\n            vec4 _647 = tangent;\n            vec4 _652 = tangent;\n            vec3 _654 = _652.xyz * inversesqrt(max(dot(_645.xyz, _647.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _654.x;\n            tangent.y = _654.y;\n            tangent.z = _654.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _323 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _327 = length(v.world_normal);\n    if ((_323 <= 0.0) || (_327 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _353 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_327), 0.0);\n    vec2 _365 = (_353.xy * clip.w) - (clip.xy * _353.w);\n    float _370 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _365.x = _365.x * _370;\n    float _378 = length(_365);\n    if (_378 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _392 = ((_365 / vec2(_378)) * _323) * 2.0;\n        _392.x = _392.x / _370;\n        float _400 = clip.w;\n        vec4 _402 = clip;\n        vec2 _404 = _402.xy + (_392 * _400);\n        clip.x = _404.x;\n        clip.y = _404.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _104 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_104)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _104;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _686 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _868 = _686.world_pos;\n    fa_world_pos = _868;\n    fa_world_normal = _686.world_normal;\n    fa_world_tangent = _686.world_tangent;\n    fa_vertex_color = _686.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_868, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _686;\n        vec4 param_7 = clip;\n        vec3 param_8 = _868;\n        vec4 _728 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _728;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _739 = fa_retro_snap(param_9);\n    clip = _739;\n    vec2 param_10 = _686.uv;\n    vec4 param_11 = _739;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_96",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_304",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_447",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _165 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_165 >> 16) & 255), float((_165 >> 8) & 255), float(_165 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _424 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _424) & 65535u);\n    return float((weights[i >> 1] >> _424) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _471 = int(fa_skin[1].x);\n    if (_471 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _488 = uintBitsToFloat(weights[i]);\n            int _501 = base + ((int(joints[i]) + ((_488 < 0.0) ? 256 : 0)) * 3);\n            float _504 = abs(_488);\n            int param = _501;\n            r0 += (fa_pal_texel(param) * _504);\n            int param_1 = _501 + 1;\n            r1 += (fa_pal_texel(param_1) * _504);\n            int param_2 = _501 + 2;\n            r2 += (fa_pal_texel(param_2) * _504);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _471)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _555 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_555 == 0.0)\n            {\n                break;\n            }\n            int _566 = base + (param_6 * 3);\n            total += _555;\n            int param_7 = _566;\n            r0 += (fa_pal_texel(param_7) * _555);\n            int param_8 = _566 + 1;\n            r1 += (fa_pal_texel(param_8) * _555);\n            int param_9 = _566 + 2;\n            r2 += (fa_pal_texel(param_9) * _555);\n        }\n        if ((_471 < 8) && (total > 0.0))\n        {\n            vec4 _604 = vec4(total);\n            r0 /= _604;\n            r1 /= _604;\n            r2 /= _604;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _218 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _218, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _218), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _312 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _316 = length(v.world_normal);\n    if ((_312 <= 0.0) || (_316 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _342 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_316), 0.0);\n    vec2 _354 = (_342.xy * clip.w) - (clip.xy * _342.w);\n    float _359 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _354.x = _354.x * _359;\n    float _367 = length(_354);\n    if (_367 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _381 = ((_354 / vec2(_367)) * _312) * 2.0;\n        _381.x = _381.x / _359;\n        float _389 = clip.w;\n        vec4 _391 = clip;\n        vec2 _393 = _391.xy + (_381 * _389);\n        clip.x = _393.x;\n        clip.y = _393.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _678 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _855 = _678.world_pos;\n    fa_world_pos = _855;\n    fa_world_normal = _678.world_normal;\n    fa_world_tangent = _678.world_tangent;\n    fa_vertex_color = _678.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_855, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _678;\n        vec4 param_7 = clip;\n        vec3 param_8 = _855;\n        vec4 _720 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _720;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _731 = fa_retro_snap(param_9);\n    clip = _731;\n    vec2 param_10 = _678.uv;\n    vec4 param_11 = _731;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _813 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _813;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_293",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_458",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _709 = int(fa_skin[0].y);\n    return (_709 == (-2)) ? fa_anim_header : _709;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _719 = fa_morph_header();\n    if (_719 < 0)\n    {\n        return;\n    }\n    int param = _719;\n    vec4 _728 = fa_pal_texel(param);\n    int _734 = min(int(_728.x), 64);\n    int _738 = int(_728.y);\n    int _743 = max(int(_728.z), 1);\n    int _747 = int(_728.w);\n    int _750 = _747 & 1;\n    int _751 = 1 + _750;\n    int _755 = _751 + ((_747 >> 1) & 1);\n    if (gl_VertexID >= _738)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _795;\n    for (int i = 0; i < _734; i++)\n    {\n        int param_1 = (_719 + 1) + (i >> 1);\n        vec4 _790 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _795 = _790.xy;\n        }\n        else\n        {\n            _795 = _790.zw;\n        }\n        int _813 = ((int(_795.x) * _738) + gl_VertexID) * _755;\n        int param_2 = _813;\n        int param_3 = _743;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _795.y);\n        if (shading)\n        {\n            if (_750 != 0)\n            {\n                int param_4 = _813 + 1;\n                int param_5 = _743;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _795.y);\n            }\n            if ((_747 & 2) != 0)\n            {\n                int param_6 = _813 + _751;\n                int param_7 = _743;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _795.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _872 = tangent;\n    vec3 _874 = _872.xyz + dt;\n    tangent.x = _874.x;\n    tangent.y = _874.y;\n    tangent.z = _874.z;\n    bool _888;\n    if (shading)\n    {\n        _888 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _888 = shading;\n    }\n    if (_888)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_747 & 2) != 0)\n        {\n            vec4 _904 = tangent;\n            vec4 _906 = tangent;\n            vec4 _911 = tangent;\n            vec3 _913 = _911.xyz * inversesqrt(max(dot(_904.xyz, _906.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _913.x;\n            tangent.y = _913.y;\n            tangent.z = _913.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _450 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _450) & 65535u);\n    return float((weights[i >> 1] >> _450) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _497 = int(fa_skin[1].x);\n    if (_497 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _514 = uintBitsToFloat(weights[i]);\n            int _527 = base + ((int(joints[i]) + ((_514 < 0.0) ? 256 : 0)) * 3);\n            float _530 = abs(_514);\n            int param = _527;\n            r0 += (fa_pal_texel(param) * _530);\n            int param_1 = _527 + 1;\n            r1 += (fa_pal_texel(param_1) * _530);\n            int param_2 = _527 + 2;\n            r2 += (fa_pal_texel(param_2) * _530);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _497)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _581 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_581 == 0.0)\n            {\n                break;\n            }\n            int _592 = base + (param_6 * 3);\n            total += _581;\n            int param_7 = _592;\n            r0 += (fa_pal_texel(param_7) * _581);\n            int param_8 = _592 + 1;\n            r1 += (fa_pal_texel(param_8) * _581);\n            int param_9 = _592 + 2;\n            r2 += (fa_pal_texel(param_9) * _581);\n        }\n        if ((_497 < 8) && (total > 0.0))\n        {\n            vec4 _630 = vec4(total);\n            r0 /= _630;\n            r1 /= _630;\n            r2 /= _630;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _338 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _342 = length(v.world_normal);\n    if ((_338 <= 0.0) || (_342 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _368 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_342), 0.0);\n    vec2 _380 = (_368.xy * clip.w) - (clip.xy * _368.w);\n    float _385 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _380.x = _380.x * _385;\n    float _393 = length(_380);\n    if (_393 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _407 = ((_380 / vec2(_393)) * _338) * 2.0;\n        _407.x = _407.x / _385;\n        float _415 = clip.w;\n        vec4 _417 = clip;\n        vec2 _419 = _417.xy + (_407 * _415);\n        clip.x = _419.x;\n        clip.y = _419.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _945 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1137 = _945.world_pos;\n    fa_world_pos = _1137;\n    fa_world_normal = _945.world_normal;\n    fa_world_tangent = _945.world_tangent;\n    fa_vertex_color = _945.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1137, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _945;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1137;\n        vec4 _987 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _987;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _998 = fa_retro_snap(param_9);\n    clip = _998;\n    vec2 param_10 = _945.uv;\n    vec4 param_11 = _998;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1100 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1100;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_319",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_484",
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
            "inst_name": "_851",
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
            "inst_name": "_2575",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "stage": "vertex",
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
          },
          {
            "slot": 3,
            "stage": "fragment",
            "name": "fa_light_tex_fa_shadow_smp",
            "view_name": "fa_light_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 24,
            "sampler_slot": 1,
            "glsl_name": "fa_light_tex_fa_shadow_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 8,
            "stage": "fragment",
            "name": "fa_emissive_tex_fa_smp",
            "view_name": "fa_emissive_tex",
            "sampler_name": "fa_smp",
            "view_slot": 5,
            "sampler_slot": 0,
            "glsl_name": "fa_emissive_tex_fa_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _314 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _318 = length(v.world_normal);\n    if ((_314 <= 0.0) || (_318 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _344 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_318), 0.0);\n    vec2 _356 = (_344.xy * clip.w) - (clip.xy * _344.w);\n    float _361 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _356.x = _356.x * _361;\n    float _369 = length(_356);\n    if (_369 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _383 = ((_356 / vec2(_369)) * _314) * 2.0;\n        _383.x = _383.x / _361;\n        float _391 = clip.w;\n        vec4 _393 = clip;\n        vec2 _395 = _393.xy + (_383 * _391);\n        clip.x = _395.x;\n        clip.y = _395.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _464;\n    if (has_prev)\n    {\n        _464 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _464 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _479 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _743 = _479.world_pos;\n    mat4 _482 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _489 = vec4(_743, 1.0);\n    fa_world_pos = _743;\n    fa_world_normal = _479.world_normal;\n    fa_world_tangent = _479.world_tangent;\n    fa_vertex_color = _479.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _489;\n    vec3 seen = _743;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _479;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _524 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _524;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _529 = fa_retro_snap(param_9);\n    clip = _529;\n    vec2 param_10 = _479.uv;\n    vec4 param_11 = _529;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_482 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_482[0].x, _482[1].x, _482[2].x);\n    fa_pre_r1 = vec3(_482[0].y, _482[1].y, _482[2].y);\n    fa_pre_r2 = vec3(_482[0].z, _482[1].z, _482[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_464)\n    {\n        vec4 _593 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _489).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_743 + (fa_prev_model() * _593).xyz) - (model * _593).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _975 = base_t;\n    _975.x = _258.x;\n    _975.y = _258.y;\n    _975.z = _258.z;\n    base_t = _975;\n    vec4 _274 = (_975 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _918 = i.world_normal;\n    vec2 _941 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _941 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _983 = _337;\n            _983.x = _339.x;\n            _983.y = _339.y;\n            m = _983;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _983;\n            _918 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _986 = mrt;\n    _986.x = _370.x;\n    _986.y = _370.y;\n    _986.z = _370.z;\n    mrt = _986;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _923 = fa_mesh_fs_params[20].x;\n    float _924 = fa_mesh_fs_params[20].y;\n    float _927 = fa_mesh_fs_params[20].z;\n    float _926 = fa_mesh_fs_params[21].w;\n    float _929 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _923 *= _414.y;\n            _924 *= _414.z;\n            _926 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _927 *= mrt.x;\n            _929 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _918, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _923, _924, fa_mesh_fs_params[21].xyz, _926, _927, fa_mesh_fs_params[20].w, _929, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _941);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _789 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _789 = -_789;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _789, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_82",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_295",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_460",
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
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          }
        ],
        "samplers": [
          {
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _476 = int(fa_skin[0].y);\n    return (_476 == (-2)) ? fa_anim_header : _476;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _486 = fa_morph_header();\n    if (_486 < 0)\n    {\n        return;\n    }\n    int param = _486;\n    vec4 _495 = fa_pal_texel(param);\n    int _501 = min(int(_495.x), 64);\n    int _505 = int(_495.y);\n    int _510 = max(int(_495.z), 1);\n    int _514 = int(_495.w);\n    int _517 = _514 & 1;\n    int _518 = 1 + _517;\n    int _522 = _518 + ((_514 >> 1) & 1);\n    if (gl_VertexID >= _505)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _562;\n    for (int i = 0; i < _501; i++)\n    {\n        int param_1 = (_486 + 1) + (i >> 1);\n        vec4 _557 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _562 = _557.xy;\n        }\n        else\n        {\n            _562 = _557.zw;\n        }\n        int _580 = ((int(_562.x) * _505) + gl_VertexID) * _522;\n        int param_2 = _580;\n        int param_3 = _510;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _562.y);\n        if (shading)\n        {\n            if (_517 != 0)\n            {\n                int param_4 = _580 + 1;\n                int param_5 = _510;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _562.y);\n            }\n            if ((_514 & 2) != 0)\n            {\n                int param_6 = _580 + _518;\n                int param_7 = _510;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _562.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _639 = tangent;\n    vec3 _641 = _639.xyz + dt;\n    tangent.x = _641.x;\n    tangent.y = _641.y;\n    tangent.z = _641.z;\n    bool _655;\n    if (shading)\n    {\n        _655 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _655 = shading;\n    }\n    if (_655)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_514 & 2) != 0)\n        {\n            vec4 _671 = tangent;\n            vec4 _673 = tangent;\n            vec4 _678 = tangent;\n            vec3 _680 = _678.xyz * inversesqrt(max(dot(_671.xyz, _673.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _680.x;\n            tangent.y = _680.y;\n            tangent.z = _680.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _349 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _353 = length(v.world_normal);\n    if ((_349 <= 0.0) || (_353 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _379 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_353), 0.0);\n    vec2 _391 = (_379.xy * clip.w) - (clip.xy * _379.w);\n    float _396 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _391.x = _391.x * _396;\n    float _404 = length(_391);\n    if (_404 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _418 = ((_391 / vec2(_404)) * _349) * 2.0;\n        _418.x = _418.x / _396;\n        float _426 = clip.w;\n        vec4 _428 = clip;\n        vec2 _430 = _428.xy + (_418 * _426);\n        clip.x = _430.x;\n        clip.y = _430.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _707 = fa_pal_texel(param);\n    int _712 = min(int(_707.x), 64);\n    int _716 = int(_707.y);\n    int _721 = max(int(_707.z), 1);\n    int _725 = int(_707.w);\n    int _733 = (1 + (_725 & 1)) + ((_725 >> 1) & 1);\n    if (gl_VertexID >= _716)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _764;\n    for (int i = 0; i < _712; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _759 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _764 = _759.xy;\n        }\n        else\n        {\n            _764 = _759.zw;\n        }\n        int param_2 = ((int(_764.x) * _716) + gl_VertexID) * _733;\n        int param_3 = _721;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _764.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _800 = int(fa_skin[0].z);\n    int hp = _800;\n    if (_800 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _913;\n    if (has_prev)\n    {\n        _913 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _913 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _928 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1214 = _928.world_pos;\n    mat4 _931 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _938 = vec4(_1214, 1.0);\n    fa_world_pos = _1214;\n    fa_world_normal = _928.world_normal;\n    fa_world_tangent = _928.world_tangent;\n    fa_vertex_color = _928.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _938;\n    vec3 seen = _1214;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _928;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _973 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _973;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _978 = fa_retro_snap(param_9);\n    clip = _978;\n    vec2 param_10 = _928.uv;\n    vec4 param_11 = _978;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_931 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_931[0].x, _931[1].x, _931[2].x);\n    fa_pre_r1 = vec3(_931[0].y, _931[1].y, _931[2].y);\n    fa_pre_r2 = vec3(_931[0].z, _931[1].z, _931[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_913)\n    {\n        vec4 _1041 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _938).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1214 + (fa_prev_model() * _1041).xyz) - (model * _1041).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_119",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_330",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_473",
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
            "inst_name": "_909",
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
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _453 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _453) & 65535u);\n    return float((weights[i >> 1] >> _453) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _499 = int(fa_skin[1].x);\n    if (_499 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _516 = uintBitsToFloat(weights[i]);\n            int _529 = base + ((int(joints[i]) + ((_516 < 0.0) ? 256 : 0)) * 3);\n            float _532 = abs(_516);\n            int param = _529;\n            r0 += (fa_pal_texel(param) * _532);\n            int param_1 = _529 + 1;\n            r1 += (fa_pal_texel(param_1) * _532);\n            int param_2 = _529 + 2;\n            r2 += (fa_pal_texel(param_2) * _532);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _499)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _583 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_583 == 0.0)\n            {\n                break;\n            }\n            int _594 = base + (param_6 * 3);\n            total += _583;\n            int param_7 = _594;\n            r0 += (fa_pal_texel(param_7) * _583);\n            int param_8 = _594 + 1;\n            r1 += (fa_pal_texel(param_8) * _583);\n            int param_9 = _594 + 2;\n            r2 += (fa_pal_texel(param_9) * _583);\n        }\n        if ((_499 < 8) && (total > 0.0))\n        {\n            vec4 _632 = vec4(total);\n            r0 /= _632;\n            r1 /= _632;\n            r2 /= _632;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _341 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _345 = length(v.world_normal);\n    if ((_341 <= 0.0) || (_345 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _371 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_345), 0.0);\n    vec2 _383 = (_371.xy * clip.w) - (clip.xy * _371.w);\n    float _388 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _383.x = _383.x * _388;\n    float _396 = length(_383);\n    if (_396 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _410 = ((_383 / vec2(_396)) * _341) * 2.0;\n        _410.x = _410.x / _388;\n        float _418 = clip.w;\n        vec4 _420 = clip;\n        vec2 _422 = _420.xy + (_410 * _418);\n        clip.x = _422.x;\n        clip.y = _422.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _118 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_118)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _118;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _717 = int(fa_skin[1].x);\n    if (_717 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _734 = uintBitsToFloat(weights[i]);\n            int _746 = base + ((int(joints[i]) + ((_734 < 0.0) ? 256 : 0)) * 3);\n            float _749 = abs(_734);\n            int param = _746;\n            r0 += (fa_prev_pal_texel(param) * _749);\n            int param_1 = _746 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _749);\n            int param_2 = _746 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _749);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _717)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _800 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_800 == 0.0)\n            {\n                break;\n            }\n            int _811 = base + (param_6 * 3);\n            total += _800;\n            int param_7 = _811;\n            r0 += (fa_prev_pal_texel(param_7) * _800);\n            int param_8 = _811 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _800);\n            int param_9 = _811 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _800);\n        }\n        if ((_717 < 8) && (total > 0.0))\n        {\n            vec4 _849 = vec4(total);\n            r0 /= _849;\n            r1 /= _849;\n            r2 /= _849;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1171 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1171;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _971;\n    if (has_prev)\n    {\n        _971 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _971 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _986 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1276 = _986.world_pos;\n    mat4 _989 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _996 = vec4(_1276, 1.0);\n    fa_world_pos = _1276;\n    fa_world_normal = _986.world_normal;\n    fa_world_tangent = _986.world_tangent;\n    fa_vertex_color = _986.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _996;\n    vec3 seen = _1276;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _986;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1031 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1031;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1036 = fa_retro_snap(param_9);\n    clip = _1036;\n    vec2 param_10 = _986.uv;\n    vec4 param_11 = _1036;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_989 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_989[0].x, _989[1].x, _989[2].x);\n    fa_pre_r1 = vec3(_989[0].y, _989[1].y, _989[2].y);\n    fa_pre_r2 = vec3(_989[0].z, _989[1].z, _989[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_971)\n    {\n        vec4 _1100 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _996).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1276 + (fa_prev_model() * _1100).xyz) - (model * _1100).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1231 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1231;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_322",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_487",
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
            "inst_name": "_967",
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
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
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
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_outlineMask_fa_vs_outlineMask_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _959 = int(fa_skin[0].y);\n    return (_959 == (-2)) ? fa_anim_header : _959;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _969 = fa_morph_header();\n    if (_969 < 0)\n    {\n        return;\n    }\n    int param = _969;\n    vec4 _978 = fa_pal_texel(param);\n    int _984 = min(int(_978.x), 64);\n    int _988 = int(_978.y);\n    int _993 = max(int(_978.z), 1);\n    int _997 = int(_978.w);\n    int _1000 = _997 & 1;\n    int _1001 = 1 + _1000;\n    int _1005 = _1001 + ((_997 >> 1) & 1);\n    if (gl_VertexID >= _988)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _1045;\n    for (int i = 0; i < _984; i++)\n    {\n        int param_1 = (_969 + 1) + (i >> 1);\n        vec4 _1040 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1045 = _1040.xy;\n        }\n        else\n        {\n            _1045 = _1040.zw;\n        }\n        int _1063 = ((int(_1045.x) * _988) + gl_VertexID) * _1005;\n        int param_2 = _1063;\n        int param_3 = _993;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1045.y);\n        if (shading)\n        {\n            if (_1000 != 0)\n            {\n                int param_4 = _1063 + 1;\n                int param_5 = _993;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _1045.y);\n            }\n            if ((_997 & 2) != 0)\n            {\n                int param_6 = _1063 + _1001;\n                int param_7 = _993;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _1045.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1122 = tangent;\n    vec3 _1124 = _1122.xyz + dt;\n    tangent.x = _1124.x;\n    tangent.y = _1124.y;\n    tangent.z = _1124.z;\n    bool _1138;\n    if (shading)\n    {\n        _1138 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1138 = shading;\n    }\n    if (_1138)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_997 & 2) != 0)\n        {\n            vec4 _1154 = tangent;\n            vec4 _1156 = tangent;\n            vec4 _1161 = tangent;\n            vec3 _1163 = _1161.xyz * inversesqrt(max(dot(_1154.xyz, _1156.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1163.x;\n            tangent.y = _1163.y;\n            tangent.z = _1163.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _484 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _484) & 65535u);\n    return float((weights[i >> 1] >> _484) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _530 = int(fa_skin[1].x);\n    if (_530 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _547 = uintBitsToFloat(weights[i]);\n            int _560 = base + ((int(joints[i]) + ((_547 < 0.0) ? 256 : 0)) * 3);\n            float _563 = abs(_547);\n            int param = _560;\n            r0 += (fa_pal_texel(param) * _563);\n            int param_1 = _560 + 1;\n            r1 += (fa_pal_texel(param_1) * _563);\n            int param_2 = _560 + 2;\n            r2 += (fa_pal_texel(param_2) * _563);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _530)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _614 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_614 == 0.0)\n            {\n                break;\n            }\n            int _625 = base + (param_6 * 3);\n            total += _614;\n            int param_7 = _625;\n            r0 += (fa_pal_texel(param_7) * _614);\n            int param_8 = _625 + 1;\n            r1 += (fa_pal_texel(param_8) * _614);\n            int param_9 = _625 + 2;\n            r2 += (fa_pal_texel(param_9) * _614);\n        }\n        if ((_530 < 8) && (total > 0.0))\n        {\n            vec4 _663 = vec4(total);\n            r0 /= _663;\n            r1 /= _663;\n            r2 /= _663;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, inout vec4 clip, vec3 world)\n{\n    float _372 = max(fa_material_vs[1].x, 0.0) * textureLod(fa_vs_outlineMask_fa_vs_outlineMask_smp, v.uv, 0.0).y;\n    float _376 = length(v.world_normal);\n    if ((_372 <= 0.0) || (_376 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    vec4 _402 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(v.world_normal / vec3(_376), 0.0);\n    vec2 _414 = (_402.xy * clip.w) - (clip.xy * _402.w);\n    float _419 = max(fa_mesh_vs_params[11].y, 0.001000000047497451305389404296875);\n    _414.x = _414.x * _419;\n    float _427 = length(_414);\n    if (_427 > 9.9999999392252902907785028219223e-09)\n    {\n        vec2 _441 = ((_414 / vec2(_427)) * _372) * 2.0;\n        _441.x = _441.x / _419;\n        float _449 = clip.w;\n        vec4 _451 = clip;\n        vec2 _453 = _451.xy + (_441 * _449);\n        clip.x = _453.x;\n        clip.y = _453.y;\n    }\n    return clip;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _149 = fa_mesh_vs_params[11].x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        vec2 _170 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        vec2 _186 = (floor(((_171.xy / vec2(_174)) * _170) + vec2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _198;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _748 = int(fa_skin[1].x);\n    if (_748 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _765 = uintBitsToFloat(weights[i]);\n            int _777 = base + ((int(joints[i]) + ((_765 < 0.0) ? 256 : 0)) * 3);\n            float _780 = abs(_765);\n            int param = _777;\n            r0 += (fa_prev_pal_texel(param) * _780);\n            int param_1 = _777 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _780);\n            int param_2 = _777 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _780);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _748)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _831 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_831 == 0.0)\n            {\n                break;\n            }\n            int _842 = base + (param_6 * 3);\n            total += _831;\n            int param_7 = _842;\n            r0 += (fa_prev_pal_texel(param_7) * _831);\n            int param_8 = _842 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _831);\n            int param_9 = _842 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _831);\n        }\n        if ((_748 < 8) && (total > 0.0))\n        {\n            vec4 _880 = vec4(total);\n            r0 /= _880;\n            r1 /= _880;\n            r2 /= _880;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1190 = fa_pal_texel(param);\n    int _1195 = min(int(_1190.x), 64);\n    int _1199 = int(_1190.y);\n    int _1204 = max(int(_1190.z), 1);\n    int _1208 = int(_1190.w);\n    int _1216 = (1 + (_1208 & 1)) + ((_1208 >> 1) & 1);\n    if (gl_VertexID >= _1199)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1247;\n    for (int i = 0; i < _1195; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1242 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1247 = _1242.xy;\n        }\n        else\n        {\n            _1247 = _1242.zw;\n        }\n        int param_2 = ((int(_1247.x) * _1199) + gl_VertexID) * _1216;\n        int param_3 = _1204;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1247.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1283 = int(fa_skin[0].z);\n    int hp = _1283;\n    if (_1283 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1590 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1590) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1391;\n    if (has_prev)\n    {\n        _1391 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1391 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1406 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1713 = _1406.world_pos;\n    mat4 _1409 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1416 = vec4(_1713, 1.0);\n    fa_world_pos = _1713;\n    fa_world_normal = _1406.world_normal;\n    fa_world_tangent = _1406.world_tangent;\n    fa_vertex_color = _1406.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1416;\n    vec3 seen = _1713;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1406;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1451 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1451;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1456 = fa_retro_snap(param_9);\n    clip = _1456;\n    vec2 param_10 = _1406.uv;\n    vec4 param_11 = _1456;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1409 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1409[0].x, _1409[1].x, _1409[2].x);\n    fa_pre_r1 = vec3(_1409[0].y, _1409[1].y, _1409[2].y);\n    fa_pre_r2 = vec3(_1409[0].z, _1409[1].z, _1409[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1391)\n    {\n        vec4 _1519 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1416).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1713 + (fa_prev_model() * _1519).xyz) - (model * _1519).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1672 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1672;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_143",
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
            "slot": 4,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_material_vs",
            "inst_name": "_353",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 2,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 3,
            "stage": "vertex",
            "size": 32,
            "struct_name": "fa_skin",
            "inst_name": "_518",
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
            "inst_name": "_1387",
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
            "inst_name": "_199",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_outlineMask",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_outlineMask_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_outlineMask_fa_vs_outlineMask_smp",
            "view_name": "fa_vs_outlineMask",
            "sampler_name": "fa_vs_outlineMask_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_outlineMask_fa_vs_outlineMask_smp"
          },
          {
            "slot": 3,
            "stage": "vertex",
            "name": "fa_prev_pal_tex_fa_pal_smp",
            "view_name": "fa_prev_pal_tex",
            "sampler_name": "fa_pal_smp",
            "view_slot": 29,
            "sampler_slot": 11,
            "glsl_name": "fa_prev_pal_tex_fa_pal_smp"
          },
          {
            "slot": 4,
            "stage": "fragment",
            "name": "fa_tex_fa_smp",
            "view_name": "fa_tex",
            "sampler_name": "fa_smp",
            "view_slot": 0,
            "sampler_slot": 0,
            "glsl_name": "fa_tex_fa_smp"
          },
          {
            "slot": 5,
            "stage": "fragment",
            "name": "fa_normal_tex_fa_smp",
            "view_name": "fa_normal_tex",
            "sampler_name": "fa_smp",
            "view_slot": 2,
            "sampler_slot": 0,
            "glsl_name": "fa_normal_tex_fa_smp"
          },
          {
            "slot": 6,
            "stage": "fragment",
            "name": "fa_mr_tex_fa_smp",
            "view_name": "fa_mr_tex",
            "sampler_name": "fa_smp",
            "view_slot": 3,
            "sampler_slot": 0,
            "glsl_name": "fa_mr_tex_fa_smp"
          },
          {
            "slot": 7,
            "stage": "fragment",
            "name": "fa_occlusion_tex_fa_smp",
            "view_name": "fa_occlusion_tex",
            "sampler_name": "fa_smp",
            "view_slot": 4,
            "sampler_slot": 0,
            "glsl_name": "fa_occlusion_tex_fa_smp"
          },
          {
            "slot": 8,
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
  },
  "outline": true
}
