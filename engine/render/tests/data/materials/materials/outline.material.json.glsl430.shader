{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "9824fa8f210a408f25a2c63768e190f9eae3ffcf5670ed42c235fb5055640b49",
  "slang": "glsl430",
  "params": [
    "outlineColor",
    "outlineWidth"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _146 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_146 >> 16) & 255), float((_146 >> 8) & 255), float(_146 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _195 = cross(model[1].xyz, model[2].xyz);\n    float _199 = (dot(model[0].xyz, _195) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_195 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _199, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _199), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _277 = max(fa_material_vs[1].x, 0.0);\n    float _281 = length(v.world_normal);\n    if ((_277 <= 0.0) || (_281 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_281)) * _277);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _73 = fa_mesh_vs_params[11].x > 0.0;\n    bool _80;\n    if (_73)\n    {\n        _80 = p.w > 0.0;\n    }\n    else\n    {\n        _80 = _73;\n    }\n    if (_80)\n    {\n        vec2 _94 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _95 = p;\n        float _98 = p.w;\n        float _109 = p.w;\n        vec2 _110 = (floor(((_95.xy / vec2(_98)) * _94) + vec2(0.5)) / _94) * _109;\n        p.x = _110.x;\n        p.y = _110.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _122;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _122 = uv * p.w;\n    }\n    else\n    {\n        _122 = uv;\n    }\n    return _122;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _328 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _492 = _328.world_pos;\n    fa_world_pos = _492;\n    fa_world_normal = _328.world_normal;\n    fa_world_tangent = _328.world_tangent;\n    fa_vertex_color = _328.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_492, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _328;\n        vec4 param_7 = clip;\n        vec3 param_8 = _492;\n        vec4 _370 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _370;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _381 = fa_retro_snap(param_9);\n    clip = _381;\n    vec2 param_10 = _328.uv;\n    vec4 param_11 = _381;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5117[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8311;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8311 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8311 = uv;\n    }\n    return _8311;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1683 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1722 = vec4(world_pos, 1.0);\n    float _1728 = dot(fa_mesh_fs_params[16], _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1750 = vec2(dot(fa_mesh_fs_params[14], _1722), dot(fa_mesh_fs_params[15], _1722)) / vec2(_1728);\n    int _1754 = int(fa_mesh_fs_params[18].x);\n    int _1758 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1754 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1834 = fa_cluster_texel(param);\n    return ivec2(int(_1834.x), int(_1834.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7063 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7066 = fwidth(_7063);\n    bool _7069 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7076;\n    if (!_7069)\n    {\n        _7076 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7076 = _7069;\n    }\n    if (_7076)\n    {\n        fa_rt_slope = min(1.5 * _7066, 0.100000001490116119384765625 * _7063);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7092 = fa_cluster_lookup(param);\n    fa_cl_slot = _7092.x;\n    fa_cl_local = _7092.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8295 = fa_linear_to_srgb(param);\n        c = _8295;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8303 = fa_srgb_to_linear(param_1);\n            c = _8303;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _609;\n    if (i.front_facing)\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    vec3 _633 = normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    vec3 _660 = normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    vec3 _663;\n    if (i.front_facing)\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8457 = fa_tex_fix(param_2, param_3);\n    vec4 _11914 = base_t;\n    _11914.x = _8457.x;\n    _11914.y = _8457.y;\n    _11914.z = _8457.z;\n    base_t = _11914;\n    vec4 _8471 = (_11914 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11636 = i.world_normal;\n    vec2 _11659 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8506 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8506 * 2.0) - vec3(1.0);\n        bool _8513 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8520;\n        if (_8513)\n        {\n            _8520 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8520 = _8513;\n        }\n        if (_8520)\n        {\n            _11659 = m.xy;\n        }\n        else\n        {\n            vec3 _8529 = m;\n            vec2 _8531 = _8529.xy * fa_mesh_fs_params[6].x;\n            vec3 _11922 = _8529;\n            _11922.x = _8531.x;\n            _11922.y = _8531.y;\n            m = _11922;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11922;\n            _11636 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8561 = fa_tex_fix(param_12, param_13);\n    vec4 _11925 = mrt;\n    _11925.x = _8561.x;\n    _11925.y = _8561.y;\n    _11925.z = _8561.z;\n    mrt = _11925;\n    vec4 _8591 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8591.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8602 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8634 = fa_tex_fix(param_20, param_21);\n    float _11641 = fa_mesh_fs_params[20].x;\n    float _11642 = fa_mesh_fs_params[20].y;\n    float _11645 = fa_mesh_fs_params[20].z;\n    float _11644 = fa_mesh_fs_params[21].w;\n    float _11647 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11641 *= _8602.y;\n            _11642 *= _8602.z;\n            _11644 *= _8591.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11645 *= mrt.x;\n            _11647 *= mrt.w;\n        }\n    }\n    return Surface(_8471.xyz, _8471.w, _11636, clamp(fa_mesh_fs_params[5].x * _8561.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8561.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8602.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8634), _11641, _11642, fa_mesh_fs_params[21].xyz, _11644, _11645, fa_mesh_fs_params[20].w, _11647, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11659);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1914 = rect.zw - rect.xy;\n    vec2 _1918 = _1914 * atlas;\n    vec2 _1922 = ddx * _1918;\n    vec2 _1926 = ddy * _1918;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1914), clamp(0.5 * log2(max(max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1959 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    vec3 _1972 = dFdx(world_pos);\n    vec3 _1975 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1979 = fa_cluster_texel(param);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1993;\n    vec4 _1997 = fa_light_texel(param_1);\n    vec2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    vec4 _2009 = fa_light_texel(param_2);\n    float _2010 = _2009.x;\n    int _2016 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2020 = int(_1979.z);\n    vec3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        vec4 _2055 = fa_light_texel(param_4);\n        if (((int(_2055.w + 0.5) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        vec4 _2070 = fa_light_texel(param_5);\n        int param_6 = _2050 + 1;\n        vec4 _2075 = fa_light_texel(param_6);\n        int param_7 = _2050 + 2;\n        vec4 _2080 = fa_light_texel(param_7);\n        vec3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        vec3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        vec3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = clamp(dot(geo_normal, normalize(_2097)) * _2055.z, 0.0, 1.0);\n        if (_2138 <= 0.0)\n        {\n            continue;\n        }\n        float _2158 = (clamp((0.5 - abs(_2102)) * 10.0, 0.0, 1.0) * _2138) * _2055.x;\n        vec2 _2166 = vec2(_2088 + 0.5, 0.5 - _2095);\n        vec2 _2176 = vec2(dot(_2083, _1972), dot(_2090, _1972));\n        vec2 _2186 = vec2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        vec4 _2191 = fa_light_texel(param_8);\n        int param_9 = _2050 + 3;\n        vec4 _2196 = fa_light_texel(param_9);\n        int param_10 = _2050 + 4;\n        vec4 _2201 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            vec4 param_11 = _2196;\n            vec2 param_12 = _2166;\n            vec2 param_13 = _2000;\n            vec2 param_14 = _2176;\n            vec2 param_15 = _2186;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2010 > 0.5) && (_2010 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2237 = fa_dc_to_linear(param_16);\n                vec4 _11737 = tx;\n                _11737.x = _2237.x;\n                _11737.y = _2237.y;\n                _11737.z = _2237.z;\n                tx = _11737;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2158 * tex_a) * _2191.w, 0.0, 1.0)));\n        if (_2201.z > _2201.x)\n        {\n            vec4 param_17 = _2201;\n            vec2 param_18 = _2166;\n            vec2 param_19 = _2000;\n            vec2 param_20 = _2176;\n            vec2 param_21 = _2186;\n            vec4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2010 > 1.5)\n            {\n                vec3 param_22 = _2281.xyz;\n                vec3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            vec3 _2300 = (_2285 * 2.0) - vec3(1.0);\n            vec2 _2305 = _2300.xy * _2055.y;\n            vec3 _2327 = (normalize(_2083) * _2305.x) + (normalize(_2090) * _2305.y);\n            vec3 _2330 = normalize(normal);\n            normal = normalize(mix(_2330, normalize((_2330 * max(_2300.z, 0.0500000007450580596923828125)) + (_2327 - (_2330 * dot(_2330, _2327)))), vec3(clamp(_2158 * (_2211 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8963 = ix < org.x;\n    bool _8972;\n    if (!_8963)\n    {\n        _8972 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8972 = _8963;\n    }\n    bool _8980;\n    if (!_8972)\n    {\n        _8980 = iz < org.y;\n    }\n    else\n    {\n        _8980 = _8972;\n    }\n    bool _8989;\n    if (!_8980)\n    {\n        _8989 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8989 = _8980;\n    }\n    if (_8989)\n    {\n        return 0.0;\n    }\n    int _8999 = ((ix & 31) * 32) + (iz & 31);\n    int _9004 = base + (_8999 >> 2);\n    vec4 _9015 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9004 & 1023, _9004 >> 10), 0);\n    int _9018 = _8999 & 3;\n    float _9022;\n    if (_9018 == 0)\n    {\n        _9022 = _9015.x;\n    }\n    else\n    {\n        float _9030;\n        if (_9018 == 1)\n        {\n            _9030 = _9015.y;\n        }\n        else\n        {\n            float _9038;\n            if (_9018 == 2)\n            {\n                _9038 = _9015.z;\n            }\n            else\n            {\n                _9038 = _9015.w;\n            }\n            _9030 = _9038;\n        }\n        _9022 = _9030;\n    }\n    return float(y < (_9022 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9068 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9073 = _9068.xz - vec2(0.5);\n    vec2 _9076 = floor(_9073);\n    vec2 _9080 = _9073 - _9076;\n    int _9084 = int(_9076.x);\n    int _9088 = int(_9076.y);\n    int _9092 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9100 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9084;\n    int param_1 = _9088;\n    float _9108 = _9068.y;\n    float param_2 = _9108;\n    int param_3 = _9092;\n    ivec2 param_4 = _9100;\n    int _9116 = _9084 + 1;\n    int param_5 = _9116;\n    int param_6 = _9088;\n    float param_7 = _9108;\n    int param_8 = _9092;\n    ivec2 param_9 = _9100;\n    int _9130 = _9088 + 1;\n    int param_10 = _9084;\n    int param_11 = _9130;\n    float param_12 = _9108;\n    int param_13 = _9092;\n    ivec2 param_14 = _9100;\n    int param_15 = _9116;\n    int param_16 = _9130;\n    float param_17 = _9108;\n    int param_18 = _9092;\n    ivec2 param_19 = _9100;\n    float _9160 = _9080.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9160), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9160), _9080.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8750 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8760 = _8750 + vec3(dot(_8750, _8750.yzx + vec3(33.3300018310546875)));\n    return fract((_8760.x + _8760.y) * _8760.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8774 = floor(p);\n    vec2 _8777 = fract(p);\n    vec2 _8785 = (_8777 * _8777) * (vec2(3.0) - (_8777 * 2.0));\n    vec2 _8790 = mod(_8774, vec2(period));\n    vec2 _8797 = mod(_8774 + vec2(1.0), vec2(period));\n    vec2 param = _8790;\n    vec2 param_1 = vec2(_8797.x, _8790.y);\n    float _8809 = _8785.x;\n    vec2 param_2 = vec2(_8790.x, _8797.y);\n    vec2 param_3 = _8797;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8809), mix(fa_hash21(param_2), fa_hash21(param_3), _8809), _8785.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8852 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8852 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8860 = xz * 3.0;\n    vec2 _8866 = mod(floor(_8860), vec2(3840.0));\n    vec2 param = _8866 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8884 = fract(_8860) - vec2(0.5);\n    vec2 param_1 = _8866 + vec2(3.0);\n    vec2 param_2 = _8866 + vec2(29.0);\n    vec2 _8902 = _8884 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8866 + vec2(17.0);\n    float _8914 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8917 = length(_8902);\n    float _8922 = _8917 - (_8914 * 0.3499999940395355224609375);\n    return (_8902 / vec2(max(_8917, 9.9999997473787516355514526367188e-05))) * ((sin(_8922 * 70.0) * (((1.0 - _8914) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8922)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8884.x), abs(_8884.y))))) * _8852);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9176 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9176;\n    float _9180 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9180;\n    float _9184 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9184;\n    if (((_9176 <= 0.0) && (_9180 <= 0.0)) && (_9184 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9202 = 1.0 - fa_shelter(param);\n    float _9204 = wet;\n    float _9205 = _9204 * _9202;\n    wet = _9205;\n    float _9207 = snow;\n    float _9208 = _9207 * _9202;\n    snow = _9208;\n    float _9210 = pud;\n    float _9211 = _9210 * _9202;\n    pud = _9211;\n    if (((_9205 <= 0.0) && (_9208 <= 0.0)) && (_9211 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9226 = s.normal;\n    float _9230 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9226).y);\n    float _9233 = s.metallic;\n    float _9235 = 1.0 - clamp(_9233, 0.0, 1.0);\n    float _9239 = 1.0 - _9230;\n    float _9240 = wet * _9239;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9240) * _9235));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9240);\n    float _9263 = (0.300000011920928955078125 * _9240) * _9235;\n    if (_9263 > s.clearcoat)\n    {\n        s.clearcoat = _9263;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9276;\n    if (pud > 0.0)\n    {\n        _9276 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9276 = 0.0;\n    }\n    if (_9276 > 0.0)\n    {\n        vec2 _9294 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9294 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9294 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9327 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9276) * _9239;\n        if (_9327 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9327));\n            float _9342 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9342 > 0.0)\n            {\n                vec2 param_5 = _9294;\n                float param_6 = _9342;\n                float param_7 = fa_footprint;\n                vec2 _9354 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9354.x, 0.0, _9354.y) * _9327);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9327));\n            s.metallic *= (1.0 - _9327);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9327);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9327);\n            s.clearcoat = max(s.clearcoat, _9327);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9230 * 0.949999988079071044921875));\n    s.metallic *= _9239;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9230);\n    s.clearcoat *= _9239;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5042 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5050 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5053 = int(_5042);\n    int _5056 = int(_5050);\n    float _5066 = _5050 - float(_5056);\n    int _5121 = (_5053 * 9) + _5056;\n    int _5141 = ((_5053 + 1) * 9) + _5056;\n    return mix(mix(_5117[_5121], _5117[_5121 + 1], _5066), mix(_5117[_5141], _5117[_5141 + 1], _5066), _5042 - float(_5053));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11545 = false;\n    float _11546 = 1.0;\n    float _11547 = 1.0;\n    float _11548 = 1.0;\n    float _11549 = 0.0;\n    float _11550 = 0.0;\n    float _11551 = 0.0;\n    float _11552 = 0.0;\n    float _11554 = 1.0;\n    bool _11555 = false;\n    vec3 _11556 = vec3(0.0);\n    float _11557 = 1.0;\n    float _11558 = 1.0;\n    float _11559 = 1.0;\n    float _11560 = 0.0;\n    float _11561 = 0.0;\n    vec3 _11562 = vec3(1.0, 0.0, 0.0);\n    vec3 _11563 = vec3(0.0, 0.0, 1.0);\n    float _11564 = 1.0;\n    float _11565 = 1.0;\n    bool _11566 = false;\n    float _11567 = 0.0;\n    vec3 _11568 = vec3(1.0, 0.0, 0.0);\n    float _11569 = 0.0;\n    float _11570 = 0.0;\n    vec3 _11571 = vec3(1.0);\n    float _11572 = 0.0;\n    float _5201 = clamp(s.specular, 0.0, 1.0);\n    float _5205 = clamp(s.ior, 1.0, 3.0);\n    bool _5210 = (_5201 != 1.0) || (_5205 != 1.5);\n    bool _5219;\n    if (!_5210)\n    {\n        _5219 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5219 = _5210;\n    }\n    if (_5219)\n    {\n        float _5227 = (_5205 - 1.0) / (_5205 + 1.0);\n        f0 = mix(min(vec3(_5227 * _5227) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5201, s.albedo, vec3(metallic));\n        _11546 = mix(_5201, 1.0, metallic);\n        _11545 = true;\n    }\n    float _5254 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5254 > 0.0)\n    {\n        float _5262 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11549 = _5254;\n        _11550 = _5262;\n        float _5269 = _5262 * _5262;\n        _11551 = _5269;\n        _11552 = _5269 * _5269;\n        float _5281 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11554 = _5281;\n        _11547 = 1.0 - (_5254 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5281, 0.0, 1.0), 5.0))));\n        _11545 = true;\n    }\n    vec3 _5300 = max(s.sheen_color, vec3(0.0));\n    float _5309 = max(_5300.x, max(_5300.y, _5300.z));\n    if (_5309 > 0.0)\n    {\n        float _5317 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11555 = true;\n        _11556 = _5300;\n        _11557 = _5317;\n        _11558 = _5317 * _5317;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5317;\n        float _5334 = fa_sheen_albedo(param, param_1);\n        _11560 = _5334;\n        _11559 = 1.0 - min(_5309 * _5334, 1.0);\n        _11545 = true;\n    }\n    _11548 = _11547 * _11559;\n    float _5353 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5353 != 0.0)\n    {\n        vec3 _5368 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5368;\n        if (dot(_5368, _5368) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5380 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5380.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5380.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5380.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5384 = t;\n        vec3 _5385 = normalize(_5384);\n        t = _5385;\n        vec3 _5410 = normalize((_5385 * cos(s.anisotropy_rotation)) + ((cross(n, _5385) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11562 = _5410;\n        _11563 = cross(n, _5410);\n        float _5420 = roughness * roughness;\n        float _5426 = mix(_5420, 1.0, _5353 * _5353);\n        bool _5428 = _5353 > 0.0;\n        _11564 = _5428 ? _5426 : _5420;\n        _11565 = _5428 ? _5420 : _5426;\n        _11561 = _5353;\n        _11545 = true;\n    }\n    float _5445 = clamp(s.hair, 0.0, 1.0);\n    if (_5445 > 0.0)\n    {\n        vec3 _5460 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5460;\n        if (dot(_5460, _5460) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5471 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5471.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5471.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5471.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5475 = t_1;\n        vec3 _5476 = normalize(_5475);\n        t_1 = _5476;\n        vec3 _5485 = cross(n, _5476) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11568 = normalize((t_1 * s.hair_flow.x) + (_5485 * s.hair_flow.y));\n        }\n        else\n        {\n            _11568 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5485 * sin(s.anisotropy_rotation)));\n        }\n        _11566 = true;\n        _11567 = _5445;\n        _11569 = clamp(s.hair_shift, -1.0, 1.0);\n        _11570 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11571 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11572 = clamp(s.hair_wrap, 0.0, 1.0) * _5445;\n        _11545 = true;\n    }\n    return FaLayers(_11545, _11546, _11547, _11548, _11549, _11550, _11551, _11552, i.world_normal, _11554, _11555, _11556, _11557, _11558, _11559, _11560, _11561, _11562, _11563, _11564, _11565, _11566, _11567, _11568, _11569, _11570, _11571, _11572);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4197 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4197;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4853 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4858 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4853 > 0.0005000000237487256526947021484375)\n    {\n        if (_4858)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4853;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4853;\n        }\n    }\n    bool _4909 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4909)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4940 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4940)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4858 || _4909) || _4940)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4217 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4220 = _4217.x;\n    float _4222 = _4217.z;\n    vec2 e = vec2(_4220, _4222);\n    if (_4217.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4222)) * ((_4220 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4220)) * ((_4222 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9443 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9448 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9453 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9458 = fa_light_texel(param_3);\n    bool _9461 = _9458.z < 0.5;\n    bool _9469;\n    if (!_9461)\n    {\n        _9469 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9469 = _9461;\n    }\n    if (_9469)\n    {\n        return vec3(0.0);\n    }\n    float _9476 = max(_9443.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9479 = _9448.xyz;\n    vec3 _9483 = _9443.xyz;\n    vec3 _9487 = (fa_world_pos - _9483) / vec3(_9476);\n    vec3 _9496 = min(_9487 + vec3(0.5), (_9479 - vec3(0.5)) - _9487);\n    float _9505 = min(_9496.x, min(_9496.y, _9496.z));\n    if (!(_9505 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9520 = _9479 - vec3(1.0);\n    vec3 _9521 = clamp(_9487, vec3(0.0), _9520);\n    vec3 _9529 = min(floor(_9521), max(_9479 - vec3(2.0), vec3(0.0)));\n    vec3 _9533 = _9521 - _9529;\n    vec3 _9544 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9476));\n    int _9549 = int(_9453.y + 0.5);\n    float _9554 = 0.3257350027561187744140625 * n.y;\n    float _9558 = 0.3257350027561187744140625 * n.z;\n    float _9562 = 0.3257350027561187744140625 * n.x;\n    float _9569 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9576 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9585 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9592 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9605 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9612 = 8 + int(_9458.w);\n    float _9639;\n    float _9652;\n    float _9666;\n    for (int k = 0; k < _9612; k++)\n    {\n        float _9625 = float(k & 1);\n        float _9629 = float((k >> 1) & 1);\n        float _9633 = float((k >> 2) & 1);\n        if (_9625 > 0.5)\n        {\n            _9639 = _9533.x;\n        }\n        else\n        {\n            _9639 = 1.0 - _9533.x;\n        }\n        if (_9629 > 0.5)\n        {\n            _9652 = _9533.y;\n        }\n        else\n        {\n            _9652 = 1.0 - _9533.y;\n        }\n        if (_9633 > 0.5)\n        {\n            _9666 = _9533.z;\n        }\n        else\n        {\n            _9666 = 1.0 - _9533.z;\n        }\n        float _9676 = (_9639 * _9652) * _9666;\n        if (!(_9676 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9689 = min(_9529 + vec3(_9625, _9629, _9633), _9520);\n        int _9709 = int(((_9453.x + _9689.x) + (_9448.x * (_9689.y + (_9448.y * _9689.z)))) + 0.5);\n        vec2 _9724 = vec2(float(_9709 % _9549) * 10.0, 1024.0 + (float(_9709 / _9549) * 11.0));\n        vec2 param_4 = _9724 + vec2(9.5, 10.5);\n        vec4 _9732 = fa_gi_fetch(param_4);\n        bool _9735 = _9732.y < 0.5;\n        bool _9744;\n        if (!_9735)\n        {\n            _9744 = _9732.x > _9458.y;\n        }\n        else\n        {\n            _9744 = _9735;\n        }\n        if (_9744)\n        {\n            continue;\n        }\n        vec3 _9756 = _9544 - (_9483 + (_9689 * _9476));\n        float _9759 = length(_9756);\n        vec3 _9765 = _9756 / vec3(max(_9759, 9.9999997473787516355514526367188e-05));\n        float _9775 = max(9.9999997473787516355514526367188e-05, (dot(-_9765, n) + 1.0) * 0.5);\n        float w = _9676 * (_9775 * _9775);\n        vec3 param_5 = _9765;\n        vec2 param_6 = (_9724 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9794 = fa_gi_fetch(param_6);\n        float _9801 = _9759 / max(_9453.z, 9.9999997473787516355514526367188e-05);\n        float _9804 = _9794.x;\n        if (_9801 > _9804)\n        {\n            float _9817 = max(_9794.y - (_9804 * _9804), 0.0);\n            float _9822 = _9801 - _9804;\n            float _9831 = _9817 / max(_9817 + (_9822 * _9822), 9.9999999600419720025001879548654e-13);\n            w *= ((_9831 * _9831) * _9831);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9724 + vec2(0.5, 10.5);\n        vec2 param_8 = _9724 + vec2(1.5, 10.5);\n        vec2 param_9 = _9724 + vec2(2.5, 10.5);\n        vec2 param_10 = _9724 + vec2(3.5, 10.5);\n        vec2 param_11 = _9724 + vec2(4.5, 10.5);\n        vec2 param_12 = _9724 + vec2(5.5, 10.5);\n        vec2 param_13 = _9724 + vec2(6.5, 10.5);\n        vec2 param_14 = _9724 + vec2(7.5, 10.5);\n        vec2 param_15 = _9724 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9554)) + (fa_gi_fetch(param_9).xyz * _9558)) + (fa_gi_fetch(param_10).xyz * _9562)) + (fa_gi_fetch(param_11).xyz * _9569)) + (fa_gi_fetch(param_12).xyz * _9576)) + (fa_gi_fetch(param_13).xyz * _9585)) + (fa_gi_fetch(param_14).xyz * _9592)) + (fa_gi_fetch(param_15).xyz * _9605)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9505 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9955;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9955 = _9458.x;\n    }\n    else\n    {\n        _9955 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9453.w * _9955);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _9976 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9984;\n    if (_9976)\n    {\n        _9984 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9984 = _9976;\n    }\n    vec4 _9985;\n    if (_9984)\n    {\n        _9985 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9985 = fa_mesh_fs_params[0];\n    }\n    vec3 _9997 = normalize(_9985.xyz - fa_world_pos);\n    int _10002 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10007 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10007) && (k < 8); k++)\n    {\n        int param = _10002 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9997;\n        vec3 _10032 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10037 = param_3 * left;\n        acc += (_10032 * _10037);\n        left -= _10037;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10066 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10066;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10108 = vec4(fa_world_pos, 1.0);\n        vec2 _10127 = vec2(dot(fa_mesh_fs_params[26], _10108), dot(fa_mesh_fs_params[27], _10108)) / vec2(max(dot(fa_mesh_fs_params[28], _10108), 9.9999997473787516355514526367188e-05));\n        float _10136;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10136 = (_10127.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10136 = 0.5 - (_10127.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10127.x * 0.5) + 0.5, _10136) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7033;\n    if (fa_lm.z > 0.5)\n    {\n        _7033 = 0.0;\n    }\n    else\n    {\n        _7033 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7044 = _7033 < 1.0;\n    bool _7050;\n    if (_7044)\n    {\n        int param = li;\n        _7050 = fa_light_baked(param);\n    }\n    else\n    {\n        _7050 = _7044;\n    }\n    return _7050 ? _7033 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7272 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7278;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7278 = normalize(_7272);\n    }\n    else\n    {\n        _7278 = normalize(_7272 - world_pos);\n    }\n    vec3 _7293;\n    if (dot(gn, _7278) < 0.0)\n    {\n        _7293 = -gn;\n    }\n    else\n    {\n        _7293 = gn;\n    }\n    return _7293;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _911 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _924 = (c - (ru * hx)) - p;\n        vec3 _930 = ru * (2.0 * hx);\n        float _936 = max(dot(_930, _930), 9.9999999392252902907785028219223e-09);\n        float _940 = dot(_924, _930);\n        float t = clamp((-_940) / _936, 0.0, 1.0);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06 * _936))\n            {\n                t = clamp(((dot(r, _924) * _955) - _940) / _961, 0.0, 1.0);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    vec3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    vec3 _1024 = q - c;\n    vec2 xy = vec2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10)\n    {\n        _846 = atan(_835, _831) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _846 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_846 - floor(_846)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1077 = fa_light_base(param);\n    bool _1081 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1077;\n    vec4 _1085 = fa_light_texel(param_1);\n    int param_2 = _1077 + 1;\n    vec4 _1090 = fa_light_texel(param_2);\n    float _1093 = _1090.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1103 = _1081 && (_1093 > 2.5);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5;\n    vec3 l;\n    if (_1105)\n    {\n        l = normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            vec4 _1119 = fa_light_texel(param_3);\n            if (_1119.z > 0.5)\n            {\n                int param_4 = _1077 + 4;\n                vec4 _1129 = fa_light_texel(param_4);\n                int param_5 = _1077 + 5;\n                vec4 _1134 = fa_light_texel(param_5);\n                vec2 param_6 = _1119.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1164 = _1085.xyz;\n        vec3 _1166 = _1164 - world_pos;\n        vec3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = max(_1169 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1077 + 4;\n            vec4 _1193 = fa_light_texel(param_9);\n            int param_10 = _1077 + 5;\n            vec4 _1198 = fa_light_texel(param_10);\n            int param_11 = _1077 + 6;\n            vec4 _1203 = fa_light_texel(param_11);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            vec3 _1211 = normalize(fa_light_texel(param_12).xyz);\n            bool _1213 = _1204 > 1.5;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            vec3 r = vec3(0.0);\n            bool _1228 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            vec4 _1240;\n            if (_1239)\n            {\n                _1240 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1240 = fa_mesh_fs_params[0];\n            }\n            vec3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-normalize(_1253), normalize(n));\n            }\n            vec3 param_13 = _1164;\n            vec3 param_14 = _1211;\n            vec3 param_15 = _1193.xyz;\n            vec3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / vec3(max(_1301, 9.9999997473787516355514526367188e-05));\n        float _1315 = reach / max(_1085.w, 0.001000000047497451305389404296875);\n        float _1321 = clamp(1.0 - (_1315 * _1315), 0.0, 1.0);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5;\n        if ((_1093 > 1.5) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            vec4 _1342 = fa_light_texel(param_22);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            vec4 _1357 = fa_light_texel(param_23);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5)\n            {\n                cos_inner = mix(_1352, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5))\n        {\n            int param_24 = _1077 + 6;\n            vec4 _1382 = fa_light_texel(param_24);\n            if (_1382.z > 0.5)\n            {\n                vec3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                vec3 _1404 = fa_light_texel(param_25).xyz;\n                vec3 _1408 = fa_light_texel(param_26).xyz;\n                vec3 _1417 = vec3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                vec3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1448 = vec2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / vec2(max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05));\n                int _1452 = _1421 / 3;\n                vec2 param_31 = _1382.xy + (vec2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1448.x), 0.5 - (0.5 * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1077 + 7;\n            vec4 _1482 = fa_light_texel(param_33);\n            if (_1482.z > 0.5)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                vec2 param_37 = _1482.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                vec4 _1529 = fa_light_texel(param_42);\n                int param_43 = _1077 + 7;\n                vec4 _1534 = fa_light_texel(param_43);\n                bool _1537 = _1529.z > 0.5;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    vec4 _1551 = fa_light_texel(param_44);\n                    vec3 _1555 = normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    vec4 _1560 = fa_light_texel(param_45);\n                    int param_46 = _1077 + 5;\n                    vec4 _1565 = fa_light_texel(param_46);\n                    if (_1537)\n                    {\n                        vec3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5 / max(dot(_1573, _1555) * (sqrt(max(1.0 - (_1580 * _1580), 0.0)) / max(_1580, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1529.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1573, _1560.xyz) * _1596), 0.5 - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1534.z > 0.5)\n                    {\n                        vec2 param_49 = _1534.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1555;\n                        vec3 param_52 = _1560.xyz;\n                        vec3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11533 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11533 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5) && (_1093 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11533, atten, 1.0, dist, _1665);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2433 = fa_shadows[24].w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2370;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2370 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2370 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2370, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2522 = vec2(cos(_2516), sin(_2516));\n    vec2 dir = _2522;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = clamp((_2531 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5) * 0.0625) * _2550;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2569));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0)\n        {\n            _2621 = (-k) / max(_2611, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = clamp(((max(zr - _2611, 0.0) * unit) * _2621) / texel_m, 1.5, 16.0);\n        dir = _2522;\n    }\n    float lit = 0.0;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5) / float(_2647)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2666));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2712 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2717 = clamp(dot(n, l), 0.0, 1.0);\n    float _2723 = sqrt(1.0 - (_2717 * _2717));\n    float _2731 = min(_2723 / max(_2717, 0.20000000298023223876953125), 4.0);\n    float _2736;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2736 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2736 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2761 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2736 * _2723)), 1.0);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < fa_shadows[ci * 1 + 16].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0;\n    }\n    float _2813;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2813 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2813 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2761.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2761.z - ((_2813 * (1.0 + (0.5 * _2731))) / _2712);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2731, 3.0)) * 0.5) / _2712;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3191 = int(fa_shadows[25].x + 0.5);\n    if (_3191 < 1)\n    {\n        return 1.0;\n    }\n    float _3206 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3299 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3318 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3299, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3206 - (fa_shadow_split_at(param_7) - _3318)) / _3318, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0;\n        }\n        s = mix(s, _3350, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3476 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3482;\n    if (_3476)\n    {\n        _3482 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3482 = _3476;\n    }\n    if (_3482)\n    {\n        float _3496 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3504 = vec4(fa_world_pos, 1.0);\n        float _3510 = dot(fa_mesh_fs_params[28], _3504);\n        if (_3510 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3529 = vec2(dot(fa_mesh_fs_params[26], _3504), dot(fa_mesh_fs_params[27], _3504)) / vec2(_3510);\n            float _3534 = (_3529.x * 0.5) + 0.5;\n            float _3538;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3538 = (_3529.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3538 = 0.5 - (_3529.y * 0.5);\n            }\n            bool _3554 = _3534 >= 0.0;\n            bool _3560;\n            if (_3554)\n            {\n                _3560 = _3534 < 1.0;\n            }\n            else\n            {\n                _3560 = _3554;\n            }\n            bool _3566;\n            if (_3560)\n            {\n                _3566 = _3538 >= 0.0;\n            }\n            else\n            {\n                _3566 = _3560;\n            }\n            bool _3572;\n            if (_3566)\n            {\n                _3572 = _3538 < 1.0;\n            }\n            else\n            {\n                _3572 = _3566;\n            }\n            if (_3572)\n            {\n                ivec2 _3588 = clamp(ivec2(vec2(_3534, _3538) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _3596 = texelFetch(fa_screen_tex_fa_shadow_smp, _3588, 0);\n                bool _3599 = _3596.w > 0.5;\n                bool _3615;\n                if (_3599)\n                {\n                    _3615 = abs(_3496 - _3596.x) <= (((0.00200000009499490261077880859375 * _3496) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3615 = _3599;\n                }\n                if (_3615)\n                {\n                    rt_hit = true;\n                    rt_vis = _3596.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _3635 = texelFetch(fa_screen_tex_fa_shadow_smp, _3588 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _3636 = _3635.x;\n                        if (_3636 < 16777214.0)\n                        {\n                            float param = _3636;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3649 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _3649)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3667;\n        if (_3649)\n        {\n            _3667 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3667 = rt_vis;\n        }\n        return _3667;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3685 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3692 = texelFetch(fa_screen_tex_fa_shadow_smp, _3685, 0);\n    bool _3695 = _3692.w > 0.5;\n    bool _3705;\n    if (_3695)\n    {\n        _3705 = abs(d - _3692.x) <= tol;\n    }\n    else\n    {\n        _3705 = _3695;\n    }\n    if (_3705)\n    {\n        best = min(best, mod(floor(_3692.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3685;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2871 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2891 = fa_light_texel(param);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2901 = int(_2892 + 0.5);\n    int param_1 = _2901;\n    vec4 _2905 = fa_light_texel(param_1);\n    int param_2 = _2901 + 1;\n    vec4 _2910 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0)\n    {\n        float _2930 = 1.0 - smoothstep(0.75 * _2913, _2913, length(world - fa_shadows[27].xyz));\n        fade = _2930;\n        if (_2930 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    vec4 _2968 = fa_light_texel(param_6);\n    int param_7 = _2954 + 4;\n    vec4 _2973 = fa_light_texel(param_7);\n    int param_8 = _2954 + 5;\n    vec4 _2978 = fa_light_texel(param_8);\n    float _2990 = _2978.x * max(dot(_2968, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2995 = clamp(dot(n, l), 0.0, 1.0);\n    float _3018 = clamp(dot(n, _2968.xyz), -1.0, 1.0);\n    float _3037 = min(sqrt(1.0 - (_3018 * _3018)) / max(abs(dot(n, world - lpos)) / max(dot(_2968, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5 * _2990;\n    }\n    vec4 _3062 = vec4(world + (n * (_3042 * sqrt(1.0 - (_2995 * _2995)))), 1.0);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0;\n    }\n    vec2 _3084 = vec2(dot(fa_light_texel(param_4), _3062), dot(fa_light_texel(param_5), _3062)) / vec2(_3066);\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5 * _2990;\n    }\n    vec2 param_9 = _3084;\n    vec4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0 + (0.5 * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0;\n    float param_14 = _2978.z * 0.25;\n    float param_15 = (_2990 * min(_3037, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5);\n    float param_18 = _2905.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3725 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3731;\n    if (_3725)\n    {\n        _3731 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3731 = _3725;\n    }\n    bool _3737;\n    if (_3731)\n    {\n        _3737 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3737 = _3731;\n    }\n    if (_3737)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3749 = fa_light_texel(param);\n        float _3750 = _3749.z;\n        if (_3750 > 0.5)\n        {\n            traced = true;\n            float _3763 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3768 = fa_rt_slope;\n            float _3769 = ((0.00200000009499490261077880859375 * _3763) + 0.00999999977648258209228515625) + _3768;\n            vec4 _3775 = vec4(world, 1.0);\n            float _3780 = dot(fa_mesh_fs_params[28], _3775);\n            if (_3780 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3797 = vec2(dot(fa_mesh_fs_params[26], _3775), dot(fa_mesh_fs_params[27], _3775)) / vec2(_3780);\n                float _3802 = (_3797.x * 0.5) + 0.5;\n                float _3806;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3806 = (_3797.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3806 = 0.5 - (_3797.y * 0.5);\n                }\n                bool _3822 = _3802 >= 0.0;\n                bool _3828;\n                if (_3822)\n                {\n                    _3828 = _3802 < 1.0;\n                }\n                else\n                {\n                    _3828 = _3822;\n                }\n                bool _3834;\n                if (_3828)\n                {\n                    _3834 = _3806 >= 0.0;\n                }\n                else\n                {\n                    _3834 = _3828;\n                }\n                bool _3840;\n                if (_3834)\n                {\n                    _3840 = _3806 < 1.0;\n                }\n                else\n                {\n                    _3840 = _3834;\n                }\n                if (_3840)\n                {\n                    ivec2 _3847 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3858 = clamp(ivec2(vec2(_3802, _3806) * fa_mesh_fs_params[24].zw), ivec2(0), _3847 - ivec2(1));\n                    bool _3861 = _3750 < 1.5;\n                    float _3862;\n                    if (_3861)\n                    {\n                        _3862 = 1.0;\n                    }\n                    else\n                    {\n                        _3862 = (_3750 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3876 = texelFetch(fa_screen_tex_fa_shadow_smp, _3858, 0);\n                    bool _3879 = _3876.w > 0.5;\n                    bool _3889;\n                    if (_3879)\n                    {\n                        _3889 = abs(_3763 - _3876.x) <= _3769;\n                    }\n                    else\n                    {\n                        _3889 = _3879;\n                    }\n                    if (_3889)\n                    {\n                        best = mod(floor(_3876.z / _3862), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3858;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3858 + ivec2(-1);\n                        ivec2 param_2 = _3847;\n                        float param_3 = _3763;\n                        float param_4 = _3769;\n                        float param_5 = _3862;\n                        float param_6 = best;\n                        float _3916 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3916;\n                        ivec2 param_7 = _3858 + ivec2(0, -1);\n                        ivec2 param_8 = _3847;\n                        float param_9 = _3763;\n                        float param_10 = _3769;\n                        float param_11 = _3862;\n                        float param_12 = _3916;\n                        float _3931 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3931;\n                        ivec2 param_13 = _3858 + ivec2(1, -1);\n                        ivec2 param_14 = _3847;\n                        float param_15 = _3763;\n                        float param_16 = _3769;\n                        float param_17 = _3862;\n                        float param_18 = _3931;\n                        float _3946 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3946;\n                        ivec2 param_19 = _3858 + ivec2(-1, 0);\n                        ivec2 param_20 = _3847;\n                        float param_21 = _3763;\n                        float param_22 = _3769;\n                        float param_23 = _3862;\n                        float param_24 = _3946;\n                        float _3961 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3961;\n                        ivec2 param_25 = _3858 + ivec2(1, 0);\n                        ivec2 param_26 = _3847;\n                        float param_27 = _3763;\n                        float param_28 = _3769;\n                        float param_29 = _3862;\n                        float param_30 = _3961;\n                        float _3976 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3976;\n                        ivec2 param_31 = _3858 + ivec2(-1, 1);\n                        ivec2 param_32 = _3847;\n                        float param_33 = _3763;\n                        float param_34 = _3769;\n                        float param_35 = _3862;\n                        float param_36 = _3976;\n                        float _3991 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3991;\n                        ivec2 param_37 = _3858 + ivec2(0, 1);\n                        ivec2 param_38 = _3847;\n                        float param_39 = _3763;\n                        float param_40 = _3769;\n                        float param_41 = _3862;\n                        float param_42 = _3991;\n                        float _4006 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4006;\n                        ivec2 param_43 = _3858 + ivec2(1);\n                        ivec2 param_44 = _3847;\n                        float param_45 = _3763;\n                        float param_46 = _3769;\n                        float param_47 = _3862;\n                        float param_48 = _4006;\n                        float _4021 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4021;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _4040 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_3847.x, 0), 0);\n                        float _4044;\n                        if (_3861)\n                        {\n                            _4044 = _4040.y;\n                        }\n                        else\n                        {\n                            float _4052;\n                            if (_3750 < 2.5)\n                            {\n                                _4052 = _4040.z;\n                            }\n                            else\n                            {\n                                _4052 = _4040.w;\n                            }\n                            _4044 = _4052;\n                        }\n                        if (_4044 < 16777214.0)\n                        {\n                            float param_49 = _4044;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4071 = !traced;\n    bool _4078;\n    if (!_4071)\n    {\n        _4078 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4078 = _4071;\n    }\n    if (_4078)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6230 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6237;\n    if (!_6230)\n    {\n        _6237 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6237 = _6230;\n    }\n    if (_6237)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6250 = fa_light_texel(param);\n    float _6251 = _6250.y;\n    float len = _6251;\n    if (_6251 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6261 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6269;\n    if (_6261)\n    {\n        _6269 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6269 = _6261;\n    }\n    vec4 _6270;\n    if (_6269)\n    {\n        _6270 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6270 = fa_mesh_fs_params[0];\n    }\n    float _6281 = length(world - _6270.xyz);\n    float _6290 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6281);\n    if (_6290 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6296 = len;\n    float _6299 = min(_6296, 0.89999997615814208984375 * dist);\n    len = _6299;\n    float _6304 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6281);\n    float _6309 = _6304 + (0.5 * _6299);\n    vec3 _6315 = world + (gn * _6304);\n    float _6317 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6378;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6332 = (float(k) + _6317) * 0.083333335816860198974609375;\n        vec3 _6340 = _6315 + (l * (_6332 * len));\n        vec4 _6346 = vec4(_6340, 1.0);\n        float _6351 = dot(fa_mesh_fs_params[28], _6346);\n        if (_6351 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6369 = vec2(dot(fa_mesh_fs_params[26], _6346), dot(fa_mesh_fs_params[27], _6346)) / vec2(_6351);\n        float _6373 = _6369.x * 0.5;\n        float _6374 = _6373 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6378 = (_6369.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6378 = 0.5 - (_6369.y * 0.5);\n        }\n        bool _6394 = _6374 < 0.0;\n        bool _6401;\n        if (!_6394)\n        {\n            _6401 = _6374 >= 1.0;\n        }\n        else\n        {\n            _6401 = _6394;\n        }\n        bool _6408;\n        if (!_6401)\n        {\n            _6408 = _6378 < 0.0;\n        }\n        else\n        {\n            _6408 = _6401;\n        }\n        bool _6415;\n        if (!_6408)\n        {\n            _6415 = _6378 >= 1.0;\n        }\n        else\n        {\n            _6415 = _6408;\n        }\n        if (_6415)\n        {\n            break;\n        }\n        vec4 _6439 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6374, _6378) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6439.w < 0.5)\n        {\n            continue;\n        }\n        float _6457 = (dot(fa_mesh_fs_params[29].xyz, _6340) + fa_mesh_fs_params[29].w) - _6439.x;\n        if ((_6457 > _6304) && (_6457 < _6309))\n        {\n            occ = max(occ, (1.0 - (_6332 * _6332)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6374, 0.5 - _6373), min(_6378, 1.0 - _6378))));\n        }\n    }\n    return 1.0 - (occ * _6290);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7118 = fa_baked_keep(param);\n    if (_7118 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7144 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11616 = _7144.color;\n    float _11617 = _7144.attenuation;\n    float _11618 = _7144.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _7147 = _7144.type == 0;\n    if (_7147 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7144.direction;\n        float _7158 = fa_shadow_factor(param_5, param_6);\n        _11618 = _7158;\n        _11616 = (_11616 * _7158) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7171 = _7144.type != 0;\n        bool _7177;\n        if (_7171)\n        {\n            _7177 = _11617 > 0.0;\n        }\n        else\n        {\n            _7177 = _7171;\n        }\n        if (_7177)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7144.direction;\n            float _7196 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11618 = _7196;\n            _11616 = (_11616 * _7196) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _7211 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7217;\n    if (_7211)\n    {\n        _7217 = _11617 > 0.0;\n    }\n    else\n    {\n        _7217 = _7211;\n    }\n    if (_7217)\n    {\n        float _7224;\n        if (_7147)\n        {\n            _7224 = 1000000000.0;\n        }\n        else\n        {\n            _7224 = _7144._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7144.direction;\n        float param_18 = _7224;\n        float _7242 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11618 *= _7242;\n        _11616 *= _7242;\n    }\n    float _7255 = _11617;\n    float _7256 = _7255 * _7118;\n    _11617 = _7256;\n    vec3 _7260 = _11616;\n    vec3 _7261 = _7260 * _7118;\n    _11616 = _7261;\n    return LightSample(_7144.direction, _7261, _7256, _11618, _7144._distance, _7144.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7332 = v - (n * dot(v, n));\n    vec3 t = _7332;\n    float _7336 = dot(_7332, _7332);\n    float l2 = _7336;\n    if (_7336 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7346;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7346 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7346 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7346;\n        l2 = dot(_7346, _7346);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7733;\n    if ((j == 0) || (j == 7))\n    {\n        _7733 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7743;\n        if ((j == 3) || (j == 4))\n        {\n            _7743 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7743 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7733 = _7743;\n    }\n    float _7764;\n    if ((j == 1) || (j == 2))\n    {\n        _7764 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7773;\n        if ((j == 5) || (j == 6))\n        {\n            _7773 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7773 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7764 = _7773;\n    }\n    return (pc + (ex * _7733)) + (ey * _7764);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7381 = dot(a, a);\n    float _7385 = dot(b, b);\n    if ((_7381 < 1.0000000195414813782625560981111e-24) || (_7385 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7399 = a * inversesqrt(_7381);\n    vec3 _7404 = b * inversesqrt(_7385);\n    float _7408 = dot(_7399, _7404);\n    float _7411 = abs(_7408);\n    float g = (((((((((((0.0416471660137176513671875 * _7411) - 0.1924748718738555908203125) * _7411) + 0.4179156124591827392578125) * _7411) - 0.616057217121124267578125) * _7411) + 0.777722418308258056640625) * _7411) - 0.999542415142059326171875) * _7411) + 1.570791721343994140625;\n    if (_7408 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7408 * _7408), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7399, _7404) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7468 = a.z > 0.0;\n    bool _7472 = b.z > 0.0;\n    if (_7468 && _7472)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7468 != _7472)\n        {\n            vec3 _7507 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7507.z = 0.0;\n            if (_7468)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7507;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7507;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7507;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7507;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7556 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7582 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7608 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7634 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7556;\n    vec3 param_1 = _7582;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7582;\n    vec3 param_7 = _7608;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7608;\n    vec3 param_13 = _7634;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7634;\n    vec3 param_19 = _7556;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7802 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7820;\n    for (int k = 0; k < (2 * _7802); k++)\n    {\n        bool _7817 = k >= _7802;\n        if (_7817)\n        {\n            _7820 = k - _7802;\n        }\n        else\n        {\n            _7820 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7802 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7866 = 2 * _7820;\n            int param_4 = _7866 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7866 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7866 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7903 = bvec4(_7817);\n        vec4 param_16 = vec4(_7903.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7903.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7903.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7903.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7914 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7817)\n        {\n            vec2 _11891 = sum;\n            _11891.y = _11891.y + _7914;\n            sum = _11891;\n        }\n        else\n        {\n            vec2 _11894 = sum;\n            _11894.x = _11894.x + _7914;\n            sum = _11894;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7938 = fa_light_base(param);\n    int param_1 = _7938;\n    int param_2 = _7938 + 1;\n    int param_3 = _7938 + 2;\n    int param_4 = _7938 + 4;\n    vec4 _7960 = fa_light_texel(param_4);\n    int param_5 = _7938 + 5;\n    vec4 _7965 = fa_light_texel(param_5);\n    int param_6 = _7938 + 6;\n    vec4 _7970 = fa_light_texel(param_6);\n    float _7971 = _7970.w;\n    vec3 _7976 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7978 = _7971 < 1.5;\n    bool _7985;\n    if (_7978)\n    {\n        _7985 = dot(normalize(fa_light_texel(param_3).xyz), _7976) >= 0.0;\n    }\n    else\n    {\n        _7985 = _7978;\n    }\n    if (_7985)\n    {\n        return vec3(0.0);\n    }\n    bool _7994 = (_7971 > 0.5) && _7978;\n    float _7998 = _7994 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8001 = _7960.xyz;\n    float _8003 = _7960.w;\n    vec3 _8009 = _7965.xyz;\n    float _8011 = _7965.w;\n    vec3 up = _8009 * (_8011 * _7998);\n    float _8017;\n    if (_7994)\n    {\n        _8017 = (3.1415927410125732421875 * _8003) * _8003;\n    }\n    else\n    {\n        _8017 = (4.0 * _8003) * _8011;\n    }\n    if (_7971 > 1.5)\n    {\n        vec3 _8043 = cross(_8001, -_7976);\n        vec3 perp = _8043;\n        float _8047 = dot(_8043, _8043);\n        vec3 _8050;\n        if (_8047 > 1.0000000133514319600180897396058e-10)\n        {\n            _8050 = perp * inversesqrt(_8047);\n        }\n        else\n        {\n            _8050 = _8009;\n        }\n        perp = _8050;\n        up = _8050 * _8011;\n    }\n    float _8071 = max(_8017, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8081 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8081;\n    vec3 param_10 = n;\n    vec3 param_11 = _7976;\n    vec3 param_12 = _8081;\n    vec3 param_13 = n;\n    vec3 param_14 = _8001 * (_8003 * _7998);\n    vec3 param_15 = _8081;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8112 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8112;\n    vec2 param_21 = _8112 + vec2(64.0, 0.0);\n    vec4 _8122 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7971;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8134 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8134.x) + (((f0 * _8122.x) + ((vec3(f90) - f0) * _8122.y)) * _8134.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7976, _7976)) + _8071) / _8071) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5841 = 1.0 / alpha;\n    return ((2.0 + _5841) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5841)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5876 = max(dot(L.nc, l), 0.0);\n    float _5882 = max(dot(L.nc, h), 0.0);\n    float _5891 = ((_5882 * _5882) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5891) * _5891)) * (0.5 / max(mix((2.0 * _5876) * L.coat_ndv, _5876 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5876)) * _5876;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8171;\n    if (L.sheen_on)\n    {\n        _8171 = L.sheen_scale;\n    }\n    else\n    {\n        _8171 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8171);\n    vec3 _8184 = normalize(l + v);\n    int param = li;\n    vec3 _8195 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8204 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8184), 0.0);\n        float param_3 = _8204;\n        float param_4 = ndv;\n        result += ((L.sheen * _8195) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8204)) * _8204) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8184;\n        float param_8 = max(dot(v, _8184), 0.0);\n        result += (_8195 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5744 = tdh / at;\n    float _5748 = bdh / ab;\n    float _5760 = ((_5744 * _5744) + (_5748 * _5748)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5760) * _5760);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5944 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5948 = max(_5944 * 0.25, 1.0);\n    float _5970 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5974 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5970) * pow(sqrt(max(1.0 - (_5970 * _5970), 0.0)), _5944)) * (_5944 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5974) * pow(sqrt(max(1.0 - (_5974 * _5974), 0.0)), _5948)) * (_5948 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6021 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6034 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6100 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6100) * _6100);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6034 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6021);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6034;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6034 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6021, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6021));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5006 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5009 = _5006.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5009 * _5009, exp2((-9.27999973297119140625) * ndv)) * _5009) + _5006.y)) + _5006.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4437 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4444 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4451 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4457 = dot(bx.xyz, d);\n    float _4461 = dot(by.xyz, d);\n    float _4465 = dot(bz.xyz, d);\n    float _4471;\n    if (_4457 > 9.9999999747524270787835121154785e-07)\n    {\n        _4471 = (1.0 - _4437) / _4457;\n    }\n    else\n    {\n        float _4485;\n        if (_4457 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4485 = ((-1.0) - _4437) / _4457;\n        }\n        else\n        {\n            _4485 = 1000000015047466219876688855040.0;\n        }\n        _4471 = _4485;\n    }\n    float tx = _4471;\n    float _4502;\n    if (_4461 > 9.9999999747524270787835121154785e-07)\n    {\n        _4502 = (1.0 - _4444) / _4461;\n    }\n    else\n    {\n        float _4515;\n        if (_4461 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4515 = ((-1.0) - _4444) / _4461;\n        }\n        else\n        {\n            _4515 = 1000000015047466219876688855040.0;\n        }\n        _4502 = _4515;\n    }\n    float ty = _4502;\n    float _4531;\n    if (_4465 > 9.9999999747524270787835121154785e-07)\n    {\n        _4531 = (1.0 - _4451) / _4465;\n    }\n    else\n    {\n        float _4544;\n        if (_4465 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4544 = ((-1.0) - _4451) / _4465;\n        }\n        else\n        {\n            _4544 = 1000000015047466219876688855040.0;\n        }\n        _4531 = _4544;\n    }\n    float _4556 = tx;\n    float _4559 = (_4556 > 0.0) ? _4556 : 1000000015047466219876688855040.0;\n    tx = _4559;\n    float _4560 = ty;\n    float _4563 = (_4560 > 0.0) ? _4560 : 1000000015047466219876688855040.0;\n    ty = _4563;\n    float _4573 = min(_4559, min(_4563, (_4531 > 0.0) ? _4531 : 1000000015047466219876688855040.0));\n    if (_4573 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4589 = (fa_world_pos + (d * _4573)) - posw.xyz;\n    vec3 _4594;\n    if (dot(_4589, _4589) > 1.0000000133514319600180897396058e-10)\n    {\n        _4594 = normalize(_4589);\n    }\n    else\n    {\n        _4594 = d;\n    }\n    return _4594;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4269;\n    if (lv == 0)\n    {\n        _4269 = 0.0;\n    }\n    else\n    {\n        _4269 = res + 2.0;\n    }\n    float _4279;\n    if (lv == 0)\n    {\n        _4279 = 0.0;\n    }\n    else\n    {\n        _4279 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4269, _4279)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4325;\n    if (res > 64.5)\n    {\n        _4325 = 5.0;\n    }\n    else\n    {\n        _4325 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4340 = clamp(rough, 0.0, 1.0) * (_4325 - 1.0);\n    int _4347 = int(min(floor(_4340), _4325 - 2.0));\n    float _4352 = _4340 - float(_4347);\n    vec3 param = d;\n    vec2 _4356 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4347;\n    vec2 param_4 = _4356;\n    vec3 _4366 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4352 < 0.00200000009499490261077880859375)\n    {\n        return _4366;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4347 + 1;\n    vec2 param_8 = _4356;\n    return mix(_4366, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4352));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4620 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4624 = _4620 > 0.0005000000237487256526947021484375;\n    bool _4631;\n    if (_4624)\n    {\n        _4631 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4631 = _4624;\n    }\n    if (_4631)\n    {\n        float _4637 = rough * rough;\n        float _4668 = 0.60000002384185791015625 * _4637;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4637)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4668, 0.0500000007450580596923828125 + _4668, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4637 * 0.60000002384185791015625)) * _4620;\n    }\n    vec4 _4732;\n    vec4 _4753;\n    vec4 _4767;\n    vec4 _4781;\n    vec4 _4795;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4620;\n        bool _4722;\n        if (_4624)\n        {\n            _4722 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4722 = _4624;\n        }\n        bool run = _4722;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4732 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4732 = fa_mesh_fs_params[47];\n            }\n            origin = _4732.xy;\n            res = _4732.z;\n            wgt = _4732.w;\n            run = _4732.w > 0.0;\n            if (t == 1)\n            {\n                _4753 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4753 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4767 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4767 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4781 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4781 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4795 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4795 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4753;\n                vec4 param_2 = _4767;\n                vec4 param_3 = _4781;\n                vec4 param_4 = _4795;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5564 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5564, _5564) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5564), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5592;\n            if (L.aniso >= 0.0)\n            {\n                _5592 = L.b;\n            }\n            else\n            {\n                _5592 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5592, v), _5592), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5623 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5623.x) + (vec3(L.f90) * _5623.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5693 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5693.x) + _5693.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6561 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6565 = fa_xm_origin(param_1);\n    vec2 _6571 = (uv * _6561) - vec2(0.5);\n    vec2 _6574 = fract(_6571);\n    vec2 _6577 = floor(_6571);\n    vec2 param_2 = _6561;\n    vec2 param_3 = _6565;\n    vec2 param_4 = _6577;\n    vec2 param_5 = _6561;\n    vec2 param_6 = _6565;\n    vec2 param_7 = _6577 + vec2(1.0, 0.0);\n    vec2 param_8 = _6561;\n    vec2 param_9 = _6565;\n    vec2 param_10 = _6577 + vec2(0.0, 1.0);\n    vec2 param_11 = _6561;\n    vec2 param_12 = _6565;\n    vec2 param_13 = _6577 + vec2(1.0);\n    vec3 _6619 = vec3(_6574.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6619), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6619), vec3(_6574.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6638 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6642 = clamp(lod, 0.0, _6638);\n    int _6646 = int(floor(_6642));\n    int param = _6646;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6656 = float(_6646);\n    float _6657 = _6642 - _6656;\n    bool _6659 = _6657 > 0.001000000047497451305389404296875;\n    bool _6666;\n    if (_6659)\n    {\n        _6666 = _6656 < _6638;\n    }\n    else\n    {\n        _6666 = _6659;\n    }\n    if (_6666)\n    {\n        int param_2 = _6646 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6657));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6692 = fa_env_brdf(param, param_1);\n    vec3 _6716 = ((vec3(1.0) - clamp((f0 * _6692.x) + (vec3(f90) * _6692.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6716;\n    float _6722 = max(s.thickness, 0.0);\n    bool _6727 = _6722 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6727)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6722);\n    }\n    bool _6752 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6758;\n    if (_6752)\n    {\n        _6758 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6758 = _6752;\n    }\n    bool _6765;\n    if (!_6758)\n    {\n        _6765 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6765 = _6758;\n    }\n    if (_6765)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6780 = vec4(fa_world_pos, 1.0);\n    float _6785 = dot(fa_mesh_fs_params[28], _6780);\n    vec2 uv0 = vec2(0.5);\n    if (_6785 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6803 = vec2(dot(fa_mesh_fs_params[26], _6780), dot(fa_mesh_fs_params[27], _6780)) / vec2(_6785);\n        float _6811;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6811 = (_6803.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6811 = 0.5 - (_6803.y * 0.5);\n        }\n        uv0 = vec2((_6803.x * 0.5) + 0.5, _6811);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6832 = fa_xm_size(param_2);\n        vec2 _6840 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6832);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6840), 0).w > 0.5)\n        {\n            int _6860 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6883 = abs(dx) > _6860;\n                    bool _6891;\n                    if (!_6883)\n                    {\n                        _6891 = abs(dy) > _6860;\n                    }\n                    else\n                    {\n                        _6891 = _6883;\n                    }\n                    if (_6891)\n                    {\n                        continue;\n                    }\n                    vec4 _6912 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6840 + vec2(float(dx), float(dy)), vec2(0.0), _6832 - vec2(1.0))), 0);\n                    if (_6912.w > 0.5)\n                    {\n                        acc += _6912.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6716 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6727)\n    {\n        vec4 _6960 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6722), 1.0);\n        float _6965 = dot(fa_mesh_fs_params[28], _6960);\n        uv = vec2(0.5);\n        if (_6965 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6982 = vec2(dot(fa_mesh_fs_params[26], _6960), dot(fa_mesh_fs_params[27], _6960)) / vec2(_6965);\n            float _6990;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6990 = (_6982.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6990 = 0.5 - (_6982.y * 0.5);\n            }\n            uv = vec2((_6982.x * 0.5) + 0.5, _6990);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3378 = int(fa_shadows[25].x + 0.5);\n    float _3388 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8327 = ivec2(frag) & ivec2(3);\n    int _8330 = _8327.x;\n    int _8333 = _8327.y;\n    int _8334 = _8333 & 1;\n    int _8347 = _8333 >> 1;\n    return (float((4 * ((2 * ((_8330 & 1) ^ _8334)) + _8334)) + ((2 * ((_8330 >> 1) ^ _8347)) + _8347)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8370 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8370)\n    {\n        vec3 param = c;\n        vec3 _8375 = fa_linear_to_srgb(param);\n        c = _8375;\n    }\n    float _8380 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8385;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8395;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8395 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8395 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8395, 0.0);\n        _8385 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8385 = 0.5;\n    }\n    c = floor((c * _8380) + vec3(_8385)) / vec3(_8380);\n    if (_8370)\n    {\n        vec3 param_2 = c;\n        vec3 _8425 = fa_srgb_to_linear(param_2);\n        c = _8425;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11137 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11137 = -_11137;\n    }\n    vec2 param = fa_uv;\n    vec2 _10242 = fa_retro_uv(param);\n    vec4 _11140 = fa_vertex_color;\n    bool _10251 = fa_vertex_color.w < (-0.5);\n    if (_10251)\n    {\n        _11140 = vec4(1.0);\n    }\n    bool _10259 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10267;\n    if (_10259)\n    {\n        _10267 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10267 = _10259;\n    }\n    vec4 _10268;\n    if (_10267)\n    {\n        _10268 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10268 = fa_mesh_fs_params[0];\n    }\n    vec3 _10280 = normalize(_10268.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11137, fa_world_tangent, _10242, _11140, _10280, gl_FrontFacing);\n    Surface _10288 = fa_standard_surface(param_2);\n    vec3 _11168 = _10288.albedo;\n    float _11169 = _10288.alpha;\n    vec3 _11170 = _10288.normal;\n    float _11171 = _10288.metallic;\n    float _11172 = _10288.roughness;\n    float _11173 = _10288.occlusion;\n    vec3 _11174 = _10288.emission;\n    float _11175 = _10288.clearcoat;\n    float _11176 = _10288.clearcoat_roughness;\n    vec3 _11177 = _10288.sheen_color;\n    float _11178 = _10288.sheen_roughness;\n    float _11179 = _10288.anisotropy;\n    float _11180 = _10288.anisotropy_rotation;\n    float _11181 = _10288.specular;\n    float _11182 = _10288.ior;\n    vec3 _11183 = _10288.specular_color;\n    float _11184 = _10288.transmission;\n    float _11185 = _10288.thickness;\n    vec3 _11186 = _10288.attenuation_color;\n    float _11187 = _10288.attenuation_distance;\n    float _11188 = _10288.hair;\n    float _11189 = _10288.hair_shift;\n    float _11190 = _10288.hair_secondary_shift;\n    vec3 _11191 = _10288.hair_secondary_color;\n    float _11192 = _10288.hair_wrap;\n    vec2 _11193 = _10288.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11137, fa_world_tangent, _10242, _11140, _10280, gl_FrontFacing);\n    Surface param_4 = _10288;\n    surface(param_3, param_4);\n    _11168 = param_4.albedo;\n    _11169 = param_4.alpha;\n    _11170 = param_4.normal;\n    _11171 = param_4.metallic;\n    _11172 = param_4.roughness;\n    _11173 = param_4.occlusion;\n    _11174 = param_4.emission;\n    _11175 = param_4.clearcoat;\n    _11176 = param_4.clearcoat_roughness;\n    _11177 = param_4.sheen_color;\n    _11178 = param_4.sheen_roughness;\n    _11179 = param_4.anisotropy;\n    _11180 = param_4.anisotropy_rotation;\n    _11181 = param_4.specular;\n    _11182 = param_4.ior;\n    _11183 = param_4.specular_color;\n    _11184 = param_4.transmission;\n    _11185 = param_4.thickness;\n    _11186 = param_4.attenuation_color;\n    _11187 = param_4.attenuation_distance;\n    _11188 = param_4.hair;\n    _11189 = param_4.hair_shift;\n    _11190 = param_4.hair_secondary_shift;\n    _11191 = param_4.hair_secondary_color;\n    _11192 = param_4.hair_wrap;\n    _11193 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11137;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11168 = param_7;\n    _11170 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193);\n        vec3 param_10 = _11137;\n        fa_apply_weather(param_9, param_10);\n        _11168 = param_9.albedo;\n        _11169 = param_9.alpha;\n        _11170 = param_9.normal;\n        _11171 = param_9.metallic;\n        _11172 = param_9.roughness;\n        _11173 = param_9.occlusion;\n        _11174 = param_9.emission;\n        _11175 = param_9.clearcoat;\n        _11176 = param_9.clearcoat_roughness;\n        _11177 = param_9.sheen_color;\n        _11178 = param_9.sheen_roughness;\n        _11179 = param_9.anisotropy;\n        _11180 = param_9.anisotropy_rotation;\n        _11181 = param_9.specular;\n        _11182 = param_9.ior;\n        _11183 = param_9.specular_color;\n        _11184 = param_9.transmission;\n        _11185 = param_9.thickness;\n        _11186 = param_9.attenuation_color;\n        _11187 = param_9.attenuation_distance;\n        _11188 = param_9.hair;\n        _11189 = param_9.hair_shift;\n        _11190 = param_9.hair_secondary_shift;\n        _11191 = param_9.hair_secondary_color;\n        _11192 = param_9.hair_wrap;\n        _11193 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (_10251)\n    {\n        vec3 _10332;\n        if (fa_mesh_fs_params[54].z > 0.5)\n        {\n            vec3 param_11 = fa_vertex_color.xyz;\n            vec3 _10338 = fa_srgb_to_linear(param_11);\n            _10332 = _10338;\n        }\n        else\n        {\n            _10332 = fa_vertex_color.xyz;\n        }\n        result = _10332;\n    }\n    else\n    {\n        if (fa_mesh_fs_params[3].w > 0.5)\n        {\n            result = _11168;\n        }\n        else\n        {\n            vec3 _10358 = normalize(_11170);\n            float _10365 = clamp(_11171, 0.0, 1.0);\n            float _10369 = clamp(_11172, 0.0500000007450580596923828125, 1.0);\n            float _10373 = _10369 * _10369;\n            float _10377 = _10373 * _10373;\n            float _10382 = max(dot(_10358, _10280), 9.9999997473787516355514526367188e-05);\n            float _10388 = 1.0 - _10365;\n            float _10389 = clamp(_11184, 0.0, 1.0) * _10388;\n            vec3 _10398 = (_11168 * _10388) * (1.0 - _10389);\n            vec3 _10405 = mix(vec3(0.039999999105930328369140625), _11168, vec3(_10365));\n            vec3 f0 = _10405;\n            SurfaceInput param_12 = SurfaceInput(fa_world_pos, _11137, fa_world_tangent, _10242, _11140, _10280, gl_FrontFacing);\n            Surface param_13 = Surface(_11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193);\n            vec3 param_14 = _10358;\n            vec3 param_15 = _10280;\n            float param_16 = _10365;\n            float param_17 = _10369;\n            vec3 param_18 = _10405;\n            FaLayers _10421 = fa_layers_setup(param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n            f0 = param_18;\n            vec3 param_19 = _10358;\n            vec3 lit = (fa_indirect_diffuse(param_19) * _10398) * _11173;\n            if (_10421.on)\n            {\n                lit *= _10421.base_scale;\n            }\n            int _10443 = fa_cl_ndir + fa_cl_local;\n            float _10531;\n            for (int ln = 0; ln < _10443; ln++)\n            {\n                int param_20 = ln;\n                int _10456 = fa_cl_light(param_20);\n                int param_21 = _10456;\n                if (fa_baked_keep(param_21) <= 0.0)\n                {\n                    continue;\n                }\n                vec3 sgn = _11137;\n                bool _10469 = fa_mesh_fs_params[58].x > 0.0;\n                bool _10476;\n                if (_10469)\n                {\n                    int param_22 = _10456;\n                    _10476 = fa_light_type(param_22) < 2.5;\n                }\n                else\n                {\n                    _10476 = _10469;\n                }\n                if (_10476)\n                {\n                    int param_23 = _10456;\n                    vec3 param_24 = fa_world_pos;\n                    vec3 param_25 = _11137;\n                    sgn = fa_leaf_shadow_normal(param_23, param_24, param_25);\n                }\n                int param_26 = _10456;\n                vec3 param_27 = fa_world_pos;\n                vec3 param_28 = sgn;\n                LightSample _10495 = fa_light_shadowed(param_26, param_27, param_28);\n                float _10502 = dot(_10358, _10495.direction);\n                float _10503 = max(_10502, 0.0);\n                float _10509 = _10495.attenuation * _10495.shadow;\n                vec3 _10514 = normalize(_10495.direction + _10280);\n                float _10519 = max(dot(_10358, _10514), 0.0);\n                float _10524 = max(dot(_10280, _10514), 0.0);\n                if (fa_light_is_area)\n                {\n                    if (_10421.on)\n                    {\n                        _10531 = _10421.f90;\n                    }\n                    else\n                    {\n                        _10531 = 1.0;\n                    }\n                    int param_29 = _10456;\n                    vec3 param_30 = fa_world_pos;\n                    vec3 param_31 = _10358;\n                    vec3 param_32 = _10280;\n                    vec3 param_33 = _10398;\n                    vec3 param_34 = f0;\n                    float param_35 = _10531;\n                    float param_36 = _10369;\n                    float param_37 = _10382;\n                    float param_38 = _10509;\n                    vec3 area = fa_area_shade(param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n                    if (_10421.on)\n                    {\n                        FaLayers param_39 = _10421;\n                        vec3 param_40 = area;\n                        int param_41 = _10456;\n                        vec3 param_42 = _10358;\n                        vec3 param_43 = _10280;\n                        vec3 param_44 = _10495.direction;\n                        float param_45 = _10382;\n                        float param_46 = _10509;\n                        area = fa_area_layers(param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                    }\n                    lit += (area * fa_rt_tint);\n                }\n                else\n                {\n                    if (_10421.on)\n                    {\n                        FaLayers param_47 = _10421;\n                        vec3 param_48 = _10398;\n                        vec3 param_49 = f0;\n                        vec3 param_50 = _10358;\n                        vec3 param_51 = _10280;\n                        vec3 param_52 = _10495.direction;\n                        vec3 param_53 = _10514;\n                        float param_54 = _10503;\n                        float param_55 = _10382;\n                        float param_56 = _10519;\n                        float param_57 = _10524;\n                        float param_58 = _10373;\n                        float param_59 = _10377;\n                        int param_60 = _10456;\n                        lit += (fa_layers_light(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58, param_59) * ((fa_light_rgb(param_60) * fa_light_tint) * _10509));\n                    }\n                    else\n                    {\n                        float _10635 = ((_10519 * _10519) * (_10377 - 1.0)) + 1.0;\n                        int param_61 = _10456;\n                        lit += (((_10398 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10524, 5.0))) * (((_10377 / ((3.1415927410125732421875 * _10635) * _10635)) * (0.5 / max(mix((2.0 * _10503) * _10382, _10503 + _10382, _10373), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10503))) * (fa_light_rgb(param_61) * fa_light_tint)) * (_10503 * _10509));\n                    }\n                }\n                if (_10469 && (!fa_light_is_area))\n                {\n                    float _10703 = clamp(-_10502, 0.0, 1.0);\n                    if (_10703 > 0.0)\n                    {\n                        int param_62 = _10456;\n                        lit += (((_10398 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_62) * fa_light_tint)) * (((_10509 * _10703) * pow(clamp(dot(_10280, -_10495.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                    }\n                }\n            }\n            FaLayers param_63 = _10421;\n            vec3 param_64 = _10358;\n            vec3 param_65 = _10280;\n            vec3 param_66 = f0;\n            float param_67 = _10369;\n            float param_68 = _11173;\n            lit += fa_layers_ibl(param_63, param_64, param_65, param_66, param_67, param_68);\n            if (_10389 > 0.0)\n            {\n                float _10764;\n                if (_10421.on)\n                {\n                    _10764 = _10421.f90;\n                }\n                else\n                {\n                    _10764 = 1.0;\n                }\n                float _10772;\n                if (_10421.on)\n                {\n                    _10772 = _10421.base_scale;\n                }\n                else\n                {\n                    _10772 = 1.0;\n                }\n                Surface param_69 = Surface(_11168, _11169, _11170, _11171, _11172, _11173, _11174, _11175, _11176, _11177, _11178, _11179, _11180, _11181, _11182, _11183, _11184, _11185, _11186, _11187, _11188, _11189, _11190, _11191, _11192, _11193);\n                vec3 param_70 = _10358;\n                vec3 param_71 = _10280;\n                float param_72 = _10369;\n                vec3 param_73 = f0;\n                float param_74 = _10764;\n                float param_75 = _10772;\n                float param_76 = _10389;\n                float param_77 = fa_tr_blend;\n                vec3 _10796 = fa_transmitted(param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76, param_77);\n                fa_tr_blend = param_77;\n                lit += _10796;\n            }\n            result = lit;\n        }\n    }\n    if (!_10251)\n    {\n        result += _11174;\n    }\n    vec3 param_78 = result;\n    vec3 param_79 = fa_world_pos;\n    result = fa_shadow_debug(param_78, param_79);\n    bool _10817 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10824;\n    if (!_10817)\n    {\n        _10824 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10824 = _10817;\n    }\n    if (_10824)\n    {\n        bool _10840;\n        if (_10259)\n        {\n            _10840 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10840 = _10259;\n        }\n        vec4 _10841;\n        if (_10840)\n        {\n            _10841 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10841 = fa_mesh_fs_params[0];\n        }\n        vec3 _10851 = fa_world_pos - _10841.xyz;\n        float _10857 = dot(_10851, fa_mesh_fs_params[9].xyz);\n        bool _10861 = fa_mesh_fs_params[9].w > 0.5;\n        float _10862;\n        if (_10861)\n        {\n            _10862 = _10857;\n        }\n        else\n        {\n            _10862 = length(_10851);\n        }\n        float _10874 = _10862 - fa_mesh_fs_params[8].x;\n        if (_10874 > 0.0)\n        {\n            float _10883 = fa_mesh_fs_params[7].w * _10874;\n            float tau = _10883 * _10883;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10899;\n                if (_10861)\n                {\n                    _10899 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10857);\n                }\n                else\n                {\n                    bool _10919;\n                    if (_10259)\n                    {\n                        _10919 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10919 = _10259;\n                    }\n                    vec4 _10920;\n                    if (_10919)\n                    {\n                        _10920 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10920 = fa_mesh_fs_params[0];\n                    }\n                    _10899 = _10920.y;\n                }\n                float _10939 = mix(_10899, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10862, 0.0, 1.0));\n                float _10943 = fa_world_pos.y - _10939;\n                float _10948 = _10939 - fa_mesh_fs_params[8].z;\n                float _10953 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10956 = _10948 <= 0.0;\n                bool _10957 = !_10956;\n                bool _10963;\n                if (_10957)\n                {\n                    _10963 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10963 = _10956;\n                }\n                float _10964;\n                if (_10963)\n                {\n                    _10964 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10964 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10948, 80.0));\n                }\n                bool _10991;\n                if (_10957)\n                {\n                    _10991 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10991 = _10956;\n                }\n                float _10992;\n                if (_10991)\n                {\n                    _10992 = fa_mesh_fs_params[8].y * _10948;\n                }\n                else\n                {\n                    _10992 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10948, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11017 = _10953 <= 0.0;\n                bool _11024;\n                if (!_11017)\n                {\n                    _11024 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11024 = _11017;\n                }\n                float _11025;\n                if (_11024)\n                {\n                    _11025 = fa_mesh_fs_params[8].y * _10953;\n                }\n                else\n                {\n                    _11025 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10953, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11052;\n                if (abs(_10943) < 0.001000000047497451305389404296875)\n                {\n                    _11052 = _10964;\n                }\n                else\n                {\n                    _11052 = (_11025 - _10992) / _10943;\n                }\n                tau += (_10874 * max(_11052, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10862 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11105 = 1.0 - fa_tr_blend;\n        result /= vec3(_11105);\n        _11169 *= _11105;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_80 = result;\n        vec3 _11122 = fa_retro_depth(param_80);\n        result = _11122;\n    }\n    fa_frag_color = vec4(result, _11169);\n}\n\n",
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
            "inst_name": "_725",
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
            "inst_name": "_2419",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _176 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_176 >> 16) & 255), float((_176 >> 8) & 255), float(_176 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _388 = int(fa_skin[0].y);\n    return (_388 == (-2)) ? fa_anim_header : _388;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _398 = fa_morph_header();\n    if (_398 < 0)\n    {\n        return;\n    }\n    int param = _398;\n    vec4 _407 = fa_pal_texel(param);\n    int _413 = min(int(_407.x), 64);\n    int _417 = int(_407.y);\n    int _422 = max(int(_407.z), 1);\n    int _426 = int(_407.w);\n    int _429 = _426 & 1;\n    int _430 = 1 + _429;\n    int _434 = _430 + ((_426 >> 1) & 1);\n    if (gl_VertexID >= _417)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _474;\n    for (int i = 0; i < _413; i++)\n    {\n        int param_1 = (_398 + 1) + (i >> 1);\n        vec4 _469 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _474 = _469.xy;\n        }\n        else\n        {\n            _474 = _469.zw;\n        }\n        int _492 = ((int(_474.x) * _417) + gl_VertexID) * _434;\n        int param_2 = _492;\n        int param_3 = _422;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _474.y);\n        if (shading)\n        {\n            if (_429 != 0)\n            {\n                int param_4 = _492 + 1;\n                int param_5 = _422;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _474.y);\n            }\n            if ((_426 & 2) != 0)\n            {\n                int param_6 = _492 + _430;\n                int param_7 = _422;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _474.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _551 = tangent;\n    vec3 _553 = _551.xyz + dt;\n    tangent.x = _553.x;\n    tangent.y = _553.y;\n    tangent.z = _553.z;\n    bool _567;\n    if (shading)\n    {\n        _567 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _567 = shading;\n    }\n    if (_567)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_426 & 2) != 0)\n        {\n            vec4 _583 = tangent;\n            vec4 _585 = tangent;\n            vec4 _590 = tangent;\n            vec3 _592 = _590.xyz * inversesqrt(max(dot(_583.xyz, _585.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _592.x;\n            tangent.y = _592.y;\n            tangent.z = _592.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _225 = cross(model[1].xyz, model[2].xyz);\n    float _229 = (dot(model[0].xyz, _225) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_225 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _229, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _229), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _307 = max(fa_material_vs[1].x, 0.0);\n    float _311 = length(v.world_normal);\n    if ((_307 <= 0.0) || (_311 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_311)) * _307);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _104 = fa_mesh_vs_params[11].x > 0.0;\n    bool _111;\n    if (_104)\n    {\n        _111 = p.w > 0.0;\n    }\n    else\n    {\n        _111 = _104;\n    }\n    if (_111)\n    {\n        vec2 _125 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _126 = p;\n        float _129 = p.w;\n        float _140 = p.w;\n        vec2 _141 = (floor(((_126.xy / vec2(_129)) * _125) + vec2(0.5)) / _125) * _140;\n        p.x = _141.x;\n        p.y = _141.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _153;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _153 = uv * p.w;\n    }\n    else\n    {\n        _153 = uv;\n    }\n    return _153;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _624 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _806 = _624.world_pos;\n    fa_world_pos = _806;\n    fa_world_normal = _624.world_normal;\n    fa_world_tangent = _624.world_tangent;\n    fa_vertex_color = _624.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_806, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _624;\n        vec4 param_7 = clip;\n        vec3 param_8 = _806;\n        vec4 _666 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _666;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _677 = fa_retro_snap(param_9);\n    clip = _677;\n    vec2 param_10 = _624.uv;\n    vec4 param_11 = _677;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_385",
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
            "inst_name": "_725",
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
            "inst_name": "_2419",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _165 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_165 >> 16) & 255), float((_165 >> 8) & 255), float(_165 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _362 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _362) & 65535u);\n    return float((weights[i >> 1] >> _362) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _409 = int(fa_skin[1].x);\n    if (_409 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _426 = uintBitsToFloat(weights[i]);\n            int _439 = base + ((int(joints[i]) + ((_426 < 0.0) ? 256 : 0)) * 3);\n            float _442 = abs(_426);\n            int param = _439;\n            r0 += (fa_pal_texel(param) * _442);\n            int param_1 = _439 + 1;\n            r1 += (fa_pal_texel(param_1) * _442);\n            int param_2 = _439 + 2;\n            r2 += (fa_pal_texel(param_2) * _442);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _409)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _493 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_493 == 0.0)\n            {\n                break;\n            }\n            int _504 = base + (param_6 * 3);\n            total += _493;\n            int param_7 = _504;\n            r0 += (fa_pal_texel(param_7) * _493);\n            int param_8 = _504 + 1;\n            r1 += (fa_pal_texel(param_8) * _493);\n            int param_9 = _504 + 2;\n            r2 += (fa_pal_texel(param_9) * _493);\n        }\n        if ((_409 < 8) && (total > 0.0))\n        {\n            vec4 _542 = vec4(total);\n            r0 /= _542;\n            r1 /= _542;\n            r2 /= _542;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _214 = cross(model[1].xyz, model[2].xyz);\n    float _218 = (dot(model[0].xyz, _214) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_214 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _218, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _218), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _296 = max(fa_material_vs[1].x, 0.0);\n    float _300 = length(v.world_normal);\n    if ((_296 <= 0.0) || (_300 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_300)) * _296);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _93 = fa_mesh_vs_params[11].x > 0.0;\n    bool _100;\n    if (_93)\n    {\n        _100 = p.w > 0.0;\n    }\n    else\n    {\n        _100 = _93;\n    }\n    if (_100)\n    {\n        vec2 _114 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _115 = p;\n        float _118 = p.w;\n        float _129 = p.w;\n        vec2 _130 = (floor(((_115.xy / vec2(_118)) * _114) + vec2(0.5)) / _114) * _129;\n        p.x = _130.x;\n        p.y = _130.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _142;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _142 = uv * p.w;\n    }\n    else\n    {\n        _142 = uv;\n    }\n    return _142;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _616 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _793 = _616.world_pos;\n    fa_world_pos = _793;\n    fa_world_normal = _616.world_normal;\n    fa_world_tangent = _616.world_tangent;\n    fa_vertex_color = _616.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_793, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _616;\n        vec4 param_7 = clip;\n        vec3 param_8 = _793;\n        vec4 _658 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _658;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _669 = fa_retro_snap(param_9);\n    clip = _669;\n    vec2 param_10 = _616.uv;\n    vec4 param_11 = _669;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _751 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _751;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 1,
            "stage": "fragment",
            "size": 1056,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_725",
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
            "inst_name": "_2419",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _647 = int(fa_skin[0].y);\n    return (_647 == (-2)) ? fa_anim_header : _647;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _657 = fa_morph_header();\n    if (_657 < 0)\n    {\n        return;\n    }\n    int param = _657;\n    vec4 _666 = fa_pal_texel(param);\n    int _672 = min(int(_666.x), 64);\n    int _676 = int(_666.y);\n    int _681 = max(int(_666.z), 1);\n    int _685 = int(_666.w);\n    int _688 = _685 & 1;\n    int _689 = 1 + _688;\n    int _693 = _689 + ((_685 >> 1) & 1);\n    if (gl_VertexID >= _676)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _733;\n    for (int i = 0; i < _672; i++)\n    {\n        int param_1 = (_657 + 1) + (i >> 1);\n        vec4 _728 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _733 = _728.xy;\n        }\n        else\n        {\n            _733 = _728.zw;\n        }\n        int _751 = ((int(_733.x) * _676) + gl_VertexID) * _693;\n        int param_2 = _751;\n        int param_3 = _681;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _733.y);\n        if (shading)\n        {\n            if (_688 != 0)\n            {\n                int param_4 = _751 + 1;\n                int param_5 = _681;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _733.y);\n            }\n            if ((_685 & 2) != 0)\n            {\n                int param_6 = _751 + _689;\n                int param_7 = _681;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _733.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _810 = tangent;\n    vec3 _812 = _810.xyz + dt;\n    tangent.x = _812.x;\n    tangent.y = _812.y;\n    tangent.z = _812.z;\n    bool _826;\n    if (shading)\n    {\n        _826 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _826 = shading;\n    }\n    if (_826)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_685 & 2) != 0)\n        {\n            vec4 _842 = tangent;\n            vec4 _844 = tangent;\n            vec4 _849 = tangent;\n            vec3 _851 = _849.xyz * inversesqrt(max(dot(_842.xyz, _844.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _851.x;\n            tangent.y = _851.y;\n            tangent.z = _851.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _388 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _388) & 65535u);\n    return float((weights[i >> 1] >> _388) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _435 = int(fa_skin[1].x);\n    if (_435 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _452 = uintBitsToFloat(weights[i]);\n            int _465 = base + ((int(joints[i]) + ((_452 < 0.0) ? 256 : 0)) * 3);\n            float _468 = abs(_452);\n            int param = _465;\n            r0 += (fa_pal_texel(param) * _468);\n            int param_1 = _465 + 1;\n            r1 += (fa_pal_texel(param_1) * _468);\n            int param_2 = _465 + 2;\n            r2 += (fa_pal_texel(param_2) * _468);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _435)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _519 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_519 == 0.0)\n            {\n                break;\n            }\n            int _530 = base + (param_6 * 3);\n            total += _519;\n            int param_7 = _530;\n            r0 += (fa_pal_texel(param_7) * _519);\n            int param_8 = _530 + 1;\n            r1 += (fa_pal_texel(param_8) * _519);\n            int param_9 = _530 + 2;\n            r2 += (fa_pal_texel(param_9) * _519);\n        }\n        if ((_435 < 8) && (total > 0.0))\n        {\n            vec4 _568 = vec4(total);\n            r0 /= _568;\n            r1 /= _568;\n            r2 /= _568;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _322 = max(fa_material_vs[1].x, 0.0);\n    float _326 = length(v.world_normal);\n    if ((_322 <= 0.0) || (_326 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_326)) * _322);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _883 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1075 = _883.world_pos;\n    fa_world_pos = _1075;\n    fa_world_normal = _883.world_normal;\n    fa_world_tangent = _883.world_tangent;\n    fa_vertex_color = _883.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1075, 1.0);\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _883;\n        vec4 param_7 = clip;\n        vec3 param_8 = _1075;\n        vec4 _925 = fa_outline_hull(param_6, param_7, param_8);\n        clip = _925;\n        fa_vertex_color = vec4(fa_material_vs[0].xyz, -1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _936 = fa_retro_snap(param_9);\n    clip = _936;\n    vec2 param_10 = _883.uv;\n    vec4 param_11 = _936;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1038 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1038;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_422",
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
            "inst_name": "_725",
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
            "inst_name": "_2419",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _298 = max(fa_material_vs[1].x, 0.0);\n    float _302 = length(v.world_normal);\n    if ((_298 <= 0.0) || (_302 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_302)) * _298);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _90 = fa_mesh_vs_params[11].x > 0.0;\n    bool _97;\n    if (_90)\n    {\n        _97 = p.w > 0.0;\n    }\n    else\n    {\n        _97 = _90;\n    }\n    if (_97)\n    {\n        vec2 _111 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _112 = p;\n        float _115 = p.w;\n        float _126 = p.w;\n        vec2 _127 = (floor(((_112.xy / vec2(_115)) * _111) + vec2(0.5)) / _111) * _126;\n        p.x = _127.x;\n        p.y = _127.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _139;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _139 = uv * p.w;\n    }\n    else\n    {\n        _139 = uv;\n    }\n    return _139;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _397;\n    if (has_prev)\n    {\n        _397 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _397 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _412 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _676 = _412.world_pos;\n    mat4 _415 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _422 = vec4(_676, 1.0);\n    fa_world_pos = _676;\n    fa_world_normal = _412.world_normal;\n    fa_world_tangent = _412.world_tangent;\n    fa_vertex_color = _412.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _422;\n    vec3 seen = _676;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _412;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _457 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _457;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _462 = fa_retro_snap(param_9);\n    clip = _462;\n    vec2 param_10 = _412.uv;\n    vec4 param_11 = _462;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_415 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_415[0].x, _415[1].x, _415[2].x);\n    fa_pre_r1 = vec3(_415[0].y, _415[1].y, _415[2].y);\n    fa_pre_r2 = vec3(_415[0].z, _415[1].z, _415[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_397)\n    {\n        vec4 _526 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _422).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_676 + (fa_prev_model() * _526).xyz) - (model * _526).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _973 = base_t;\n    _973.x = _258.x;\n    _973.y = _258.y;\n    _973.z = _258.z;\n    base_t = _973;\n    vec4 _274 = (_973 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _916 = i.world_normal;\n    vec2 _939 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _939 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _981 = _337;\n            _981.x = _339.x;\n            _981.y = _339.y;\n            m = _981;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _981;\n            _916 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _984 = mrt;\n    _984.x = _370.x;\n    _984.y = _370.y;\n    _984.z = _370.z;\n    mrt = _984;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _921 = fa_mesh_fs_params[20].x;\n    float _922 = fa_mesh_fs_params[20].y;\n    float _925 = fa_mesh_fs_params[20].z;\n    float _924 = fa_mesh_fs_params[21].w;\n    float _927 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _921 *= _414.y;\n            _922 *= _414.z;\n            _924 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _925 *= mrt.x;\n            _927 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _916, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _921, _922, fa_mesh_fs_params[21].xyz, _924, _925, fa_mesh_fs_params[20].w, _927, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _939);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _787 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _787 = -_787;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _787, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_393",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _198 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_198 >> 16) & 255), float((_198 >> 8) & 255), float(_198 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _414 = int(fa_skin[0].y);\n    return (_414 == (-2)) ? fa_anim_header : _414;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _424 = fa_morph_header();\n    if (_424 < 0)\n    {\n        return;\n    }\n    int param = _424;\n    vec4 _433 = fa_pal_texel(param);\n    int _439 = min(int(_433.x), 64);\n    int _443 = int(_433.y);\n    int _448 = max(int(_433.z), 1);\n    int _452 = int(_433.w);\n    int _455 = _452 & 1;\n    int _456 = 1 + _455;\n    int _460 = _456 + ((_452 >> 1) & 1);\n    if (gl_VertexID >= _443)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _500;\n    for (int i = 0; i < _439; i++)\n    {\n        int param_1 = (_424 + 1) + (i >> 1);\n        vec4 _495 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _500 = _495.xy;\n        }\n        else\n        {\n            _500 = _495.zw;\n        }\n        int _518 = ((int(_500.x) * _443) + gl_VertexID) * _460;\n        int param_2 = _518;\n        int param_3 = _448;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _500.y);\n        if (shading)\n        {\n            if (_455 != 0)\n            {\n                int param_4 = _518 + 1;\n                int param_5 = _448;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _500.y);\n            }\n            if ((_452 & 2) != 0)\n            {\n                int param_6 = _518 + _456;\n                int param_7 = _448;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _500.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _577 = tangent;\n    vec3 _579 = _577.xyz + dt;\n    tangent.x = _579.x;\n    tangent.y = _579.y;\n    tangent.z = _579.z;\n    bool _593;\n    if (shading)\n    {\n        _593 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _593 = shading;\n    }\n    if (_593)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_452 & 2) != 0)\n        {\n            vec4 _609 = tangent;\n            vec4 _611 = tangent;\n            vec4 _616 = tangent;\n            vec3 _618 = _616.xyz * inversesqrt(max(dot(_609.xyz, _611.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _618.x;\n            tangent.y = _618.y;\n            tangent.z = _618.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _333 = max(fa_material_vs[1].x, 0.0);\n    float _337 = length(v.world_normal);\n    if ((_333 <= 0.0) || (_337 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_337)) * _333);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _126 = fa_mesh_vs_params[11].x > 0.0;\n    bool _133;\n    if (_126)\n    {\n        _133 = p.w > 0.0;\n    }\n    else\n    {\n        _133 = _126;\n    }\n    if (_133)\n    {\n        vec2 _147 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _148 = p;\n        float _151 = p.w;\n        float _162 = p.w;\n        vec2 _163 = (floor(((_148.xy / vec2(_151)) * _147) + vec2(0.5)) / _147) * _162;\n        p.x = _163.x;\n        p.y = _163.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _175;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _175 = uv * p.w;\n    }\n    else\n    {\n        _175 = uv;\n    }\n    return _175;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _645 = fa_pal_texel(param);\n    int _650 = min(int(_645.x), 64);\n    int _654 = int(_645.y);\n    int _659 = max(int(_645.z), 1);\n    int _663 = int(_645.w);\n    int _671 = (1 + (_663 & 1)) + ((_663 >> 1) & 1);\n    if (gl_VertexID >= _654)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _702;\n    for (int i = 0; i < _650; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _697 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _702 = _697.xy;\n        }\n        else\n        {\n            _702 = _697.zw;\n        }\n        int param_2 = ((int(_702.x) * _654) + gl_VertexID) * _671;\n        int param_3 = _659;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _702.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _738 = int(fa_skin[0].z);\n    int hp = _738;\n    if (_738 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _851;\n    if (has_prev)\n    {\n        _851 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _851 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _866 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1152 = _866.world_pos;\n    mat4 _869 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _876 = vec4(_1152, 1.0);\n    fa_world_pos = _1152;\n    fa_world_normal = _866.world_normal;\n    fa_world_tangent = _866.world_tangent;\n    fa_vertex_color = _866.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _876;\n    vec3 seen = _1152;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _866;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _911 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _911;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _916 = fa_retro_snap(param_9);\n    clip = _916;\n    vec2 param_10 = _866.uv;\n    vec4 param_11 = _916;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_869 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_869[0].x, _869[1].x, _869[2].x);\n    fa_pre_r1 = vec3(_869[0].y, _869[1].y, _869[2].y);\n    fa_pre_r2 = vec3(_869[0].z, _869[1].z, _869[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_851)\n    {\n        vec4 _979 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _876).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1152 + (fa_prev_model() * _979).xyz) - (model * _979).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_411",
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
            "inst_name": "_847",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _190 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_190 >> 16) & 255), float((_190 >> 8) & 255), float(_190 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _391 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _391) & 65535u);\n    return float((weights[i >> 1] >> _391) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _437 = int(fa_skin[1].x);\n    if (_437 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _454 = uintBitsToFloat(weights[i]);\n            int _467 = base + ((int(joints[i]) + ((_454 < 0.0) ? 256 : 0)) * 3);\n            float _470 = abs(_454);\n            int param = _467;\n            r0 += (fa_pal_texel(param) * _470);\n            int param_1 = _467 + 1;\n            r1 += (fa_pal_texel(param_1) * _470);\n            int param_2 = _467 + 2;\n            r2 += (fa_pal_texel(param_2) * _470);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _437)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _521 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_521 == 0.0)\n            {\n                break;\n            }\n            int _532 = base + (param_6 * 3);\n            total += _521;\n            int param_7 = _532;\n            r0 += (fa_pal_texel(param_7) * _521);\n            int param_8 = _532 + 1;\n            r1 += (fa_pal_texel(param_8) * _521);\n            int param_9 = _532 + 2;\n            r2 += (fa_pal_texel(param_9) * _521);\n        }\n        if ((_437 < 8) && (total > 0.0))\n        {\n            vec4 _570 = vec4(total);\n            r0 /= _570;\n            r1 /= _570;\n            r2 /= _570;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _245 = cross(model[1].xyz, model[2].xyz);\n    float _249 = (dot(model[0].xyz, _245) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_245 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _249, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _249), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _325 = max(fa_material_vs[1].x, 0.0);\n    float _329 = length(v.world_normal);\n    if ((_325 <= 0.0) || (_329 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_329)) * _325);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _118 = fa_mesh_vs_params[11].x > 0.0;\n    bool _125;\n    if (_118)\n    {\n        _125 = p.w > 0.0;\n    }\n    else\n    {\n        _125 = _118;\n    }\n    if (_125)\n    {\n        vec2 _139 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _140 = p;\n        float _143 = p.w;\n        float _154 = p.w;\n        vec2 _155 = (floor(((_140.xy / vec2(_143)) * _139) + vec2(0.5)) / _139) * _154;\n        p.x = _155.x;\n        p.y = _155.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _167;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _167 = uv * p.w;\n    }\n    else\n    {\n        _167 = uv;\n    }\n    return _167;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _655 = int(fa_skin[1].x);\n    if (_655 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _672 = uintBitsToFloat(weights[i]);\n            int _684 = base + ((int(joints[i]) + ((_672 < 0.0) ? 256 : 0)) * 3);\n            float _687 = abs(_672);\n            int param = _684;\n            r0 += (fa_prev_pal_texel(param) * _687);\n            int param_1 = _684 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _687);\n            int param_2 = _684 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _687);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _655)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _738 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_738 == 0.0)\n            {\n                break;\n            }\n            int _749 = base + (param_6 * 3);\n            total += _738;\n            int param_7 = _749;\n            r0 += (fa_prev_pal_texel(param_7) * _738);\n            int param_8 = _749 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _738);\n            int param_9 = _749 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _738);\n        }\n        if ((_655 < 8) && (total > 0.0))\n        {\n            vec4 _787 = vec4(total);\n            r0 /= _787;\n            r1 /= _787;\n            r2 /= _787;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1109 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1109;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _909;\n    if (has_prev)\n    {\n        _909 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _909 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _924 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1214 = _924.world_pos;\n    mat4 _927 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _934 = vec4(_1214, 1.0);\n    fa_world_pos = _1214;\n    fa_world_normal = _924.world_normal;\n    fa_world_tangent = _924.world_tangent;\n    fa_vertex_color = _924.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _934;\n    vec3 seen = _1214;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _924;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _969 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _969;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _974 = fa_retro_snap(param_9);\n    clip = _974;\n    vec2 param_10 = _924.uv;\n    vec4 param_11 = _974;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_927 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_927[0].x, _927[1].x, _927[2].x);\n    fa_pre_r1 = vec3(_927[0].y, _927[1].y, _927[2].y);\n    fa_pre_r2 = vec3(_927[0].z, _927[1].z, _927[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_909)\n    {\n        vec4 _1038 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _934).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1214 + (fa_prev_model() * _1038).xyz) - (model * _1038).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1169 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1169;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_425",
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
            "inst_name": "_905",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[2];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _221 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_221 >> 16) & 255), float((_221 >> 8) & 255), float(_221 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _897 = int(fa_skin[0].y);\n    return (_897 == (-2)) ? fa_anim_header : _897;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _907 = fa_morph_header();\n    if (_907 < 0)\n    {\n        return;\n    }\n    int param = _907;\n    vec4 _916 = fa_pal_texel(param);\n    int _922 = min(int(_916.x), 64);\n    int _926 = int(_916.y);\n    int _931 = max(int(_916.z), 1);\n    int _935 = int(_916.w);\n    int _938 = _935 & 1;\n    int _939 = 1 + _938;\n    int _943 = _939 + ((_935 >> 1) & 1);\n    if (gl_VertexID >= _926)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _983;\n    for (int i = 0; i < _922; i++)\n    {\n        int param_1 = (_907 + 1) + (i >> 1);\n        vec4 _978 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _983 = _978.xy;\n        }\n        else\n        {\n            _983 = _978.zw;\n        }\n        int _1001 = ((int(_983.x) * _926) + gl_VertexID) * _943;\n        int param_2 = _1001;\n        int param_3 = _931;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _983.y);\n        if (shading)\n        {\n            if (_938 != 0)\n            {\n                int param_4 = _1001 + 1;\n                int param_5 = _931;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _983.y);\n            }\n            if ((_935 & 2) != 0)\n            {\n                int param_6 = _1001 + _939;\n                int param_7 = _931;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _983.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1060 = tangent;\n    vec3 _1062 = _1060.xyz + dt;\n    tangent.x = _1062.x;\n    tangent.y = _1062.y;\n    tangent.z = _1062.z;\n    bool _1076;\n    if (shading)\n    {\n        _1076 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1076 = shading;\n    }\n    if (_1076)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_935 & 2) != 0)\n        {\n            vec4 _1092 = tangent;\n            vec4 _1094 = tangent;\n            vec4 _1099 = tangent;\n            vec3 _1101 = _1099.xyz * inversesqrt(max(dot(_1092.xyz, _1094.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1101.x;\n            tangent.y = _1101.y;\n            tangent.z = _1101.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _422 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _422) & 65535u);\n    return float((weights[i >> 1] >> _422) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _468 = int(fa_skin[1].x);\n    if (_468 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _485 = uintBitsToFloat(weights[i]);\n            int _498 = base + ((int(joints[i]) + ((_485 < 0.0) ? 256 : 0)) * 3);\n            float _501 = abs(_485);\n            int param = _498;\n            r0 += (fa_pal_texel(param) * _501);\n            int param_1 = _498 + 1;\n            r1 += (fa_pal_texel(param_1) * _501);\n            int param_2 = _498 + 2;\n            r2 += (fa_pal_texel(param_2) * _501);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _468)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _552 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_552 == 0.0)\n            {\n                break;\n            }\n            int _563 = base + (param_6 * 3);\n            total += _552;\n            int param_7 = _563;\n            r0 += (fa_pal_texel(param_7) * _552);\n            int param_8 = _563 + 1;\n            r1 += (fa_pal_texel(param_8) * _552);\n            int param_9 = _563 + 2;\n            r2 += (fa_pal_texel(param_9) * _552);\n        }\n        if ((_468 < 8) && (total > 0.0))\n        {\n            vec4 _601 = vec4(total);\n            r0 /= _601;\n            r1 /= _601;\n            r2 /= _601;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _276 = cross(model[1].xyz, model[2].xyz);\n    float _280 = (dot(model[0].xyz, _276) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_276 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _280, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _280), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_outline_hull(VertexData v, vec4 clip, inout vec3 world)\n{\n    float _356 = max(fa_material_vs[1].x, 0.0);\n    float _360 = length(v.world_normal);\n    if ((_356 <= 0.0) || (_360 < 9.9999999747524270787835121154785e-07))\n    {\n        return clip;\n    }\n    world = v.world_pos + ((v.world_normal / vec3(_360)) * _356);\n    return mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(world, 1.0);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _149 = fa_mesh_vs_params[11].x > 0.0;\n    bool _156;\n    if (_149)\n    {\n        _156 = p.w > 0.0;\n    }\n    else\n    {\n        _156 = _149;\n    }\n    if (_156)\n    {\n        vec2 _170 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _171 = p;\n        float _174 = p.w;\n        float _185 = p.w;\n        vec2 _186 = (floor(((_171.xy / vec2(_174)) * _170) + vec2(0.5)) / _170) * _185;\n        p.x = _186.x;\n        p.y = _186.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _198;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _198 = uv * p.w;\n    }\n    else\n    {\n        _198 = uv;\n    }\n    return _198;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _686 = int(fa_skin[1].x);\n    if (_686 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _703 = uintBitsToFloat(weights[i]);\n            int _715 = base + ((int(joints[i]) + ((_703 < 0.0) ? 256 : 0)) * 3);\n            float _718 = abs(_703);\n            int param = _715;\n            r0 += (fa_prev_pal_texel(param) * _718);\n            int param_1 = _715 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _718);\n            int param_2 = _715 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _718);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _686)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _769 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_769 == 0.0)\n            {\n                break;\n            }\n            int _780 = base + (param_6 * 3);\n            total += _769;\n            int param_7 = _780;\n            r0 += (fa_prev_pal_texel(param_7) * _769);\n            int param_8 = _780 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _769);\n            int param_9 = _780 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _769);\n        }\n        if ((_686 < 8) && (total > 0.0))\n        {\n            vec4 _818 = vec4(total);\n            r0 /= _818;\n            r1 /= _818;\n            r2 /= _818;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1128 = fa_pal_texel(param);\n    int _1133 = min(int(_1128.x), 64);\n    int _1137 = int(_1128.y);\n    int _1142 = max(int(_1128.z), 1);\n    int _1146 = int(_1128.w);\n    int _1154 = (1 + (_1146 & 1)) + ((_1146 >> 1) & 1);\n    if (gl_VertexID >= _1137)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1185;\n    for (int i = 0; i < _1133; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1180 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1185 = _1180.xy;\n        }\n        else\n        {\n            _1185 = _1180.zw;\n        }\n        int param_2 = ((int(_1185.x) * _1137) + gl_VertexID) * _1154;\n        int param_3 = _1142;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1185.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1221 = int(fa_skin[0].z);\n    int hp = _1221;\n    if (_1221 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1528 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1528) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1329;\n    if (has_prev)\n    {\n        _1329 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1329 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1344 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1651 = _1344.world_pos;\n    mat4 _1347 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1354 = vec4(_1651, 1.0);\n    fa_world_pos = _1651;\n    fa_world_normal = _1344.world_normal;\n    fa_world_tangent = _1344.world_tangent;\n    fa_vertex_color = _1344.color;\n    vec4 clip = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1354;\n    vec3 seen = _1651;\n    if (fa_mesh_vs_params[15].z > 0.5)\n    {\n        VertexData param_6 = _1344;\n        vec4 param_7 = clip;\n        vec3 param_8 = seen;\n        vec4 _1389 = fa_outline_hull(param_6, param_7, param_8);\n        seen = param_8;\n        clip = _1389;\n        fa_vertex_color = vec4(1.0);\n    }\n    vec4 param_9 = clip;\n    vec4 _1394 = fa_retro_snap(param_9);\n    clip = _1394;\n    vec2 param_10 = _1344.uv;\n    vec4 param_11 = _1394;\n    fa_uv = fa_retro_uv_out(param_10, param_11);\n    fa_pre_depth = -(_1347 * vec4(seen, 1.0)).z;\n    fa_pre_r0 = vec3(_1347[0].x, _1347[1].x, _1347[2].x);\n    fa_pre_r1 = vec3(_1347[0].y, _1347[1].y, _1347[2].y);\n    fa_pre_r2 = vec3(_1347[0].z, _1347[1].z, _1347[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1329)\n    {\n        vec4 _1457 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1354).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1651 + (fa_prev_model() * _1457).xyz) - (model * _1457).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1610 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1610;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_456",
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
            "inst_name": "_1325",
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
  },
  "outline": true
}
