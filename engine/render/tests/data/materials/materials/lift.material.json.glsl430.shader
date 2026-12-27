{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "e2b3fe2231edcaa25d5bb9a231293e35dfc9514abde64760b09195950b157c7d",
  "slang": "glsl430",
  "params": [
    "offset"
  ],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _292 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _434 = _292.uv;\n    VertexData param_6 = _292;\n    vertex(param_6);\n    _434 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _323 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _323;\n    vec4 param_7 = _323;\n    vec4 _326 = fa_retro_snap(param_7);\n    clip = _326;\n    vec2 param_8 = _434;\n    vec4 param_9 = _326;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5125[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8316;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8316 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8316 = uv;\n    }\n    return _8316;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1683 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    bool _1698;\n    if (!_1690)\n    {\n        _1698 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1698 = _1690;\n    }\n    bool _1705;\n    if (!_1698)\n    {\n        _1705 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1705 = _1698;\n    }\n    bool _1712;\n    if (!_1705)\n    {\n        _1712 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1712 = _1705;\n    }\n    if (_1712)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1722 = vec4(world_pos, 1.0);\n    float _1728 = dot(fa_mesh_fs_params[16], _1722);\n    if (!(_1728 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1750 = vec2(dot(fa_mesh_fs_params[14], _1722), dot(fa_mesh_fs_params[15], _1722)) / vec2(_1728);\n    int _1754 = int(fa_mesh_fs_params[18].x);\n    int _1758 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1758) + clamp(int(floor(((_1750.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1758 - 1)) * _1754)) + clamp(int(floor(((_1750.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1754 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1834 = fa_cluster_texel(param);\n    return ivec2(int(_1834.x), int(_1834.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7071 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7074 = fwidth(_7071);\n    bool _7077 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7084;\n    if (!_7077)\n    {\n        _7084 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7084 = _7077;\n    }\n    if (_7084)\n    {\n        fa_rt_slope = min(1.5 * _7074, 0.100000001490116119384765625 * _7071);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7100 = fa_cluster_lookup(param);\n    fa_cl_slot = _7100.x;\n    fa_cl_local = _7100.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8300 = fa_linear_to_srgb(param);\n        c = _8300;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8308 = fa_srgb_to_linear(param_1);\n            c = _8308;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _609;\n    if (i.front_facing)\n    {\n        _609 = i.world_normal;\n    }\n    else\n    {\n        _609 = -i.world_normal;\n    }\n    vec3 _633 = normalize(i.world_tangent.xyz - (_609 * dot(_609, i.world_tangent.xyz)));\n    vec3 _660 = normalize(((_633 * m.x) + ((cross(_609, _633) * i.world_tangent.w) * m.y)) + (_609 * m.z));\n    vec3 _663;\n    if (i.front_facing)\n    {\n        _663 = _660;\n    }\n    else\n    {\n        _663 = -_660;\n    }\n    return _663;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8462 = fa_tex_fix(param_2, param_3);\n    vec4 _11885 = base_t;\n    _11885.x = _8462.x;\n    _11885.y = _8462.y;\n    _11885.z = _8462.z;\n    base_t = _11885;\n    vec4 _8476 = (_11885 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _11607 = i.world_normal;\n    vec2 _11630 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _8511 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_8511 * 2.0) - vec3(1.0);\n        bool _8518 = fa_mesh_fs_params[57].w > 0.5;\n        bool _8525;\n        if (_8518)\n        {\n            _8525 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _8525 = _8518;\n        }\n        if (_8525)\n        {\n            _11630 = m.xy;\n        }\n        else\n        {\n            vec3 _8534 = m;\n            vec2 _8536 = _8534.xy * fa_mesh_fs_params[6].x;\n            vec3 _11893 = _8534;\n            _11893.x = _8536.x;\n            _11893.y = _8536.y;\n            m = _11893;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _11893;\n            _11607 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _8566 = fa_tex_fix(param_12, param_13);\n    vec4 _11896 = mrt;\n    _11896.x = _8566.x;\n    _11896.y = _8566.y;\n    _11896.z = _8566.z;\n    mrt = _11896;\n    vec4 _8596 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _8596.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _8607 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _8639 = fa_tex_fix(param_20, param_21);\n    float _11612 = fa_mesh_fs_params[20].x;\n    float _11613 = fa_mesh_fs_params[20].y;\n    float _11616 = fa_mesh_fs_params[20].z;\n    float _11615 = fa_mesh_fs_params[21].w;\n    float _11618 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _11612 *= _8607.y;\n            _11613 *= _8607.z;\n            _11615 *= _8596.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _11616 *= mrt.x;\n            _11618 *= mrt.w;\n        }\n    }\n    return Surface(_8476.xyz, _8476.w, _11607, clamp(fa_mesh_fs_params[5].x * _8566.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _8566.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_8607.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _8639), _11612, _11613, fa_mesh_fs_params[21].xyz, _11615, _11616, fa_mesh_fs_params[20].w, _11618, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _11630);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1914 = rect.zw - rect.xy;\n    vec2 _1918 = _1914 * atlas;\n    vec2 _1922 = ddx * _1918;\n    vec2 _1926 = ddy * _1918;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1914), clamp(0.5 * log2(max(max(dot(_1922, _1922), dot(_1926, _1926)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1959 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1966;\n    if (!_1959)\n    {\n        _1966 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1966 = _1959;\n    }\n    if (_1966)\n    {\n        return;\n    }\n    vec3 _1972 = dFdx(world_pos);\n    vec3 _1975 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1979 = fa_cluster_texel(param);\n    int _1983 = int(_1979.w);\n    if (_1983 < 1)\n    {\n        return;\n    }\n    int _1993 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1993;\n    vec4 _1997 = fa_light_texel(param_1);\n    vec2 _2000 = _1997.yz;\n    int _2004 = int(_1997.w);\n    int param_2 = _1993 + 1;\n    vec4 _2009 = fa_light_texel(param_2);\n    float _2010 = _2009.x;\n    int _2016 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2020 = int(_1979.z);\n    vec3 _2285;\n    for (int k = 0; k < _1983; k++)\n    {\n        int _2033 = _2020 + k;\n        int param_3 = _2004 + (_2033 >> 2);\n        int _2050 = (_1993 + 2) + (int(fa_light_texel(param_3)[_2033 & 3]) * 7);\n        int param_4 = _2050 + 6;\n        vec4 _2055 = fa_light_texel(param_4);\n        if (((int(_2055.w + 0.5) >> _2016) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2050;\n        vec4 _2070 = fa_light_texel(param_5);\n        int param_6 = _2050 + 1;\n        vec4 _2075 = fa_light_texel(param_6);\n        int param_7 = _2050 + 2;\n        vec4 _2080 = fa_light_texel(param_7);\n        vec3 _2083 = _2070.xyz;\n        float _2088 = dot(_2083, world_pos) + _2070.w;\n        vec3 _2090 = _2075.xyz;\n        float _2095 = dot(_2090, world_pos) + _2075.w;\n        vec3 _2097 = _2080.xyz;\n        float _2102 = dot(_2097, world_pos) + _2080.w;\n        bool _2107 = abs(_2088) > 0.5;\n        bool _2115;\n        if (!_2107)\n        {\n            _2115 = abs(_2095) > 0.5;\n        }\n        else\n        {\n            _2115 = _2107;\n        }\n        bool _2123;\n        if (!_2115)\n        {\n            _2123 = abs(_2102) > 0.5;\n        }\n        else\n        {\n            _2123 = _2115;\n        }\n        if (_2123)\n        {\n            continue;\n        }\n        float _2138 = clamp(dot(geo_normal, normalize(_2097)) * _2055.z, 0.0, 1.0);\n        if (_2138 <= 0.0)\n        {\n            continue;\n        }\n        float _2158 = (clamp((0.5 - abs(_2102)) * 10.0, 0.0, 1.0) * _2138) * _2055.x;\n        vec2 _2166 = vec2(_2088 + 0.5, 0.5 - _2095);\n        vec2 _2176 = vec2(dot(_2083, _1972), dot(_2090, _1972));\n        vec2 _2186 = vec2(dot(_2083, _1975), dot(_2090, _1975));\n        int param_8 = _2050 + 5;\n        vec4 _2191 = fa_light_texel(param_8);\n        int param_9 = _2050 + 3;\n        vec4 _2196 = fa_light_texel(param_9);\n        int param_10 = _2050 + 4;\n        vec4 _2201 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2191.xyz;\n        bool _2211 = _2196.z > _2196.x;\n        if (_2211)\n        {\n            vec4 param_11 = _2196;\n            vec2 param_12 = _2166;\n            vec2 param_13 = _2000;\n            vec2 param_14 = _2176;\n            vec2 param_15 = _2186;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2010 > 0.5) && (_2010 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2237 = fa_dc_to_linear(param_16);\n                vec4 _11708 = tx;\n                _11708.x = _2237.x;\n                _11708.y = _2237.y;\n                _11708.z = _2237.z;\n                tx = _11708;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2158 * tex_a) * _2191.w, 0.0, 1.0)));\n        if (_2201.z > _2201.x)\n        {\n            vec4 param_17 = _2201;\n            vec2 param_18 = _2166;\n            vec2 param_19 = _2000;\n            vec2 param_20 = _2176;\n            vec2 param_21 = _2186;\n            vec4 _2281 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2010 > 1.5)\n            {\n                vec3 param_22 = _2281.xyz;\n                vec3 _2291 = fa_dc_to_srgb(param_22);\n                _2285 = _2291;\n            }\n            else\n            {\n                _2285 = _2281.xyz;\n            }\n            vec3 _2300 = (_2285 * 2.0) - vec3(1.0);\n            vec2 _2305 = _2300.xy * _2055.y;\n            vec3 _2327 = (normalize(_2083) * _2305.x) + (normalize(_2090) * _2305.y);\n            vec3 _2330 = normalize(normal);\n            normal = normalize(mix(_2330, normalize((_2330 * max(_2300.z, 0.0500000007450580596923828125)) + (_2327 - (_2330 * dot(_2330, _2327)))), vec3(clamp(_2158 * (_2211 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8968 = ix < org.x;\n    bool _8977;\n    if (!_8968)\n    {\n        _8977 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8977 = _8968;\n    }\n    bool _8985;\n    if (!_8977)\n    {\n        _8985 = iz < org.y;\n    }\n    else\n    {\n        _8985 = _8977;\n    }\n    bool _8994;\n    if (!_8985)\n    {\n        _8994 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8994 = _8985;\n    }\n    if (_8994)\n    {\n        return 0.0;\n    }\n    int _9004 = ((ix & 31) * 32) + (iz & 31);\n    int _9009 = base + (_9004 >> 2);\n    vec4 _9020 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9009 & 1023, _9009 >> 10), 0);\n    int _9023 = _9004 & 3;\n    float _9027;\n    if (_9023 == 0)\n    {\n        _9027 = _9020.x;\n    }\n    else\n    {\n        float _9035;\n        if (_9023 == 1)\n        {\n            _9035 = _9020.y;\n        }\n        else\n        {\n            float _9043;\n            if (_9023 == 2)\n            {\n                _9043 = _9020.z;\n            }\n            else\n            {\n                _9043 = _9020.w;\n            }\n            _9035 = _9043;\n        }\n        _9027 = _9035;\n    }\n    return float(y < (_9027 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9073 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9078 = _9073.xz - vec2(0.5);\n    vec2 _9081 = floor(_9078);\n    vec2 _9085 = _9078 - _9081;\n    int _9089 = int(_9081.x);\n    int _9093 = int(_9081.y);\n    int _9097 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9105 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9089;\n    int param_1 = _9093;\n    float _9113 = _9073.y;\n    float param_2 = _9113;\n    int param_3 = _9097;\n    ivec2 param_4 = _9105;\n    int _9121 = _9089 + 1;\n    int param_5 = _9121;\n    int param_6 = _9093;\n    float param_7 = _9113;\n    int param_8 = _9097;\n    ivec2 param_9 = _9105;\n    int _9135 = _9093 + 1;\n    int param_10 = _9089;\n    int param_11 = _9135;\n    float param_12 = _9113;\n    int param_13 = _9097;\n    ivec2 param_14 = _9105;\n    int param_15 = _9121;\n    int param_16 = _9135;\n    float param_17 = _9113;\n    int param_18 = _9097;\n    ivec2 param_19 = _9105;\n    float _9165 = _9085.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9165), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9165), _9085.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8755 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8765 = _8755 + vec3(dot(_8755, _8755.yzx + vec3(33.3300018310546875)));\n    return fract((_8765.x + _8765.y) * _8765.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8779 = floor(p);\n    vec2 _8782 = fract(p);\n    vec2 _8790 = (_8782 * _8782) * (vec2(3.0) - (_8782 * 2.0));\n    vec2 _8795 = mod(_8779, vec2(period));\n    vec2 _8802 = mod(_8779 + vec2(1.0), vec2(period));\n    vec2 param = _8795;\n    vec2 param_1 = vec2(_8802.x, _8795.y);\n    float _8814 = _8790.x;\n    vec2 param_2 = vec2(_8795.x, _8802.y);\n    vec2 param_3 = _8802;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8814), mix(fa_hash21(param_2), fa_hash21(param_3), _8814), _8790.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8857 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8857 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8865 = xz * 3.0;\n    vec2 _8871 = mod(floor(_8865), vec2(3840.0));\n    vec2 param = _8871 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8889 = fract(_8865) - vec2(0.5);\n    vec2 param_1 = _8871 + vec2(3.0);\n    vec2 param_2 = _8871 + vec2(29.0);\n    vec2 _8907 = _8889 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8871 + vec2(17.0);\n    float _8919 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8922 = length(_8907);\n    float _8927 = _8922 - (_8919 * 0.3499999940395355224609375);\n    return (_8907 / vec2(max(_8922, 9.9999997473787516355514526367188e-05))) * ((sin(_8927 * 70.0) * (((1.0 - _8919) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8927)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8889.x), abs(_8889.y))))) * _8857);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9181 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9181;\n    float _9185 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9185;\n    float _9189 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9189;\n    if (((_9181 <= 0.0) && (_9185 <= 0.0)) && (_9189 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9207 = 1.0 - fa_shelter(param);\n    float _9209 = wet;\n    float _9210 = _9209 * _9207;\n    wet = _9210;\n    float _9212 = snow;\n    float _9213 = _9212 * _9207;\n    snow = _9213;\n    float _9215 = pud;\n    float _9216 = _9215 * _9207;\n    pud = _9216;\n    if (((_9210 <= 0.0) && (_9213 <= 0.0)) && (_9216 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9231 = s.normal;\n    float _9235 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9231).y);\n    float _9238 = s.metallic;\n    float _9240 = 1.0 - clamp(_9238, 0.0, 1.0);\n    float _9244 = 1.0 - _9235;\n    float _9245 = wet * _9244;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9245) * _9240));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9245);\n    float _9268 = (0.300000011920928955078125 * _9245) * _9240;\n    if (_9268 > s.clearcoat)\n    {\n        s.clearcoat = _9268;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9281;\n    if (pud > 0.0)\n    {\n        _9281 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9281 = 0.0;\n    }\n    if (_9281 > 0.0)\n    {\n        vec2 _9299 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9299 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9299 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9332 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9281) * _9244;\n        if (_9332 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9332));\n            float _9347 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9347 > 0.0)\n            {\n                vec2 param_5 = _9299;\n                float param_6 = _9347;\n                float param_7 = fa_footprint;\n                vec2 _9359 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9359.x, 0.0, _9359.y) * _9332);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9332));\n            s.metallic *= (1.0 - _9332);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9332);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9332);\n            s.clearcoat = max(s.clearcoat, _9332);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9235 * 0.949999988079071044921875));\n    s.metallic *= _9244;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9235);\n    s.clearcoat *= _9244;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5050 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5058 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5061 = int(_5050);\n    int _5064 = int(_5058);\n    float _5074 = _5058 - float(_5064);\n    int _5129 = (_5061 * 9) + _5064;\n    int _5149 = ((_5061 + 1) * 9) + _5064;\n    return mix(mix(_5125[_5129], _5125[_5129 + 1], _5074), mix(_5125[_5149], _5125[_5149 + 1], _5074), _5050 - float(_5061));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _11516 = false;\n    float _11517 = 1.0;\n    float _11518 = 1.0;\n    float _11519 = 1.0;\n    float _11520 = 0.0;\n    float _11521 = 0.0;\n    float _11522 = 0.0;\n    float _11523 = 0.0;\n    float _11525 = 1.0;\n    bool _11526 = false;\n    vec3 _11527 = vec3(0.0);\n    float _11528 = 1.0;\n    float _11529 = 1.0;\n    float _11530 = 1.0;\n    float _11531 = 0.0;\n    float _11532 = 0.0;\n    vec3 _11533 = vec3(1.0, 0.0, 0.0);\n    vec3 _11534 = vec3(0.0, 0.0, 1.0);\n    float _11535 = 1.0;\n    float _11536 = 1.0;\n    bool _11537 = false;\n    float _11538 = 0.0;\n    vec3 _11539 = vec3(1.0, 0.0, 0.0);\n    float _11540 = 0.0;\n    float _11541 = 0.0;\n    vec3 _11542 = vec3(1.0);\n    float _11543 = 0.0;\n    float _5209 = clamp(s.specular, 0.0, 1.0);\n    float _5213 = clamp(s.ior, 1.0, 3.0);\n    bool _5218 = (_5209 != 1.0) || (_5213 != 1.5);\n    bool _5227;\n    if (!_5218)\n    {\n        _5227 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5227 = _5218;\n    }\n    if (_5227)\n    {\n        float _5235 = (_5213 - 1.0) / (_5213 + 1.0);\n        f0 = mix(min(vec3(_5235 * _5235) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5209, s.albedo, vec3(metallic));\n        _11517 = mix(_5209, 1.0, metallic);\n        _11516 = true;\n    }\n    float _5262 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5262 > 0.0)\n    {\n        float _5270 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _11520 = _5262;\n        _11521 = _5270;\n        float _5277 = _5270 * _5270;\n        _11522 = _5277;\n        _11523 = _5277 * _5277;\n        float _5289 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _11525 = _5289;\n        _11518 = 1.0 - (_5262 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5289, 0.0, 1.0), 5.0))));\n        _11516 = true;\n    }\n    vec3 _5308 = max(s.sheen_color, vec3(0.0));\n    float _5317 = max(_5308.x, max(_5308.y, _5308.z));\n    if (_5317 > 0.0)\n    {\n        float _5325 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _11526 = true;\n        _11527 = _5308;\n        _11528 = _5325;\n        _11529 = _5325 * _5325;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5325;\n        float _5342 = fa_sheen_albedo(param, param_1);\n        _11531 = _5342;\n        _11530 = 1.0 - min(_5317 * _5342, 1.0);\n        _11516 = true;\n    }\n    _11519 = _11518 * _11530;\n    float _5361 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5361 != 0.0)\n    {\n        vec3 _5376 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5376;\n        if (dot(_5376, _5376) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5388 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5388.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5388.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5388.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5392 = t;\n        vec3 _5393 = normalize(_5392);\n        t = _5393;\n        vec3 _5418 = normalize((_5393 * cos(s.anisotropy_rotation)) + ((cross(n, _5393) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _11533 = _5418;\n        _11534 = cross(n, _5418);\n        float _5428 = roughness * roughness;\n        float _5434 = mix(_5428, 1.0, _5361 * _5361);\n        bool _5436 = _5361 > 0.0;\n        _11535 = _5436 ? _5434 : _5428;\n        _11536 = _5436 ? _5428 : _5434;\n        _11532 = _5361;\n        _11516 = true;\n    }\n    float _5453 = clamp(s.hair, 0.0, 1.0);\n    if (_5453 > 0.0)\n    {\n        vec3 _5468 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5468;\n        if (dot(_5468, _5468) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5479 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_5479.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5479.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5479.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5483 = t_1;\n        vec3 _5484 = normalize(_5483);\n        t_1 = _5484;\n        vec3 _5493 = cross(n, _5484) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _11539 = normalize((t_1 * s.hair_flow.x) + (_5493 * s.hair_flow.y));\n        }\n        else\n        {\n            _11539 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_5493 * sin(s.anisotropy_rotation)));\n        }\n        _11537 = true;\n        _11538 = _5453;\n        _11540 = clamp(s.hair_shift, -1.0, 1.0);\n        _11541 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _11542 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _11543 = clamp(s.hair_wrap, 0.0, 1.0) * _5453;\n        _11516 = true;\n    }\n    return FaLayers(_11516, _11517, _11518, _11519, _11520, _11521, _11522, _11523, i.world_normal, _11525, _11526, _11527, _11528, _11529, _11530, _11531, _11532, _11533, _11534, _11535, _11536, _11537, _11538, _11539, _11540, _11541, _11542, _11543);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4205 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4205;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _4861 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _4866 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_4861 > 0.0005000000237487256526947021484375)\n    {\n        if (_4866)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _4861;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _4861;\n        }\n    }\n    bool _4917 = fa_mesh_fs_params[42].w > 0.0;\n    if (_4917)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _4948 = fa_mesh_fs_params[47].w > 0.0;\n    if (_4948)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_4866 || _4917) || _4948)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4225 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4228 = _4225.x;\n    float _4230 = _4225.z;\n    vec2 e = vec2(_4228, _4230);\n    if (_4225.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4230)) * ((_4228 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4228)) * ((_4230 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9448 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9453 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9458 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9463 = fa_light_texel(param_3);\n    bool _9466 = _9463.z < 0.5;\n    bool _9474;\n    if (!_9466)\n    {\n        _9474 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _9474 = _9466;\n    }\n    if (_9474)\n    {\n        return vec3(0.0);\n    }\n    float _9481 = max(_9448.w, 9.9999997473787516355514526367188e-05);\n    vec3 _9484 = _9453.xyz;\n    vec3 _9488 = _9448.xyz;\n    vec3 _9492 = (fa_world_pos - _9488) / vec3(_9481);\n    vec3 _9501 = min(_9492 + vec3(0.5), (_9484 - vec3(0.5)) - _9492);\n    float _9510 = min(_9501.x, min(_9501.y, _9501.z));\n    if (!(_9510 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9525 = _9484 - vec3(1.0);\n    vec3 _9526 = clamp(_9492, vec3(0.0), _9525);\n    vec3 _9534 = min(floor(_9526), max(_9484 - vec3(2.0), vec3(0.0)));\n    vec3 _9538 = _9526 - _9534;\n    vec3 _9549 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _9481));\n    int _9554 = int(_9458.y + 0.5);\n    float _9559 = 0.3257350027561187744140625 * n.y;\n    float _9563 = 0.3257350027561187744140625 * n.z;\n    float _9567 = 0.3257350027561187744140625 * n.x;\n    float _9574 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _9581 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _9590 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _9597 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _9610 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _9617 = 8 + int(_9463.w);\n    float _9644;\n    float _9657;\n    float _9671;\n    for (int k = 0; k < _9617; k++)\n    {\n        float _9630 = float(k & 1);\n        float _9634 = float((k >> 1) & 1);\n        float _9638 = float((k >> 2) & 1);\n        if (_9630 > 0.5)\n        {\n            _9644 = _9538.x;\n        }\n        else\n        {\n            _9644 = 1.0 - _9538.x;\n        }\n        if (_9634 > 0.5)\n        {\n            _9657 = _9538.y;\n        }\n        else\n        {\n            _9657 = 1.0 - _9538.y;\n        }\n        if (_9638 > 0.5)\n        {\n            _9671 = _9538.z;\n        }\n        else\n        {\n            _9671 = 1.0 - _9538.z;\n        }\n        float _9681 = (_9644 * _9657) * _9671;\n        if (!(_9681 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9694 = min(_9534 + vec3(_9630, _9634, _9638), _9525);\n        int _9714 = int(((_9458.x + _9694.x) + (_9453.x * (_9694.y + (_9453.y * _9694.z)))) + 0.5);\n        vec2 _9729 = vec2(float(_9714 % _9554) * 10.0, 1024.0 + (float(_9714 / _9554) * 11.0));\n        vec2 param_4 = _9729 + vec2(9.5, 10.5);\n        vec4 _9737 = fa_gi_fetch(param_4);\n        bool _9740 = _9737.y < 0.5;\n        bool _9749;\n        if (!_9740)\n        {\n            _9749 = _9737.x > _9463.y;\n        }\n        else\n        {\n            _9749 = _9740;\n        }\n        if (_9749)\n        {\n            continue;\n        }\n        vec3 _9761 = _9549 - (_9488 + (_9694 * _9481));\n        float _9764 = length(_9761);\n        vec3 _9770 = _9761 / vec3(max(_9764, 9.9999997473787516355514526367188e-05));\n        float _9780 = max(9.9999997473787516355514526367188e-05, (dot(-_9770, n) + 1.0) * 0.5);\n        float w = _9681 * (_9780 * _9780);\n        vec3 param_5 = _9770;\n        vec2 param_6 = (_9729 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9799 = fa_gi_fetch(param_6);\n        float _9806 = _9764 / max(_9458.z, 9.9999997473787516355514526367188e-05);\n        float _9809 = _9799.x;\n        if (_9806 > _9809)\n        {\n            float _9822 = max(_9799.y - (_9809 * _9809), 0.0);\n            float _9827 = _9806 - _9809;\n            float _9836 = _9822 / max(_9822 + (_9827 * _9827), 9.9999999600419720025001879548654e-13);\n            w *= ((_9836 * _9836) * _9836);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9729 + vec2(0.5, 10.5);\n        vec2 param_8 = _9729 + vec2(1.5, 10.5);\n        vec2 param_9 = _9729 + vec2(2.5, 10.5);\n        vec2 param_10 = _9729 + vec2(3.5, 10.5);\n        vec2 param_11 = _9729 + vec2(4.5, 10.5);\n        vec2 param_12 = _9729 + vec2(5.5, 10.5);\n        vec2 param_13 = _9729 + vec2(6.5, 10.5);\n        vec2 param_14 = _9729 + vec2(7.5, 10.5);\n        vec2 param_15 = _9729 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _9559)) + (fa_gi_fetch(param_9).xyz * _9563)) + (fa_gi_fetch(param_10).xyz * _9567)) + (fa_gi_fetch(param_11).xyz * _9574)) + (fa_gi_fetch(param_12).xyz * _9581)) + (fa_gi_fetch(param_13).xyz * _9590)) + (fa_gi_fetch(param_14).xyz * _9597)) + (fa_gi_fetch(param_15).xyz * _9610)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_9510 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9960;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9960 = _9463.x;\n    }\n    else\n    {\n        _9960 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9458.w * _9960);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _9981 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9989;\n    if (_9981)\n    {\n        _9989 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9989 = _9981;\n    }\n    vec4 _9990;\n    if (_9989)\n    {\n        _9990 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9990 = fa_mesh_fs_params[0];\n    }\n    vec3 _10002 = normalize(_9990.xyz - fa_world_pos);\n    int _10007 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10012 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10012) && (k < 8); k++)\n    {\n        int param = _10007 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10002;\n        vec3 _10037 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10042 = param_3 * left;\n        acc += (_10037 * _10042);\n        left -= _10042;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10071 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10071;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10113 = vec4(fa_world_pos, 1.0);\n        vec2 _10132 = vec2(dot(fa_mesh_fs_params[26], _10113), dot(fa_mesh_fs_params[27], _10113)) / vec2(max(dot(fa_mesh_fs_params[28], _10113), 9.9999997473787516355514526367188e-05));\n        float _10141;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10141 = (_10132.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10141 = 0.5 - (_10132.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10132.x * 0.5) + 0.5, _10141) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7041;\n    if (fa_lm.z > 0.5)\n    {\n        _7041 = 0.0;\n    }\n    else\n    {\n        _7041 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7052 = _7041 < 1.0;\n    bool _7058;\n    if (_7052)\n    {\n        int param = li;\n        _7058 = fa_light_baked(param);\n    }\n    else\n    {\n        _7058 = _7052;\n    }\n    return _7058 ? _7041 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7277 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7283;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7283 = normalize(_7277);\n    }\n    else\n    {\n        _7283 = normalize(_7277 - world_pos);\n    }\n    vec3 _7298;\n    if (dot(gn, _7283) < 0.0)\n    {\n        _7298 = -gn;\n    }\n    else\n    {\n        _7298 = gn;\n    }\n    return _7298;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _911 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _924 = (c - (ru * hx)) - p;\n        vec3 _930 = ru * (2.0 * hx);\n        float _936 = max(dot(_930, _930), 9.9999999392252902907785028219223e-09);\n        float _940 = dot(_924, _930);\n        float t = clamp((-_940) / _936, 0.0, 1.0);\n        if (_911)\n        {\n            float _955 = dot(r, _930);\n            float _961 = _936 - (_955 * _955);\n            if (abs(_961) > (9.9999997473787516355514526367188e-06 * _936))\n            {\n                t = clamp(((dot(r, _924) * _955) - _940) / _961, 0.0, 1.0);\n            }\n        }\n        return (p + _924) + (_930 * t);\n    }\n    vec3 q = p;\n    float _993 = dot(r, axis);\n    bool _1001;\n    if (_911)\n    {\n        _1001 = abs(_993) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1001 = _911;\n    }\n    if (_1001)\n    {\n        float _1011 = dot(c - p, axis) / _993;\n        if (_1011 > 0.0)\n        {\n            q = p + (r * _1011);\n        }\n    }\n    vec3 _1024 = q - c;\n    vec2 xy = vec2(dot(_1024, ru), dot(_1024, uu));\n    if (shape > 0.5)\n    {\n        float _1039 = length(xy);\n        if (_1039 > hx)\n        {\n            xy *= (hx / _1039);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _675 = abs(d);\n    float _677 = _675.x;\n    float _679 = _675.y;\n    bool _680 = _677 >= _679;\n    bool _688;\n    if (_680)\n    {\n        _688 = _677 >= _675.z;\n    }\n    else\n    {\n        _688 = _680;\n    }\n    int _689;\n    if (_688)\n    {\n        _689 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _702;\n        if (_679 >= _675.z)\n        {\n            _702 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _702 = (d.z > 0.0) ? 4 : 5;\n        }\n        _689 = _702;\n    }\n    return _689;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _831 = dot(d, right);\n    float _835 = dot(d, up);\n    float _846;\n    if (((_831 * _831) + (_835 * _835)) > 1.0000000133514319600180897396058e-10)\n    {\n        _846 = atan(_835, _831) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _846 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_846 - floor(_846)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1077 = fa_light_base(param);\n    bool _1081 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1077;\n    vec4 _1085 = fa_light_texel(param_1);\n    int param_2 = _1077 + 1;\n    vec4 _1090 = fa_light_texel(param_2);\n    float _1093 = _1090.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1103 = _1081 && (_1093 > 2.5);\n    fa_light_is_area = _1103;\n    bool _1105 = _1093 < 0.5;\n    vec3 l;\n    if (_1105)\n    {\n        l = normalize(_1085.xyz);\n        if (_1081)\n        {\n            int param_3 = _1077 + 6;\n            vec4 _1119 = fa_light_texel(param_3);\n            if (_1119.z > 0.5)\n            {\n                int param_4 = _1077 + 4;\n                vec4 _1129 = fa_light_texel(param_4);\n                int param_5 = _1077 + 5;\n                vec4 _1134 = fa_light_texel(param_5);\n                vec2 param_6 = _1119.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1129.xyz) * _1129.w, (-dot(world_pos, _1134.xyz)) * _1134.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1164 = _1085.xyz;\n        vec3 _1166 = _1164 - world_pos;\n        vec3 to_light = _1166;\n        float _1169 = length(_1166);\n        float reach = _1169;\n        bool front = true;\n        if (_1103)\n        {\n            int param_8 = _1077 + 7;\n            reach = max(_1169 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1077 + 4;\n            vec4 _1193 = fa_light_texel(param_9);\n            int param_10 = _1077 + 5;\n            vec4 _1198 = fa_light_texel(param_10);\n            int param_11 = _1077 + 6;\n            vec4 _1203 = fa_light_texel(param_11);\n            float _1204 = _1203.w;\n            int param_12 = _1077 + 2;\n            vec3 _1211 = normalize(fa_light_texel(param_12).xyz);\n            bool _1213 = _1204 > 1.5;\n            bool _1221;\n            if (!_1213)\n            {\n                _1221 = dot(_1211, to_light) < 0.0;\n            }\n            else\n            {\n                _1221 = _1213;\n            }\n            front = _1221;\n            vec3 r = vec3(0.0);\n            bool _1228 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1239;\n            if (_1228)\n            {\n                _1239 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1239 = _1228;\n            }\n            vec4 _1240;\n            if (_1239)\n            {\n                _1240 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1240 = fa_mesh_fs_params[0];\n            }\n            vec3 _1253 = _1240.xyz - world_pos;\n            bool _1257 = dot(n, n) > 0.5;\n            bool _1265;\n            if (_1257)\n            {\n                _1265 = dot(_1253, _1253) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1265 = _1257;\n            }\n            if (_1265)\n            {\n                r = reflect(-normalize(_1253), normalize(n));\n            }\n            vec3 param_13 = _1164;\n            vec3 param_14 = _1211;\n            vec3 param_15 = _1193.xyz;\n            vec3 param_16 = _1198.xyz;\n            float param_17 = _1193.w;\n            float param_18 = _1198.w;\n            float param_19 = _1204;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1301 = length(to_light);\n        dist = _1301;\n        l = to_light / vec3(max(_1301, 9.9999997473787516355514526367188e-05));\n        float _1315 = reach / max(_1085.w, 0.001000000047497451305389404296875);\n        float _1321 = clamp(1.0 - (_1315 * _1315), 0.0, 1.0);\n        float _1323;\n        if (front)\n        {\n            _1323 = _1321 * _1321;\n        }\n        else\n        {\n            _1323 = 0.0;\n        }\n        atten = _1323;\n        bool _1334 = _1093 < 2.5;\n        if ((_1093 > 1.5) && _1334)\n        {\n            int param_22 = _1077 + 2;\n            vec4 _1342 = fa_light_texel(param_22);\n            float _1352 = _1342.w;\n            int param_23 = _1077 + 3;\n            vec4 _1357 = fa_light_texel(param_23);\n            float _1358 = _1357.x;\n            float cos_inner = _1358;\n            if (_1358 > 1.5)\n            {\n                cos_inner = mix(_1352, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1352, cos_inner, dot(-l, normalize(_1342.xyz)));\n        }\n        if (_1081 && (_1093 < 1.5))\n        {\n            int param_24 = _1077 + 6;\n            vec4 _1382 = fa_light_texel(param_24);\n            if (_1382.z > 0.5)\n            {\n                vec3 _1390 = -to_light;\n                int param_25 = _1077 + 4;\n                int param_26 = _1077 + 5;\n                vec3 _1404 = fa_light_texel(param_25).xyz;\n                vec3 _1408 = fa_light_texel(param_26).xyz;\n                vec3 _1417 = vec3(dot(_1390, _1404), dot(_1390, _1408), dot(_1390, cross(_1404, _1408)));\n                vec3 param_27 = _1417;\n                int _1421 = fa_cube_face(param_27);\n                int param_28 = _1421;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1448 = vec2(dot(_1417, cross(param_29, param_30)), dot(_1417, param_30)) / vec2(max(dot(_1417, param_29), 9.9999997473787516355514526367188e-05));\n                int _1452 = _1421 / 3;\n                vec2 param_31 = _1382.xy + (vec2(float(_1421 - (_1452 * 3)), float(_1452)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1448.x), 0.5 - (0.5 * _1448.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1077 + 7;\n            vec4 _1482 = fa_light_texel(param_33);\n            if (_1482.z > 0.5)\n            {\n                int param_34 = _1077 + 2;\n                int param_35 = _1077 + 4;\n                int param_36 = _1077 + 5;\n                vec2 param_37 = _1482.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1081 && _1334)\n            {\n                int param_42 = _1077 + 6;\n                vec4 _1529 = fa_light_texel(param_42);\n                int param_43 = _1077 + 7;\n                vec4 _1534 = fa_light_texel(param_43);\n                bool _1537 = _1529.z > 0.5;\n                bool _1544;\n                if (!_1537)\n                {\n                    _1544 = _1534.z > 0.5;\n                }\n                else\n                {\n                    _1544 = _1537;\n                }\n                if (_1544)\n                {\n                    int param_44 = _1077 + 2;\n                    vec4 _1551 = fa_light_texel(param_44);\n                    vec3 _1555 = normalize(_1551.xyz);\n                    int param_45 = _1077 + 4;\n                    vec4 _1560 = fa_light_texel(param_45);\n                    int param_46 = _1077 + 5;\n                    vec4 _1565 = fa_light_texel(param_46);\n                    if (_1537)\n                    {\n                        vec3 _1573 = -to_light;\n                        float _1580 = _1551.w;\n                        float _1596 = 0.5 / max(dot(_1573, _1555) * (sqrt(max(1.0 - (_1580 * _1580), 0.0)) / max(_1580, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1529.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1573, _1560.xyz) * _1596), 0.5 - (dot(_1573, _1565.xyz) * _1596));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1534.z > 0.5)\n                    {\n                        vec2 param_49 = _1534.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1555;\n                        vec3 param_52 = _1560.xyz;\n                        vec3 param_53 = _1565.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _11504 = _1090.xyz * atten;\n    if (_1081)\n    {\n        _11504 *= fa_light_tint;\n    }\n    int _1665;\n    if (_1105)\n    {\n        _1665 = 0;\n    }\n    else\n    {\n        _1665 = ((_1093 > 1.5) && (_1093 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _11504, atten, 1.0, dist, _1665);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2409;\n    if (i == 0)\n    {\n        _2409 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2425;\n        if (i == 1)\n        {\n            _2425 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2433;\n            if (i == 2)\n            {\n                _2433 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2433 = fa_shadows[24].w;\n            }\n            _2425 = _2433;\n        }\n        _2409 = _2425;\n    }\n    return _2409;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2466 = fa_shadow_depth(param, param_1);\n    float _2470;\n    if (conv.x < 0.5)\n    {\n        _2470 = _2466;\n    }\n    else\n    {\n        _2470 = (conv.y * conv.z) / (conv.z - (_2466 * (conv.z - conv.y)));\n    }\n    return _2470;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2370;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2370 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2370 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2370, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2516 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2522 = vec2(cos(_2516), sin(_2516));\n    vec2 dir = _2522;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2531;\n        if (k < 0.0)\n        {\n            _2531 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2531 = k;\n        }\n        float _2550 = clamp((_2531 * reach) / texel_m, 3.0, 12.0);\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2569 = sqrt((float(i) + 0.5) * 0.0625) * _2550;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2569));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2583 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2583 < (zr - (_2569 * plane)))\n            {\n                sum += _2583;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2611 = sum / cnt;\n        float _2621;\n        if (k < 0.0)\n        {\n            _2621 = (-k) / max(_2611, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2621 = k;\n        }\n        radius = clamp(((max(zr - _2611, 0.0) * unit) * _2621) / texel_m, 1.5, 16.0);\n        dir = _2522;\n    }\n    float lit = 0.0;\n    int _2647 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2647; i_1++)\n    {\n        float _2666 = sqrt((float(i_1) + 0.5) / float(_2647)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2666));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2666 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2647);\n}\n\nfloat fa_shadow_cascade(int ci, vec3 world, vec3 n, vec3 l)\n{\n    float _2712 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2717 = clamp(dot(n, l), 0.0, 1.0);\n    float _2723 = sqrt(1.0 - (_2717 * _2717));\n    float _2731 = min(_2723 / max(_2717, 0.20000000298023223876953125), 4.0);\n    float _2736;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2736 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2736 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2761 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2736 * _2723)), 1.0);\n    float _2768 = _2761.x;\n    bool _2771 = _2768 < fa_shadows[ci * 1 + 16].x;\n    bool _2780;\n    if (!_2771)\n    {\n        _2780 = _2768 > fa_shadows[ci * 1 + 16].z;\n    }\n    else\n    {\n        _2780 = _2771;\n    }\n    bool _2789;\n    if (!_2780)\n    {\n        _2789 = _2761.y < fa_shadows[ci * 1 + 16].y;\n    }\n    else\n    {\n        _2789 = _2780;\n    }\n    bool _2798;\n    if (!_2789)\n    {\n        _2798 = _2761.y > fa_shadows[ci * 1 + 16].w;\n    }\n    else\n    {\n        _2798 = _2789;\n    }\n    bool _2805;\n    if (!_2798)\n    {\n        _2805 = _2761.z > 1.0;\n    }\n    else\n    {\n        _2805 = _2798;\n    }\n    if (_2805)\n    {\n        return -1.0;\n    }\n    float _2813;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2813 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2813 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec2 param = _2761.xy;\n    vec4 param_1 = fa_shadows[ci * 1 + 16];\n    float param_2 = _2761.z - ((_2813 * (1.0 + (0.5 * _2731))) / _2712);\n    float param_3 = fa_shadows[ci * 1 + 20].x;\n    float param_4 = _2712;\n    float param_5 = _2712 * 0.25;\n    float param_6 = ((fa_shadows[ci * 1 + 20].x * min(_2731, 3.0)) * 0.5) / _2712;\n    vec3 param_7 = vec3(0.0);\n    int param_8 = int(fa_shadows[25].z + 0.5);\n    float param_9 = fa_shadows[25].w;\n    return fa_shadow_filter(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3191 = int(fa_shadows[25].x + 0.5);\n    if (_3191 < 1)\n    {\n        return 1.0;\n    }\n    float _3206 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    int param = _3191 - 1;\n    if (_3206 > fa_shadow_split_at(param))\n    {\n        return 1.0;\n    }\n    int ci = 0;\n    bool _3218 = _3191 > 1;\n    bool _3225;\n    if (_3218)\n    {\n        _3225 = _3206 > fa_shadows[24].x;\n    }\n    else\n    {\n        _3225 = _3218;\n    }\n    if (_3225)\n    {\n        ci = 1;\n    }\n    bool _3229 = _3191 > 2;\n    bool _3236;\n    if (_3229)\n    {\n        _3236 = _3206 > fa_shadows[24].y;\n    }\n    else\n    {\n        _3236 = _3229;\n    }\n    if (_3236)\n    {\n        ci = 2;\n    }\n    bool _3240 = _3191 > 3;\n    bool _3247;\n    if (_3240)\n    {\n        _3247 = _3206 > fa_shadows[24].z;\n    }\n    else\n    {\n        _3247 = _3240;\n    }\n    if (_3247)\n    {\n        ci = 3;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    float t = 0.0;\n    int _3258 = min(_3191, 4);\n    float _3299;\n    for (int c = ci; c < _3258; c++)\n    {\n        int param_1 = c;\n        vec3 param_2 = world;\n        vec3 param_3 = n;\n        vec3 param_4 = l;\n        float _3278 = fa_shadow_cascade(param_1, param_2, param_3, param_4);\n        if (s >= 0.0)\n        {\n            s2 = _3278;\n            break;\n        }\n        if (_3278 < 0.0)\n        {\n            continue;\n        }\n        s = _3278;\n        ci = c;\n        if (fa_shadows[25].y > 0.0)\n        {\n            if (ci > 0)\n            {\n                int param_5 = ci - 1;\n                _3299 = fa_shadow_split_at(param_5);\n            }\n            else\n            {\n                _3299 = fa_shadows[28].w;\n            }\n            int param_6 = ci;\n            float _3318 = fa_shadows[25].y * max(fa_shadow_split_at(param_6) - _3299, 9.9999997473787516355514526367188e-05);\n            int param_7 = ci;\n            t = clamp((_3206 - (fa_shadow_split_at(param_7) - _3318)) / _3318, 0.0, 1.0);\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (t > 0.0)\n    {\n        float _3350;\n        if ((ci + 1) < _3191)\n        {\n            _3350 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3350 = 1.0;\n        }\n        s = mix(s, _3350, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    bool tinted = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _3477 = fa_mesh_fs_params[25].y > 0.5;\n    bool _3483;\n    if (_3477)\n    {\n        _3483 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3483 = _3477;\n    }\n    if (_3483)\n    {\n        float _3497 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _3505 = vec4(fa_world_pos, 1.0);\n        float _3511 = dot(fa_mesh_fs_params[28], _3505);\n        if (_3511 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _3530 = vec2(dot(fa_mesh_fs_params[26], _3505), dot(fa_mesh_fs_params[27], _3505)) / vec2(_3511);\n            float _3535 = (_3530.x * 0.5) + 0.5;\n            float _3539;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _3539 = (_3530.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _3539 = 0.5 - (_3530.y * 0.5);\n            }\n            bool _3555 = _3535 >= 0.0;\n            bool _3561;\n            if (_3555)\n            {\n                _3561 = _3535 < 1.0;\n            }\n            else\n            {\n                _3561 = _3555;\n            }\n            bool _3567;\n            if (_3561)\n            {\n                _3567 = _3539 >= 0.0;\n            }\n            else\n            {\n                _3567 = _3561;\n            }\n            bool _3573;\n            if (_3567)\n            {\n                _3573 = _3539 < 1.0;\n            }\n            else\n            {\n                _3573 = _3567;\n            }\n            if (_3573)\n            {\n                ivec2 _3589 = clamp(ivec2(vec2(_3535, _3539) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _3597 = texelFetch(fa_screen_tex_fa_shadow_smp, _3589, 0);\n                bool _3600 = _3597.w > 0.5;\n                bool _3616;\n                if (_3600)\n                {\n                    _3616 = abs(_3497 - _3597.x) <= (((0.00200000009499490261077880859375 * _3497) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _3616 = _3600;\n                }\n                if (_3616)\n                {\n                    rt_hit = true;\n                    rt_vis = _3597.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _3636 = texelFetch(fa_screen_tex_fa_shadow_smp, _3589 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _3637 = _3636.x;\n                        if (_3637 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param = _3637;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _3653 = (fa_mesh_fs_params[25].z > 0.5) && (!tinted);\n    if ((!rt_hit) || _3653)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        sun = fa_shadow_sun(param_1, param_2, param_3);\n    }\n    if (rt_hit)\n    {\n        float _3671;\n        if (_3653)\n        {\n            _3671 = min(rt_vis, sun);\n        }\n        else\n        {\n            _3671 = rt_vis;\n        }\n        return _3671;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _3689 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _3696 = texelFetch(fa_screen_tex_fa_shadow_smp, _3689, 0);\n    bool _3699 = _3696.w > 0.5;\n    bool _3709;\n    if (_3699)\n    {\n        _3709 = abs(d - _3696.x) <= tol;\n    }\n    else\n    {\n        _3709 = _3699;\n    }\n    if (_3709)\n    {\n        best = min(best, mod(floor(_3696.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _3689;\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _2871 = fa_mesh_fs_params[5].z < 0.5;\n    bool _2878;\n    if (!_2871)\n    {\n        _2878 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _2878 = _2871;\n    }\n    if (_2878)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _2891 = fa_light_texel(param);\n    float _2892 = _2891.x;\n    if (_2892 < 0.0)\n    {\n        return 1.0;\n    }\n    int _2901 = int(_2892 + 0.5);\n    int param_1 = _2901;\n    vec4 _2905 = fa_light_texel(param_1);\n    int param_2 = _2901 + 1;\n    vec4 _2910 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _2913 = _2905.y;\n    if (_2913 > 0.0)\n    {\n        float _2930 = 1.0 - smoothstep(0.75 * _2913, _2913, length(world - fa_shadows[27].xyz));\n        fade = _2930;\n        if (_2930 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_2905.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _2954 = (_2901 + 2) + (face * 6);\n    int param_4 = _2954;\n    int param_5 = _2954 + 1;\n    int param_6 = _2954 + 3;\n    vec4 _2968 = fa_light_texel(param_6);\n    int param_7 = _2954 + 4;\n    vec4 _2973 = fa_light_texel(param_7);\n    int param_8 = _2954 + 5;\n    vec4 _2978 = fa_light_texel(param_8);\n    float _2990 = _2978.x * max(dot(_2968, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _2995 = clamp(dot(n, l), 0.0, 1.0);\n    float _3018 = clamp(dot(n, _2968.xyz), -1.0, 1.0);\n    float _3037 = min(sqrt(1.0 - (_3018 * _3018)) / max(abs(dot(n, world - lpos)) / max(dot(_2968, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3040 = _2910.y;\n    float _3042;\n    if (_3040 > 0.0)\n    {\n        _3042 = _3040;\n    }\n    else\n    {\n        _3042 = 1.5 * _2990;\n    }\n    vec4 _3062 = vec4(world + (n * (_3042 * sqrt(1.0 - (_2995 * _2995)))), 1.0);\n    float _3066 = dot(_2968, _3062);\n    float _3069 = _2978.y;\n    if (_3066 < _3069)\n    {\n        return 1.0;\n    }\n    vec2 _3084 = vec2(dot(fa_light_texel(param_4), _3062), dot(fa_light_texel(param_5), _3062)) / vec2(_3066);\n    float _3086 = _3084.x;\n    bool _3089 = _3086 < _2973.x;\n    bool _3098;\n    if (!_3089)\n    {\n        _3098 = _3086 > _2973.z;\n    }\n    else\n    {\n        _3098 = _3089;\n    }\n    bool _3107;\n    if (!_3098)\n    {\n        _3107 = _3084.y < _2973.y;\n    }\n    else\n    {\n        _3107 = _3098;\n    }\n    bool _3116;\n    if (!_3107)\n    {\n        _3116 = _3084.y > _2973.w;\n    }\n    else\n    {\n        _3116 = _3107;\n    }\n    if (_3116)\n    {\n        return 1.0;\n    }\n    float _3122 = _2910.x;\n    float _3124;\n    if (_3122 > 0.0)\n    {\n        _3124 = _3122;\n    }\n    else\n    {\n        _3124 = 1.5 * _2990;\n    }\n    vec2 param_9 = _3084;\n    vec4 param_10 = _2973;\n    float param_11 = _3066 - (_3124 * (1.0 + (0.5 * _3037)));\n    float param_12 = _2990;\n    float param_13 = 1.0;\n    float param_14 = _2978.z * 0.25;\n    float param_15 = (_2990 * min(_3037, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3069, _2978.z);\n    int param_17 = int(_2905.z + 0.5);\n    float param_18 = _2905.w;\n    return mix(1.0, fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18), fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool tinted = false;\n    fa_rt_tint = vec3(1.0);\n    bool _3730 = fa_mesh_fs_params[25].w > 0.5;\n    bool _3736;\n    if (_3730)\n    {\n        _3736 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _3736 = _3730;\n    }\n    bool _3742;\n    if (_3736)\n    {\n        _3742 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _3742 = _3736;\n    }\n    if (_3742)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _3754 = fa_light_texel(param);\n        float _3755 = _3754.z;\n        if (_3755 > 0.5)\n        {\n            traced = true;\n            float _3768 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _3773 = fa_rt_slope;\n            float _3774 = ((0.00200000009499490261077880859375 * _3768) + 0.00999999977648258209228515625) + _3773;\n            vec4 _3780 = vec4(world, 1.0);\n            float _3785 = dot(fa_mesh_fs_params[28], _3780);\n            if (_3785 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _3802 = vec2(dot(fa_mesh_fs_params[26], _3780), dot(fa_mesh_fs_params[27], _3780)) / vec2(_3785);\n                float _3807 = (_3802.x * 0.5) + 0.5;\n                float _3811;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _3811 = (_3802.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _3811 = 0.5 - (_3802.y * 0.5);\n                }\n                bool _3827 = _3807 >= 0.0;\n                bool _3833;\n                if (_3827)\n                {\n                    _3833 = _3807 < 1.0;\n                }\n                else\n                {\n                    _3833 = _3827;\n                }\n                bool _3839;\n                if (_3833)\n                {\n                    _3839 = _3811 >= 0.0;\n                }\n                else\n                {\n                    _3839 = _3833;\n                }\n                bool _3845;\n                if (_3839)\n                {\n                    _3845 = _3811 < 1.0;\n                }\n                else\n                {\n                    _3845 = _3839;\n                }\n                if (_3845)\n                {\n                    ivec2 _3852 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _3863 = clamp(ivec2(vec2(_3807, _3811) * fa_mesh_fs_params[24].zw), ivec2(0), _3852 - ivec2(1));\n                    bool _3866 = _3755 < 1.5;\n                    float _3867;\n                    if (_3866)\n                    {\n                        _3867 = 1.0;\n                    }\n                    else\n                    {\n                        _3867 = (_3755 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _3881 = texelFetch(fa_screen_tex_fa_shadow_smp, _3863, 0);\n                    bool _3884 = _3881.w > 0.5;\n                    bool _3894;\n                    if (_3884)\n                    {\n                        _3894 = abs(_3768 - _3881.x) <= _3774;\n                    }\n                    else\n                    {\n                        _3894 = _3884;\n                    }\n                    if (_3894)\n                    {\n                        best = mod(floor(_3881.z / _3867), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _3863;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _3863 + ivec2(-1);\n                        ivec2 param_2 = _3852;\n                        float param_3 = _3768;\n                        float param_4 = _3774;\n                        float param_5 = _3867;\n                        float param_6 = best;\n                        float _3921 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _3921;\n                        ivec2 param_7 = _3863 + ivec2(0, -1);\n                        ivec2 param_8 = _3852;\n                        float param_9 = _3768;\n                        float param_10 = _3774;\n                        float param_11 = _3867;\n                        float param_12 = _3921;\n                        float _3936 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _3936;\n                        ivec2 param_13 = _3863 + ivec2(1, -1);\n                        ivec2 param_14 = _3852;\n                        float param_15 = _3768;\n                        float param_16 = _3774;\n                        float param_17 = _3867;\n                        float param_18 = _3936;\n                        float _3951 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _3951;\n                        ivec2 param_19 = _3863 + ivec2(-1, 0);\n                        ivec2 param_20 = _3852;\n                        float param_21 = _3768;\n                        float param_22 = _3774;\n                        float param_23 = _3867;\n                        float param_24 = _3951;\n                        float _3966 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _3966;\n                        ivec2 param_25 = _3863 + ivec2(1, 0);\n                        ivec2 param_26 = _3852;\n                        float param_27 = _3768;\n                        float param_28 = _3774;\n                        float param_29 = _3867;\n                        float param_30 = _3966;\n                        float _3981 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _3981;\n                        ivec2 param_31 = _3863 + ivec2(-1, 1);\n                        ivec2 param_32 = _3852;\n                        float param_33 = _3768;\n                        float param_34 = _3774;\n                        float param_35 = _3867;\n                        float param_36 = _3981;\n                        float _3996 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _3996;\n                        ivec2 param_37 = _3863 + ivec2(0, 1);\n                        ivec2 param_38 = _3852;\n                        float param_39 = _3768;\n                        float param_40 = _3774;\n                        float param_41 = _3867;\n                        float param_42 = _3996;\n                        float _4011 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4011;\n                        ivec2 param_43 = _3863 + ivec2(1);\n                        ivec2 param_44 = _3852;\n                        float param_45 = _3768;\n                        float param_46 = _3774;\n                        float param_47 = _3867;\n                        float param_48 = _4011;\n                        float _4026 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4026;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _4045 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_3852.x, 0), 0);\n                        float _4049;\n                        if (_3866)\n                        {\n                            _4049 = _4045.y;\n                        }\n                        else\n                        {\n                            float _4057;\n                            if (_3755 < 2.5)\n                            {\n                                _4057 = _4045.z;\n                            }\n                            else\n                            {\n                                _4057 = _4045.w;\n                            }\n                            _4049 = _4057;\n                        }\n                        if (_4049 < 16777214.0)\n                        {\n                            tinted = true;\n                            float param_49 = _4049;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4076 = !traced;\n    bool _4086;\n    if (!_4076)\n    {\n        _4086 = (fa_mesh_fs_params[25].z > 0.5) && (!tinted);\n    }\n    else\n    {\n        _4086 = _4076;\n    }\n    if (_4086)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        m = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6238 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6245;\n    if (!_6238)\n    {\n        _6245 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6245 = _6238;\n    }\n    if (_6245)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6258 = fa_light_texel(param);\n    float _6259 = _6258.y;\n    float len = _6259;\n    if (_6259 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6269 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6277;\n    if (_6269)\n    {\n        _6277 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6277 = _6269;\n    }\n    vec4 _6278;\n    if (_6277)\n    {\n        _6278 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6278 = fa_mesh_fs_params[0];\n    }\n    float _6289 = length(world - _6278.xyz);\n    float _6298 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6289);\n    if (_6298 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6304 = len;\n    float _6307 = min(_6304, 0.89999997615814208984375 * dist);\n    len = _6307;\n    float _6312 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6289);\n    float _6317 = _6312 + (0.5 * _6307);\n    vec3 _6323 = world + (gn * _6312);\n    float _6325 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6386;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6340 = (float(k) + _6325) * 0.083333335816860198974609375;\n        vec3 _6348 = _6323 + (l * (_6340 * len));\n        vec4 _6354 = vec4(_6348, 1.0);\n        float _6359 = dot(fa_mesh_fs_params[28], _6354);\n        if (_6359 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6377 = vec2(dot(fa_mesh_fs_params[26], _6354), dot(fa_mesh_fs_params[27], _6354)) / vec2(_6359);\n        float _6381 = _6377.x * 0.5;\n        float _6382 = _6381 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6386 = (_6377.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6386 = 0.5 - (_6377.y * 0.5);\n        }\n        bool _6402 = _6382 < 0.0;\n        bool _6409;\n        if (!_6402)\n        {\n            _6409 = _6382 >= 1.0;\n        }\n        else\n        {\n            _6409 = _6402;\n        }\n        bool _6416;\n        if (!_6409)\n        {\n            _6416 = _6386 < 0.0;\n        }\n        else\n        {\n            _6416 = _6409;\n        }\n        bool _6423;\n        if (!_6416)\n        {\n            _6423 = _6386 >= 1.0;\n        }\n        else\n        {\n            _6423 = _6416;\n        }\n        if (_6423)\n        {\n            break;\n        }\n        vec4 _6447 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6382, _6386) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6447.w < 0.5)\n        {\n            continue;\n        }\n        float _6465 = (dot(fa_mesh_fs_params[29].xyz, _6348) + fa_mesh_fs_params[29].w) - _6447.x;\n        if ((_6465 > _6312) && (_6465 < _6317))\n        {\n            occ = max(occ, (1.0 - (_6340 * _6340)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6382, 0.5 - _6381), min(_6386, 1.0 - _6386))));\n        }\n    }\n    return 1.0 - (occ * _6298);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7126 = fa_baked_keep(param);\n    if (_7126 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7152 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _11587 = _7152.color;\n    float _11588 = _7152.attenuation;\n    float _11589 = _7152.shadow;\n    bool _7155 = _7152.type == 0;\n    if (_7155 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7152.direction;\n        float _7166 = fa_shadow_factor(param_5, param_6);\n        _11589 = _7166;\n        _11587 = (_11587 * _7166) * fa_rt_tint;\n    }\n    else\n    {\n        bool _7179 = _7152.type != 0;\n        bool _7185;\n        if (_7179)\n        {\n            _7185 = _11588 > 0.0;\n        }\n        else\n        {\n            _7185 = _7179;\n        }\n        if (_7185)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7152.direction;\n            float _7204 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _11589 = _7204;\n            _11587 = (_11587 * _7204) * fa_rt_tint;\n        }\n    }\n    bool _7216 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7222;\n    if (_7216)\n    {\n        _7222 = _11588 > 0.0;\n    }\n    else\n    {\n        _7222 = _7216;\n    }\n    if (_7222)\n    {\n        float _7229;\n        if (_7155)\n        {\n            _7229 = 1000000000.0;\n        }\n        else\n        {\n            _7229 = _7152._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7152.direction;\n        float param_18 = _7229;\n        float _7247 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _11589 *= _7247;\n        _11587 *= _7247;\n    }\n    float _7260 = _11588;\n    float _7261 = _7260 * _7126;\n    _11588 = _7261;\n    vec3 _7265 = _11587;\n    vec3 _7266 = _7265 * _7126;\n    _11587 = _7266;\n    return LightSample(_7152.direction, _7266, _7261, _11589, _7152._distance, _7152.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7337 = v - (n * dot(v, n));\n    vec3 t = _7337;\n    float _7341 = dot(_7337, _7337);\n    float l2 = _7341;\n    if (_7341 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7351;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7351 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7351 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7351;\n        l2 = dot(_7351, _7351);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _7738;\n    if ((j == 0) || (j == 7))\n    {\n        _7738 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7748;\n        if ((j == 3) || (j == 4))\n        {\n            _7748 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7748 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7738 = _7748;\n    }\n    float _7769;\n    if ((j == 1) || (j == 2))\n    {\n        _7769 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _7778;\n        if ((j == 5) || (j == 6))\n        {\n            _7778 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _7778 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _7769 = _7778;\n    }\n    return (pc + (ex * _7738)) + (ey * _7769);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7386 = dot(a, a);\n    float _7390 = dot(b, b);\n    if ((_7386 < 1.0000000195414813782625560981111e-24) || (_7390 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7404 = a * inversesqrt(_7386);\n    vec3 _7409 = b * inversesqrt(_7390);\n    float _7413 = dot(_7404, _7409);\n    float _7416 = abs(_7413);\n    float g = (((((((((((0.0416471660137176513671875 * _7416) - 0.1924748718738555908203125) * _7416) + 0.4179156124591827392578125) * _7416) - 0.616057217121124267578125) * _7416) + 0.777722418308258056640625) * _7416) - 0.999542415142059326171875) * _7416) + 1.570791721343994140625;\n    if (_7413 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7413 * _7413), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7404, _7409) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7473 = a.z > 0.0;\n    bool _7477 = b.z > 0.0;\n    if (_7473 && _7477)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7473 != _7477)\n        {\n            vec3 _7512 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _7512.z = 0.0;\n            if (_7473)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _7512;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _7512;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _7512;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _7512;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _7561 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _7587 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _7613 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _7639 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _7561;\n    vec3 param_1 = _7587;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _7587;\n    vec3 param_7 = _7613;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _7613;\n    vec3 param_13 = _7639;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _7639;\n    vec3 param_19 = _7561;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _7807 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _7825;\n    for (int k = 0; k < (2 * _7807); k++)\n    {\n        bool _7822 = k >= _7807;\n        if (_7822)\n        {\n            _7825 = k - _7807;\n        }\n        else\n        {\n            _7825 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_7807 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _7871 = 2 * _7825;\n            int param_4 = _7871 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _7871 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _7871 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _7908 = bvec4(_7822);\n        vec4 param_16 = vec4(_7908.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _7908.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _7908.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _7908.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _7919 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_7822)\n        {\n            vec2 _11862 = sum;\n            _11862.y = _11862.y + _7919;\n            sum = _11862;\n        }\n        else\n        {\n            vec2 _11865 = sum;\n            _11865.x = _11865.x + _7919;\n            sum = _11865;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _7943 = fa_light_base(param);\n    int param_1 = _7943;\n    int param_2 = _7943 + 1;\n    int param_3 = _7943 + 2;\n    int param_4 = _7943 + 4;\n    vec4 _7965 = fa_light_texel(param_4);\n    int param_5 = _7943 + 5;\n    vec4 _7970 = fa_light_texel(param_5);\n    int param_6 = _7943 + 6;\n    vec4 _7975 = fa_light_texel(param_6);\n    float _7976 = _7975.w;\n    vec3 _7981 = fa_light_texel(param_1).xyz - world_pos;\n    bool _7983 = _7976 < 1.5;\n    bool _7990;\n    if (_7983)\n    {\n        _7990 = dot(normalize(fa_light_texel(param_3).xyz), _7981) >= 0.0;\n    }\n    else\n    {\n        _7990 = _7983;\n    }\n    if (_7990)\n    {\n        return vec3(0.0);\n    }\n    bool _7999 = (_7976 > 0.5) && _7983;\n    float _8003 = _7999 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8006 = _7965.xyz;\n    float _8008 = _7965.w;\n    vec3 _8014 = _7970.xyz;\n    float _8016 = _7970.w;\n    vec3 up = _8014 * (_8016 * _8003);\n    float _8022;\n    if (_7999)\n    {\n        _8022 = (3.1415927410125732421875 * _8008) * _8008;\n    }\n    else\n    {\n        _8022 = (4.0 * _8008) * _8016;\n    }\n    if (_7976 > 1.5)\n    {\n        vec3 _8048 = cross(_8006, -_7981);\n        vec3 perp = _8048;\n        float _8052 = dot(_8048, _8048);\n        vec3 _8055;\n        if (_8052 > 1.0000000133514319600180897396058e-10)\n        {\n            _8055 = perp * inversesqrt(_8052);\n        }\n        else\n        {\n            _8055 = _8014;\n        }\n        perp = _8055;\n        up = _8055 * _8016;\n    }\n    float _8076 = max(_8022, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8086 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8086;\n    vec3 param_10 = n;\n    vec3 param_11 = _7981;\n    vec3 param_12 = _8086;\n    vec3 param_13 = n;\n    vec3 param_14 = _8006 * (_8008 * _8003);\n    vec3 param_15 = _8086;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8117 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8117;\n    vec2 param_21 = _8117 + vec2(64.0, 0.0);\n    vec4 _8127 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _7976;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8139 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8139.x) + (((f0 * _8127.x) + ((vec3(f90) - f0) * _8127.y)) * _8139.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_7981, _7981)) + _8076) / _8076) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _5849 = 1.0 / alpha;\n    return ((2.0 + _5849) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _5849)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _5884 = max(dot(L.nc, l), 0.0);\n    float _5890 = max(dot(L.nc, h), 0.0);\n    float _5899 = ((_5890 * _5890) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _5899) * _5899)) * (0.5 / max(mix((2.0 * _5884) * L.coat_ndv, _5884 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _5884)) * _5884;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8176;\n    if (L.sheen_on)\n    {\n        _8176 = L.sheen_scale;\n    }\n    else\n    {\n        _8176 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8176);\n    vec3 _8189 = normalize(l + v);\n    int param = li;\n    vec3 _8200 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8209 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8189), 0.0);\n        float param_3 = _8209;\n        float param_4 = ndv;\n        result += ((L.sheen * _8200) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8209)) * _8209) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8189;\n        float param_8 = max(dot(v, _8189), 0.0);\n        result += (_8200 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _5752 = tdh / at;\n    float _5756 = bdh / ab;\n    float _5768 = ((_5752 * _5752) + (_5756 * _5756)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _5768) * _5768);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _5952 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _5956 = max(_5952 * 0.25, 1.0);\n    float _5978 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _5982 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _5978) * pow(sqrt(max(1.0 - (_5978 * _5978), 0.0)), _5952)) * (_5952 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _5982) * pow(sqrt(max(1.0 - (_5982 * _5982), 0.0)), _5956)) * (_5956 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6029 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6042 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6108 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6108) * _6108);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6042 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6029);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6042;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6042 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6029, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6029));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5014 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5017 = _5014.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5017 * _5017, exp2((-9.27999973297119140625) * ndv)) * _5017) + _5014.y)) + _5014.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4445 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4452 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4459 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4465 = dot(bx.xyz, d);\n    float _4469 = dot(by.xyz, d);\n    float _4473 = dot(bz.xyz, d);\n    float _4479;\n    if (_4465 > 9.9999999747524270787835121154785e-07)\n    {\n        _4479 = (1.0 - _4445) / _4465;\n    }\n    else\n    {\n        float _4493;\n        if (_4465 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4493 = ((-1.0) - _4445) / _4465;\n        }\n        else\n        {\n            _4493 = 1000000015047466219876688855040.0;\n        }\n        _4479 = _4493;\n    }\n    float tx = _4479;\n    float _4510;\n    if (_4469 > 9.9999999747524270787835121154785e-07)\n    {\n        _4510 = (1.0 - _4452) / _4469;\n    }\n    else\n    {\n        float _4523;\n        if (_4469 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4523 = ((-1.0) - _4452) / _4469;\n        }\n        else\n        {\n            _4523 = 1000000015047466219876688855040.0;\n        }\n        _4510 = _4523;\n    }\n    float ty = _4510;\n    float _4539;\n    if (_4473 > 9.9999999747524270787835121154785e-07)\n    {\n        _4539 = (1.0 - _4459) / _4473;\n    }\n    else\n    {\n        float _4552;\n        if (_4473 < (-9.9999999747524270787835121154785e-07))\n        {\n            _4552 = ((-1.0) - _4459) / _4473;\n        }\n        else\n        {\n            _4552 = 1000000015047466219876688855040.0;\n        }\n        _4539 = _4552;\n    }\n    float _4564 = tx;\n    float _4567 = (_4564 > 0.0) ? _4564 : 1000000015047466219876688855040.0;\n    tx = _4567;\n    float _4568 = ty;\n    float _4571 = (_4568 > 0.0) ? _4568 : 1000000015047466219876688855040.0;\n    ty = _4571;\n    float _4581 = min(_4567, min(_4571, (_4539 > 0.0) ? _4539 : 1000000015047466219876688855040.0));\n    if (_4581 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _4597 = (fa_world_pos + (d * _4581)) - posw.xyz;\n    vec3 _4602;\n    if (dot(_4597, _4597) > 1.0000000133514319600180897396058e-10)\n    {\n        _4602 = normalize(_4597);\n    }\n    else\n    {\n        _4602 = d;\n    }\n    return _4602;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4277;\n    if (lv == 0)\n    {\n        _4277 = 0.0;\n    }\n    else\n    {\n        _4277 = res + 2.0;\n    }\n    float _4287;\n    if (lv == 0)\n    {\n        _4287 = 0.0;\n    }\n    else\n    {\n        _4287 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4277, _4287)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4333;\n    if (res > 64.5)\n    {\n        _4333 = 5.0;\n    }\n    else\n    {\n        _4333 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4348 = clamp(rough, 0.0, 1.0) * (_4333 - 1.0);\n    int _4355 = int(min(floor(_4348), _4333 - 2.0));\n    float _4360 = _4348 - float(_4355);\n    vec3 param = d;\n    vec2 _4364 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4355;\n    vec2 param_4 = _4364;\n    vec3 _4374 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4360 < 0.00200000009499490261077880859375)\n    {\n        return _4374;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4355 + 1;\n    vec2 param_8 = _4364;\n    return mix(_4374, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4360));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _4628 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _4632 = _4628 > 0.0005000000237487256526947021484375;\n    bool _4639;\n    if (_4632)\n    {\n        _4639 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _4639 = _4632;\n    }\n    if (_4639)\n    {\n        float _4645 = rough * rough;\n        float _4676 = 0.60000002384185791015625 * _4645;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _4645)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _4676, 0.0500000007450580596923828125 + _4676, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_4645 * 0.60000002384185791015625)) * _4628;\n    }\n    vec4 _4740;\n    vec4 _4761;\n    vec4 _4775;\n    vec4 _4789;\n    vec4 _4803;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _4628;\n        bool _4730;\n        if (_4632)\n        {\n            _4730 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _4730 = _4632;\n        }\n        bool run = _4730;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _4740 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _4740 = fa_mesh_fs_params[47];\n            }\n            origin = _4740.xy;\n            res = _4740.z;\n            wgt = _4740.w;\n            run = _4740.w > 0.0;\n            if (t == 1)\n            {\n                _4761 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _4761 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _4775 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _4775 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _4789 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _4789 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _4803 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _4803 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _4761;\n                vec4 param_2 = _4775;\n                vec4 param_3 = _4789;\n                vec4 param_4 = _4803;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _5572 = cross(cross(L.ht, v), L.ht);\n        if (dot(_5572, _5572) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_5572), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _5600;\n            if (L.aniso >= 0.0)\n            {\n                _5600 = L.b;\n            }\n            else\n            {\n                _5600 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_5600, v), _5600), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _5631 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _5631.x) + (vec3(L.f90) * _5631.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _5701 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _5701.x) + _5701.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _6569 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _6573 = fa_xm_origin(param_1);\n    vec2 _6579 = (uv * _6569) - vec2(0.5);\n    vec2 _6582 = fract(_6579);\n    vec2 _6585 = floor(_6579);\n    vec2 param_2 = _6569;\n    vec2 param_3 = _6573;\n    vec2 param_4 = _6585;\n    vec2 param_5 = _6569;\n    vec2 param_6 = _6573;\n    vec2 param_7 = _6585 + vec2(1.0, 0.0);\n    vec2 param_8 = _6569;\n    vec2 param_9 = _6573;\n    vec2 param_10 = _6585 + vec2(0.0, 1.0);\n    vec2 param_11 = _6569;\n    vec2 param_12 = _6573;\n    vec2 param_13 = _6585 + vec2(1.0);\n    vec3 _6627 = vec3(_6582.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _6627), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _6627), vec3(_6582.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _6646 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _6650 = clamp(lod, 0.0, _6646);\n    int _6654 = int(floor(_6650));\n    int param = _6654;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _6664 = float(_6654);\n    float _6665 = _6650 - _6664;\n    bool _6667 = _6665 > 0.001000000047497451305389404296875;\n    bool _6674;\n    if (_6667)\n    {\n        _6674 = _6664 < _6646;\n    }\n    else\n    {\n        _6674 = _6667;\n    }\n    if (_6674)\n    {\n        int param_2 = _6654 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_6665));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6700 = fa_env_brdf(param, param_1);\n    vec3 _6724 = ((vec3(1.0) - clamp((f0 * _6700.x) + (vec3(f90) * _6700.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _6724;\n    float _6730 = max(s.thickness, 0.0);\n    bool _6735 = _6730 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _6735)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _6730);\n    }\n    bool _6760 = fa_mesh_fs_params[30].w > 1.5;\n    bool _6766;\n    if (_6760)\n    {\n        _6766 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _6766 = _6760;\n    }\n    bool _6773;\n    if (!_6766)\n    {\n        _6773 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _6773 = _6766;\n    }\n    if (_6773)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _6788 = vec4(fa_world_pos, 1.0);\n    float _6793 = dot(fa_mesh_fs_params[28], _6788);\n    vec2 uv0 = vec2(0.5);\n    if (_6793 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _6811 = vec2(dot(fa_mesh_fs_params[26], _6788), dot(fa_mesh_fs_params[27], _6788)) / vec2(_6793);\n        float _6819;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6819 = (_6811.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6819 = 0.5 - (_6811.y * 0.5);\n        }\n        uv0 = vec2((_6811.x * 0.5) + 0.5, _6819);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _6840 = fa_xm_size(param_2);\n        vec2 _6848 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _6840);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_6848), 0).w > 0.5)\n        {\n            int _6868 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _6891 = abs(dx) > _6868;\n                    bool _6899;\n                    if (!_6891)\n                    {\n                        _6899 = abs(dy) > _6868;\n                    }\n                    else\n                    {\n                        _6899 = _6891;\n                    }\n                    if (_6899)\n                    {\n                        continue;\n                    }\n                    vec4 _6920 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_6848 + vec2(float(dx), float(dy)), vec2(0.0), _6840 - vec2(1.0))), 0);\n                    if (_6920.w > 0.5)\n                    {\n                        acc += _6920.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _6724 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_6735)\n    {\n        vec4 _6968 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _6730), 1.0);\n        float _6973 = dot(fa_mesh_fs_params[28], _6968);\n        uv = vec2(0.5);\n        if (_6973 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _6990 = vec2(dot(fa_mesh_fs_params[26], _6968), dot(fa_mesh_fs_params[27], _6968)) / vec2(_6973);\n            float _6998;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _6998 = (_6990.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _6998 = 0.5 - (_6990.y * 0.5);\n            }\n            uv = vec2((_6990.x * 0.5) + 0.5, _6998);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    int _3378 = int(fa_shadows[25].x + 0.5);\n    float _3388 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _3393 = _3378 > 0;\n    bool _3402;\n    if (_3393)\n    {\n        int param = _3378 - 1;\n        _3402 = _3388 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _3402 = _3393;\n    }\n    if (_3402)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _3408 = _3378 > 1;\n        bool _3415;\n        if (_3408)\n        {\n            _3415 = _3388 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3415 = _3408;\n        }\n        if (_3415)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _3421 = _3378 > 2;\n        bool _3428;\n        if (_3421)\n        {\n            _3428 = _3388 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3428 = _3421;\n        }\n        if (_3428)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _3434 = _3378 > 3;\n        bool _3441;\n        if (_3434)\n        {\n            _3441 = _3388 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3441 = _3434;\n        }\n        if (_3441)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8332 = ivec2(frag) & ivec2(3);\n    int _8335 = _8332.x;\n    int _8338 = _8332.y;\n    int _8339 = _8338 & 1;\n    int _8352 = _8338 >> 1;\n    return (float((4 * ((2 * ((_8335 & 1) ^ _8339)) + _8339)) + ((2 * ((_8335 >> 1) ^ _8352)) + _8352)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8375 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8375)\n    {\n        vec3 param = c;\n        vec3 _8380 = fa_linear_to_srgb(param);\n        c = _8380;\n    }\n    float _8385 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8390;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8400;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8400 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8400 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8400, 0.0);\n        _8390 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8390 = 0.5;\n    }\n    c = floor((c * _8385) + vec3(_8390)) / vec3(_8385);\n    if (_8375)\n    {\n        vec3 param_2 = c;\n        vec3 _8430 = fa_srgb_to_linear(param_2);\n        c = _8430;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11108 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11108 = -_11108;\n    }\n    vec2 param = fa_uv;\n    vec2 _10247 = fa_retro_uv(param);\n    bool _10254 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10262;\n    if (_10254)\n    {\n        _10262 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10262 = _10254;\n    }\n    vec4 _10263;\n    if (_10262)\n    {\n        _10263 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10263 = fa_mesh_fs_params[0];\n    }\n    vec3 _10275 = normalize(_10263.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11108, fa_world_tangent, _10247, fa_vertex_color, _10275, gl_FrontFacing);\n    Surface _10283 = fa_standard_surface(param_2);\n    vec3 _11139 = _10283.albedo;\n    float _11140 = _10283.alpha;\n    vec3 _11141 = _10283.normal;\n    float _11142 = _10283.metallic;\n    float _11143 = _10283.roughness;\n    float _11144 = _10283.occlusion;\n    vec3 _11145 = _10283.emission;\n    float _11146 = _10283.clearcoat;\n    float _11147 = _10283.clearcoat_roughness;\n    vec3 _11148 = _10283.sheen_color;\n    float _11149 = _10283.sheen_roughness;\n    float _11150 = _10283.anisotropy;\n    float _11151 = _10283.anisotropy_rotation;\n    float _11152 = _10283.specular;\n    float _11153 = _10283.ior;\n    vec3 _11154 = _10283.specular_color;\n    float _11155 = _10283.transmission;\n    float _11156 = _10283.thickness;\n    vec3 _11157 = _10283.attenuation_color;\n    float _11158 = _10283.attenuation_distance;\n    float _11159 = _10283.hair;\n    float _11160 = _10283.hair_shift;\n    float _11161 = _10283.hair_secondary_shift;\n    vec3 _11162 = _10283.hair_secondary_color;\n    float _11163 = _10283.hair_wrap;\n    vec2 _11164 = _10283.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11108, fa_world_tangent, _10247, fa_vertex_color, _10275, gl_FrontFacing);\n    Surface param_4 = _10283;\n    surface(param_3, param_4);\n    _11139 = param_4.albedo;\n    _11140 = param_4.alpha;\n    _11141 = param_4.normal;\n    _11142 = param_4.metallic;\n    _11143 = param_4.roughness;\n    _11144 = param_4.occlusion;\n    _11145 = param_4.emission;\n    _11146 = param_4.clearcoat;\n    _11147 = param_4.clearcoat_roughness;\n    _11148 = param_4.sheen_color;\n    _11149 = param_4.sheen_roughness;\n    _11150 = param_4.anisotropy;\n    _11151 = param_4.anisotropy_rotation;\n    _11152 = param_4.specular;\n    _11153 = param_4.ior;\n    _11154 = param_4.specular_color;\n    _11155 = param_4.transmission;\n    _11156 = param_4.thickness;\n    _11157 = param_4.attenuation_color;\n    _11158 = param_4.attenuation_distance;\n    _11159 = param_4.hair;\n    _11160 = param_4.hair_shift;\n    _11161 = param_4.hair_secondary_shift;\n    _11162 = param_4.hair_secondary_color;\n    _11163 = param_4.hair_wrap;\n    _11164 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11108;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11139 = param_7;\n    _11141 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164);\n        vec3 param_10 = _11108;\n        fa_apply_weather(param_9, param_10);\n        _11139 = param_9.albedo;\n        _11140 = param_9.alpha;\n        _11141 = param_9.normal;\n        _11142 = param_9.metallic;\n        _11143 = param_9.roughness;\n        _11144 = param_9.occlusion;\n        _11145 = param_9.emission;\n        _11146 = param_9.clearcoat;\n        _11147 = param_9.clearcoat_roughness;\n        _11148 = param_9.sheen_color;\n        _11149 = param_9.sheen_roughness;\n        _11150 = param_9.anisotropy;\n        _11151 = param_9.anisotropy_rotation;\n        _11152 = param_9.specular;\n        _11153 = param_9.ior;\n        _11154 = param_9.specular_color;\n        _11155 = param_9.transmission;\n        _11156 = param_9.thickness;\n        _11157 = param_9.attenuation_color;\n        _11158 = param_9.attenuation_distance;\n        _11159 = param_9.hair;\n        _11160 = param_9.hair_shift;\n        _11161 = param_9.hair_secondary_shift;\n        _11162 = param_9.hair_secondary_color;\n        _11163 = param_9.hair_wrap;\n        _11164 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11139;\n    }\n    else\n    {\n        vec3 _10335 = normalize(_11141);\n        float _10342 = clamp(_11142, 0.0, 1.0);\n        float _10346 = clamp(_11143, 0.0500000007450580596923828125, 1.0);\n        float _10350 = _10346 * _10346;\n        float _10354 = _10350 * _10350;\n        float _10359 = max(dot(_10335, _10275), 9.9999997473787516355514526367188e-05);\n        float _10365 = 1.0 - _10342;\n        float _10366 = clamp(_11155, 0.0, 1.0) * _10365;\n        vec3 _10375 = (_11139 * _10365) * (1.0 - _10366);\n        vec3 _10382 = mix(vec3(0.039999999105930328369140625), _11139, vec3(_10342));\n        vec3 f0 = _10382;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11108, fa_world_tangent, _10247, fa_vertex_color, _10275, gl_FrontFacing);\n        Surface param_12 = Surface(_11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164);\n        vec3 param_13 = _10335;\n        vec3 param_14 = _10275;\n        float param_15 = _10342;\n        float param_16 = _10346;\n        vec3 param_17 = _10382;\n        FaLayers _10398 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10335;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10375) * _11144;\n        if (_10398.on)\n        {\n            lit *= _10398.base_scale;\n        }\n        int _10420 = fa_cl_ndir + fa_cl_local;\n        float _10508;\n        for (int ln = 0; ln < _10420; ln++)\n        {\n            int param_19 = ln;\n            int _10433 = fa_cl_light(param_19);\n            int param_20 = _10433;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11108;\n            bool _10446 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10453;\n            if (_10446)\n            {\n                int param_21 = _10433;\n                _10453 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _10453 = _10446;\n            }\n            if (_10453)\n            {\n                int param_22 = _10433;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11108;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10433;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _10472 = fa_light_shadowed(param_25, param_26, param_27);\n            float _10479 = dot(_10335, _10472.direction);\n            float _10480 = max(_10479, 0.0);\n            float _10486 = _10472.attenuation * _10472.shadow;\n            vec3 _10491 = normalize(_10472.direction + _10275);\n            float _10496 = max(dot(_10335, _10491), 0.0);\n            float _10501 = max(dot(_10275, _10491), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10398.on)\n                {\n                    _10508 = _10398.f90;\n                }\n                else\n                {\n                    _10508 = 1.0;\n                }\n                int param_28 = _10433;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10335;\n                vec3 param_31 = _10275;\n                vec3 param_32 = _10375;\n                vec3 param_33 = f0;\n                float param_34 = _10508;\n                float param_35 = _10346;\n                float param_36 = _10359;\n                float param_37 = _10486;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10398.on)\n                {\n                    FaLayers param_38 = _10398;\n                    vec3 param_39 = area;\n                    int param_40 = _10433;\n                    vec3 param_41 = _10335;\n                    vec3 param_42 = _10275;\n                    vec3 param_43 = _10472.direction;\n                    float param_44 = _10359;\n                    float param_45 = _10486;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10398.on)\n                {\n                    FaLayers param_46 = _10398;\n                    vec3 param_47 = _10375;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10335;\n                    vec3 param_50 = _10275;\n                    vec3 param_51 = _10472.direction;\n                    vec3 param_52 = _10491;\n                    float param_53 = _10480;\n                    float param_54 = _10359;\n                    float param_55 = _10496;\n                    float param_56 = _10501;\n                    float param_57 = _10350;\n                    float param_58 = _10354;\n                    int param_59 = _10433;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _10486));\n                }\n                else\n                {\n                    float _10610 = ((_10496 * _10496) * (_10354 - 1.0)) + 1.0;\n                    int param_60 = _10433;\n                    lit += (((_10375 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _10501, 5.0))) * (((_10354 / ((3.1415927410125732421875 * _10610) * _10610)) * (0.5 / max(mix((2.0 * _10480) * _10359, _10480 + _10359, _10350), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _10480))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_10480 * _10486));\n                }\n            }\n            if (_10446 && (!fa_light_is_area))\n            {\n                float _10678 = clamp(-_10479, 0.0, 1.0);\n                if (_10678 > 0.0)\n                {\n                    int param_61 = _10433;\n                    lit += (((_10375 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_10486 * _10678) * pow(clamp(dot(_10275, -_10472.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10398;\n        vec3 param_63 = _10335;\n        vec3 param_64 = _10275;\n        vec3 param_65 = f0;\n        float param_66 = _10346;\n        float param_67 = _11144;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10366 > 0.0)\n        {\n            float _10739;\n            if (_10398.on)\n            {\n                _10739 = _10398.f90;\n            }\n            else\n            {\n                _10739 = 1.0;\n            }\n            float _10747;\n            if (_10398.on)\n            {\n                _10747 = _10398.base_scale;\n            }\n            else\n            {\n                _10747 = 1.0;\n            }\n            Surface param_68 = Surface(_11139, _11140, _11141, _11142, _11143, _11144, _11145, _11146, _11147, _11148, _11149, _11150, _11151, _11152, _11153, _11154, _11155, _11156, _11157, _11158, _11159, _11160, _11161, _11162, _11163, _11164);\n            vec3 param_69 = _10335;\n            vec3 param_70 = _10275;\n            float param_71 = _10346;\n            vec3 param_72 = f0;\n            float param_73 = _10739;\n            float param_74 = _10747;\n            float param_75 = _10366;\n            float param_76 = fa_tr_blend;\n            vec3 _10771 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _10771;\n        }\n        result = lit;\n    }\n    vec3 _10778 = result;\n    vec3 _10779 = _10778 + _11145;\n    result = _10779;\n    vec3 param_77 = _10779;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _10788 = fa_mesh_fs_params[7].w > 0.0;\n    bool _10795;\n    if (!_10788)\n    {\n        _10795 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _10795 = _10788;\n    }\n    if (_10795)\n    {\n        bool _10811;\n        if (_10254)\n        {\n            _10811 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _10811 = _10254;\n        }\n        vec4 _10812;\n        if (_10811)\n        {\n            _10812 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _10812 = fa_mesh_fs_params[0];\n        }\n        vec3 _10822 = fa_world_pos - _10812.xyz;\n        float _10828 = dot(_10822, fa_mesh_fs_params[9].xyz);\n        bool _10832 = fa_mesh_fs_params[9].w > 0.5;\n        float _10833;\n        if (_10832)\n        {\n            _10833 = _10828;\n        }\n        else\n        {\n            _10833 = length(_10822);\n        }\n        float _10845 = _10833 - fa_mesh_fs_params[8].x;\n        if (_10845 > 0.0)\n        {\n            float _10854 = fa_mesh_fs_params[7].w * _10845;\n            float tau = _10854 * _10854;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _10870;\n                if (_10832)\n                {\n                    _10870 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _10828);\n                }\n                else\n                {\n                    bool _10890;\n                    if (_10254)\n                    {\n                        _10890 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _10890 = _10254;\n                    }\n                    vec4 _10891;\n                    if (_10890)\n                    {\n                        _10891 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _10891 = fa_mesh_fs_params[0];\n                    }\n                    _10870 = _10891.y;\n                }\n                float _10910 = mix(_10870, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _10833, 0.0, 1.0));\n                float _10914 = fa_world_pos.y - _10910;\n                float _10919 = _10910 - fa_mesh_fs_params[8].z;\n                float _10924 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _10927 = _10919 <= 0.0;\n                bool _10928 = !_10927;\n                bool _10934;\n                if (_10928)\n                {\n                    _10934 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10934 = _10927;\n                }\n                float _10935;\n                if (_10934)\n                {\n                    _10935 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _10935 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _10919, 80.0));\n                }\n                bool _10962;\n                if (_10928)\n                {\n                    _10962 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10962 = _10927;\n                }\n                float _10963;\n                if (_10962)\n                {\n                    _10963 = fa_mesh_fs_params[8].y * _10919;\n                }\n                else\n                {\n                    _10963 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10919, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _10988 = _10924 <= 0.0;\n                bool _10995;\n                if (!_10988)\n                {\n                    _10995 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _10995 = _10988;\n                }\n                float _10996;\n                if (_10995)\n                {\n                    _10996 = fa_mesh_fs_params[8].y * _10924;\n                }\n                else\n                {\n                    _10996 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _10924, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11023;\n                if (abs(_10914) < 0.001000000047497451305389404296875)\n                {\n                    _11023 = _10935;\n                }\n                else\n                {\n                    _11023 = (_10996 - _10963) / _10914;\n                }\n                tau += (_10845 * max(_11023, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_10833 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11076 = 1.0 - fa_tr_blend;\n        result /= vec3(_11076);\n        _11140 *= _11076;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11093 = fa_retro_depth(param_79);\n        result = _11093;\n    }\n    fa_frag_color = vec4(result, _11140);\n}\n\n",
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
            "inst_name": "_62",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_167",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _352 = int(fa_skin[0].y);\n    return (_352 == (-2)) ? fa_anim_header : _352;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _362 = fa_morph_header();\n    if (_362 < 0)\n    {\n        return;\n    }\n    int param = _362;\n    vec4 _371 = fa_pal_texel(param);\n    int _377 = min(int(_371.x), 64);\n    int _381 = int(_371.y);\n    int _386 = max(int(_371.z), 1);\n    int _390 = int(_371.w);\n    int _393 = _390 & 1;\n    int _394 = 1 + _393;\n    int _398 = _394 + ((_390 >> 1) & 1);\n    if (gl_VertexID >= _381)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _438;\n    for (int i = 0; i < _377; i++)\n    {\n        int param_1 = (_362 + 1) + (i >> 1);\n        vec4 _433 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _438 = _433.xy;\n        }\n        else\n        {\n            _438 = _433.zw;\n        }\n        int _456 = ((int(_438.x) * _381) + gl_VertexID) * _398;\n        int param_2 = _456;\n        int param_3 = _386;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _438.y);\n        if (shading)\n        {\n            if (_393 != 0)\n            {\n                int param_4 = _456 + 1;\n                int param_5 = _386;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _438.y);\n            }\n            if ((_390 & 2) != 0)\n            {\n                int param_6 = _456 + _394;\n                int param_7 = _386;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _438.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _515 = tangent;\n    vec3 _517 = _515.xyz + dt;\n    tangent.x = _517.x;\n    tangent.y = _517.y;\n    tangent.z = _517.z;\n    bool _531;\n    if (shading)\n    {\n        _531 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _531 = shading;\n    }\n    if (_531)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_390 & 2) != 0)\n        {\n            vec4 _547 = tangent;\n            vec4 _549 = tangent;\n            vec4 _554 = tangent;\n            vec3 _556 = _554.xyz * inversesqrt(max(dot(_547.xyz, _549.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _556.x;\n            tangent.y = _556.y;\n            tangent.z = _556.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _233 = cross(model[1].xyz, model[2].xyz);\n    float _237 = (dot(model[0].xyz, _233) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_233 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _237, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _237), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _588 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _748 = _588.uv;\n    VertexData param_6 = _588;\n    vertex(param_6);\n    _748 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _619 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _619;\n    vec4 param_7 = _619;\n    vec4 _622 = fa_retro_snap(param_7);\n    clip = _622;\n    vec2 param_8 = _748;\n    vec4 param_9 = _622;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_197",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_349",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _326 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _326) & 65535u);\n    return float((weights[i >> 1] >> _326) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _373 = int(fa_skin[1].x);\n    if (_373 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _390 = uintBitsToFloat(weights[i]);\n            int _403 = base + ((int(joints[i]) + ((_390 < 0.0) ? 256 : 0)) * 3);\n            float _406 = abs(_390);\n            int param = _403;\n            r0 += (fa_pal_texel(param) * _406);\n            int param_1 = _403 + 1;\n            r1 += (fa_pal_texel(param_1) * _406);\n            int param_2 = _403 + 2;\n            r2 += (fa_pal_texel(param_2) * _406);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _373)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _457 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_457 == 0.0)\n            {\n                break;\n            }\n            int _468 = base + (param_6 * 3);\n            total += _457;\n            int param_7 = _468;\n            r0 += (fa_pal_texel(param_7) * _457);\n            int param_8 = _468 + 1;\n            r1 += (fa_pal_texel(param_8) * _457);\n            int param_9 = _468 + 2;\n            r2 += (fa_pal_texel(param_9) * _457);\n        }\n        if ((_373 < 8) && (total > 0.0))\n        {\n            vec4 _506 = vec4(total);\n            r0 /= _506;\n            r1 /= _506;\n            r2 /= _506;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _222 = cross(model[1].xyz, model[2].xyz);\n    float _226 = (dot(model[0].xyz, _222) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_222 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _226, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _226), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _580 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _735 = _580.uv;\n    VertexData param_6 = _580;\n    vertex(param_6);\n    _735 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _611 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _611;\n    vec4 param_7 = _611;\n    vec4 _614 = fa_retro_snap(param_7);\n    clip = _614;\n    vec2 param_8 = _735;\n    vec4 param_9 = _614;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _696 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _696;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_84",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_186",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_360",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _611 = int(fa_skin[0].y);\n    return (_611 == (-2)) ? fa_anim_header : _611;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _621 = fa_morph_header();\n    if (_621 < 0)\n    {\n        return;\n    }\n    int param = _621;\n    vec4 _630 = fa_pal_texel(param);\n    int _636 = min(int(_630.x), 64);\n    int _640 = int(_630.y);\n    int _645 = max(int(_630.z), 1);\n    int _649 = int(_630.w);\n    int _652 = _649 & 1;\n    int _653 = 1 + _652;\n    int _657 = _653 + ((_649 >> 1) & 1);\n    if (gl_VertexID >= _640)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _697;\n    for (int i = 0; i < _636; i++)\n    {\n        int param_1 = (_621 + 1) + (i >> 1);\n        vec4 _692 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _697 = _692.xy;\n        }\n        else\n        {\n            _697 = _692.zw;\n        }\n        int _715 = ((int(_697.x) * _640) + gl_VertexID) * _657;\n        int param_2 = _715;\n        int param_3 = _645;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _697.y);\n        if (shading)\n        {\n            if (_652 != 0)\n            {\n                int param_4 = _715 + 1;\n                int param_5 = _645;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _697.y);\n            }\n            if ((_649 & 2) != 0)\n            {\n                int param_6 = _715 + _653;\n                int param_7 = _645;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _697.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _774 = tangent;\n    vec3 _776 = _774.xyz + dt;\n    tangent.x = _776.x;\n    tangent.y = _776.y;\n    tangent.z = _776.z;\n    bool _790;\n    if (shading)\n    {\n        _790 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _790 = shading;\n    }\n    if (_790)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_649 & 2) != 0)\n        {\n            vec4 _806 = tangent;\n            vec4 _808 = tangent;\n            vec4 _813 = tangent;\n            vec3 _815 = _813.xyz * inversesqrt(max(dot(_806.xyz, _808.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _815.x;\n            tangent.y = _815.y;\n            tangent.z = _815.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _352 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _352) & 65535u);\n    return float((weights[i >> 1] >> _352) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _399 = int(fa_skin[1].x);\n    if (_399 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _416 = uintBitsToFloat(weights[i]);\n            int _429 = base + ((int(joints[i]) + ((_416 < 0.0) ? 256 : 0)) * 3);\n            float _432 = abs(_416);\n            int param = _429;\n            r0 += (fa_pal_texel(param) * _432);\n            int param_1 = _429 + 1;\n            r1 += (fa_pal_texel(param_1) * _432);\n            int param_2 = _429 + 2;\n            r2 += (fa_pal_texel(param_2) * _432);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _399)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _483 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_483 == 0.0)\n            {\n                break;\n            }\n            int _494 = base + (param_6 * 3);\n            total += _483;\n            int param_7 = _494;\n            r0 += (fa_pal_texel(param_7) * _483);\n            int param_8 = _494 + 1;\n            r1 += (fa_pal_texel(param_8) * _483);\n            int param_9 = _494 + 2;\n            r2 += (fa_pal_texel(param_9) * _483);\n        }\n        if ((_399 < 8) && (total > 0.0))\n        {\n            vec4 _532 = vec4(total);\n            r0 /= _532;\n            r1 /= _532;\n            r2 /= _532;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _847 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1017 = _847.uv;\n    VertexData param_6 = _847;\n    vertex(param_6);\n    _1017 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _878 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _878;\n    vec4 param_7 = _878;\n    vec4 _881 = fa_retro_snap(param_7);\n    clip = _881;\n    vec2 param_8 = _1017;\n    vec4 param_9 = _881;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _983 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _983;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_110",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_212",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_386",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _226 = cross(model[1].xyz, model[2].xyz);\n    float _230 = (dot(model[0].xyz, _226) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_226 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _230, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _230), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _361;\n    if (has_prev)\n    {\n        _361 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _361 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _376 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _633 = _376.uv;\n    VertexData param_6 = _376;\n    vertex(param_6);\n    _633 = param_6.uv;\n    mat4 _384 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _391 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _410 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _391;\n    vec4 clip = _410;\n    vec4 param_7 = _410;\n    vec4 _416 = fa_retro_snap(param_7);\n    clip = _416;\n    vec2 param_8 = _633;\n    vec4 param_9 = _416;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_384 * _391).z;\n    fa_pre_r0 = vec3(_384[0].x, _384[1].x, _384[2].x);\n    fa_pre_r1 = vec3(_384[0].y, _384[1].y, _384[2].y);\n    fa_pre_r2 = vec3(_384[0].z, _384[1].z, _384[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_361)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _391).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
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
            "inst_name": "_80",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_190",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_357",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _378 = int(fa_skin[0].y);\n    return (_378 == (-2)) ? fa_anim_header : _378;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _388 = fa_morph_header();\n    if (_388 < 0)\n    {\n        return;\n    }\n    int param = _388;\n    vec4 _397 = fa_pal_texel(param);\n    int _403 = min(int(_397.x), 64);\n    int _407 = int(_397.y);\n    int _412 = max(int(_397.z), 1);\n    int _416 = int(_397.w);\n    int _419 = _416 & 1;\n    int _420 = 1 + _419;\n    int _424 = _420 + ((_416 >> 1) & 1);\n    if (gl_VertexID >= _407)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _464;\n    for (int i = 0; i < _403; i++)\n    {\n        int param_1 = (_388 + 1) + (i >> 1);\n        vec4 _459 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _464 = _459.xy;\n        }\n        else\n        {\n            _464 = _459.zw;\n        }\n        int _482 = ((int(_464.x) * _407) + gl_VertexID) * _424;\n        int param_2 = _482;\n        int param_3 = _412;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _464.y);\n        if (shading)\n        {\n            if (_419 != 0)\n            {\n                int param_4 = _482 + 1;\n                int param_5 = _412;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _464.y);\n            }\n            if ((_416 & 2) != 0)\n            {\n                int param_6 = _482 + _420;\n                int param_7 = _412;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _464.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _541 = tangent;\n    vec3 _543 = _541.xyz + dt;\n    tangent.x = _543.x;\n    tangent.y = _543.y;\n    tangent.z = _543.z;\n    bool _557;\n    if (shading)\n    {\n        _557 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _557 = shading;\n    }\n    if (_557)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_416 & 2) != 0)\n        {\n            vec4 _573 = tangent;\n            vec4 _575 = tangent;\n            vec4 _580 = tangent;\n            vec3 _582 = _580.xyz * inversesqrt(max(dot(_573.xyz, _575.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _582.x;\n            tangent.y = _582.y;\n            tangent.z = _582.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _261 = cross(model[1].xyz, model[2].xyz);\n    float _265 = (dot(model[0].xyz, _261) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_261 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _265, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _265), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _609 = fa_pal_texel(param);\n    int _614 = min(int(_609.x), 64);\n    int _618 = int(_609.y);\n    int _623 = max(int(_609.z), 1);\n    int _627 = int(_609.w);\n    int _635 = (1 + (_627 & 1)) + ((_627 >> 1) & 1);\n    if (gl_VertexID >= _618)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _666;\n    for (int i = 0; i < _614; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _661 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _666 = _661.xy;\n        }\n        else\n        {\n            _666 = _661.zw;\n        }\n        int param_2 = ((int(_666.x) * _618) + gl_VertexID) * _635;\n        int param_3 = _623;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _666.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _702 = int(fa_skin[0].z);\n    int hp = _702;\n    if (_702 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _815;\n    if (has_prev)\n    {\n        _815 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _815 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _830 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1109 = _830.uv;\n    VertexData param_6 = _830;\n    vertex(param_6);\n    _1109 = param_6.uv;\n    mat4 _838 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _845 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _864 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _845;\n    vec4 clip = _864;\n    vec4 param_7 = _864;\n    vec4 _870 = fa_retro_snap(param_7);\n    clip = _870;\n    vec2 param_8 = _1109;\n    vec4 param_9 = _870;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_838 * _845).z;\n    fa_pre_r0 = vec3(_838[0].x, _838[1].x, _838[2].x);\n    fa_pre_r1 = vec3(_838[0].y, _838[1].y, _838[2].y);\n    fa_pre_r2 = vec3(_838[0].z, _838[1].z, _838[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_815)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _845).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_117",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_225",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_811",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _355 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _355) & 65535u);\n    return float((weights[i >> 1] >> _355) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _253 = cross(model[1].xyz, model[2].xyz);\n    float _257 = (dot(model[0].xyz, _253) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_253 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _257, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _257), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _619 = int(fa_skin[1].x);\n    if (_619 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _636 = uintBitsToFloat(weights[i]);\n            int _648 = base + ((int(joints[i]) + ((_636 < 0.0) ? 256 : 0)) * 3);\n            float _651 = abs(_636);\n            int param = _648;\n            r0 += (fa_prev_pal_texel(param) * _651);\n            int param_1 = _648 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _651);\n            int param_2 = _648 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _651);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _619)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _702 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_702 == 0.0)\n            {\n                break;\n            }\n            int _713 = base + (param_6 * 3);\n            total += _702;\n            int param_7 = _713;\n            r0 += (fa_prev_pal_texel(param_7) * _702);\n            int param_8 = _713 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _702);\n            int param_9 = _713 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _702);\n        }\n        if ((_619 < 8) && (total > 0.0))\n        {\n            vec4 _751 = vec4(total);\n            r0 /= _751;\n            r1 /= _751;\n            r2 /= _751;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1069 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1069;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _873;\n    if (has_prev)\n    {\n        _873 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _873 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _888 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1171 = _888.uv;\n    VertexData param_6 = _888;\n    vertex(param_6);\n    _1171 = param_6.uv;\n    mat4 _896 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _903 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _922 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _903;\n    vec4 clip = _922;\n    vec4 param_7 = _922;\n    vec4 _928 = fa_retro_snap(param_7);\n    clip = _928;\n    vec2 param_8 = _1171;\n    vec4 param_9 = _928;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_896 * _903).z;\n    fa_pre_r0 = vec3(_896[0].x, _896[1].x, _896[2].x);\n    fa_pre_r1 = vec3(_896[0].y, _896[1].y, _896[2].y);\n    fa_pre_r2 = vec3(_896[0].z, _896[1].z, _896[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_873)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _903).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1129 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1129;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_110",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_217",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_869",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _861 = int(fa_skin[0].y);\n    return (_861 == (-2)) ? fa_anim_header : _861;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _871 = fa_morph_header();\n    if (_871 < 0)\n    {\n        return;\n    }\n    int param = _871;\n    vec4 _880 = fa_pal_texel(param);\n    int _886 = min(int(_880.x), 64);\n    int _890 = int(_880.y);\n    int _895 = max(int(_880.z), 1);\n    int _899 = int(_880.w);\n    int _902 = _899 & 1;\n    int _903 = 1 + _902;\n    int _907 = _903 + ((_899 >> 1) & 1);\n    if (gl_VertexID >= _890)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _947;\n    for (int i = 0; i < _886; i++)\n    {\n        int param_1 = (_871 + 1) + (i >> 1);\n        vec4 _942 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _947 = _942.xy;\n        }\n        else\n        {\n            _947 = _942.zw;\n        }\n        int _965 = ((int(_947.x) * _890) + gl_VertexID) * _907;\n        int param_2 = _965;\n        int param_3 = _895;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _947.y);\n        if (shading)\n        {\n            if (_902 != 0)\n            {\n                int param_4 = _965 + 1;\n                int param_5 = _895;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _947.y);\n            }\n            if ((_899 & 2) != 0)\n            {\n                int param_6 = _965 + _903;\n                int param_7 = _895;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _947.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1024 = tangent;\n    vec3 _1026 = _1024.xyz + dt;\n    tangent.x = _1026.x;\n    tangent.y = _1026.y;\n    tangent.z = _1026.z;\n    bool _1040;\n    if (shading)\n    {\n        _1040 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1040 = shading;\n    }\n    if (_1040)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_899 & 2) != 0)\n        {\n            vec4 _1056 = tangent;\n            vec4 _1058 = tangent;\n            vec4 _1063 = tangent;\n            vec3 _1065 = _1063.xyz * inversesqrt(max(dot(_1056.xyz, _1058.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1065.x;\n            tangent.y = _1065.y;\n            tangent.z = _1065.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _386 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _386) & 65535u);\n    return float((weights[i >> 1] >> _386) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _432 = int(fa_skin[1].x);\n    if (_432 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _449 = uintBitsToFloat(weights[i]);\n            int _462 = base + ((int(joints[i]) + ((_449 < 0.0) ? 256 : 0)) * 3);\n            float _465 = abs(_449);\n            int param = _462;\n            r0 += (fa_pal_texel(param) * _465);\n            int param_1 = _462 + 1;\n            r1 += (fa_pal_texel(param_1) * _465);\n            int param_2 = _462 + 2;\n            r2 += (fa_pal_texel(param_2) * _465);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _432)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _516 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_516 == 0.0)\n            {\n                break;\n            }\n            int _527 = base + (param_6 * 3);\n            total += _516;\n            int param_7 = _527;\n            r0 += (fa_pal_texel(param_7) * _516);\n            int param_8 = _527 + 1;\n            r1 += (fa_pal_texel(param_8) * _516);\n            int param_9 = _527 + 2;\n            r2 += (fa_pal_texel(param_9) * _516);\n        }\n        if ((_432 < 8) && (total > 0.0))\n        {\n            vec4 _565 = vec4(total);\n            r0 /= _565;\n            r1 /= _565;\n            r2 /= _565;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _284 = cross(model[1].xyz, model[2].xyz);\n    float _288 = (dot(model[0].xyz, _284) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_284 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _288, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _288), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _650 = int(fa_skin[1].x);\n    if (_650 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _667 = uintBitsToFloat(weights[i]);\n            int _679 = base + ((int(joints[i]) + ((_667 < 0.0) ? 256 : 0)) * 3);\n            float _682 = abs(_667);\n            int param = _679;\n            r0 += (fa_prev_pal_texel(param) * _682);\n            int param_1 = _679 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _682);\n            int param_2 = _679 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _682);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _650)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _733 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_733 == 0.0)\n            {\n                break;\n            }\n            int _744 = base + (param_6 * 3);\n            total += _733;\n            int param_7 = _744;\n            r0 += (fa_prev_pal_texel(param_7) * _733);\n            int param_8 = _744 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _733);\n            int param_9 = _744 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _733);\n        }\n        if ((_650 < 8) && (total > 0.0))\n        {\n            vec4 _782 = vec4(total);\n            r0 /= _782;\n            r1 /= _782;\n            r2 /= _782;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1092 = fa_pal_texel(param);\n    int _1097 = min(int(_1092.x), 64);\n    int _1101 = int(_1092.y);\n    int _1106 = max(int(_1092.z), 1);\n    int _1110 = int(_1092.w);\n    int _1118 = (1 + (_1110 & 1)) + ((_1110 >> 1) & 1);\n    if (gl_VertexID >= _1101)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1149;\n    for (int i = 0; i < _1097; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1144 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1149 = _1144.xy;\n        }\n        else\n        {\n            _1149 = _1144.zw;\n        }\n        int param_2 = ((int(_1149.x) * _1101) + gl_VertexID) * _1118;\n        int param_3 = _1106;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1149.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1185 = int(fa_skin[0].z);\n    int hp = _1185;\n    if (_1185 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1488 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1488) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1293;\n    if (has_prev)\n    {\n        _1293 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1293 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1308 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1608 = _1308.uv;\n    VertexData param_6 = _1308;\n    vertex(param_6);\n    _1608 = param_6.uv;\n    mat4 _1316 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1323 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1342 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1323;\n    vec4 clip = _1342;\n    vec4 param_7 = _1342;\n    vec4 _1348 = fa_retro_snap(param_7);\n    clip = _1348;\n    vec2 param_8 = _1608;\n    vec4 param_9 = _1348;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1316 * _1323).z;\n    fa_pre_r0 = vec3(_1316[0].x, _1316[1].x, _1316[2].x);\n    fa_pre_r1 = vec3(_1316[0].y, _1316[1].y, _1316[2].y);\n    fa_pre_r2 = vec3(_1316[0].z, _1316[1].z, _1316[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1293)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1323).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1570 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1570;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_141",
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
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_248",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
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
            "inst_name": "_420",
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
            "inst_name": "_1289",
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
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_79",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_176",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _275 = int(fa_skin[0].y);\n    return (_275 == (-2)) ? fa_anim_header : _275;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _285 = fa_morph_header();\n    if (_285 < 0)\n    {\n        return;\n    }\n    int param = _285;\n    vec4 _294 = fa_pal_texel(param);\n    int _300 = min(int(_294.x), 64);\n    int _304 = int(_294.y);\n    int _309 = max(int(_294.z), 1);\n    int _313 = int(_294.w);\n    int _316 = _313 & 1;\n    int _317 = 1 + _316;\n    int _321 = _317 + ((_313 >> 1) & 1);\n    if (gl_VertexID >= _304)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _361;\n    for (int i = 0; i < _300; i++)\n    {\n        int param_1 = (_285 + 1) + (i >> 1);\n        vec4 _356 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _361 = _356.xy;\n        }\n        else\n        {\n            _361 = _356.zw;\n        }\n        int _379 = ((int(_361.x) * _304) + gl_VertexID) * _321;\n        int param_2 = _379;\n        int param_3 = _309;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _361.y);\n        if (shading)\n        {\n            if (_316 != 0)\n            {\n                int param_4 = _379 + 1;\n                int param_5 = _309;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _361.y);\n            }\n            if ((_313 & 2) != 0)\n            {\n                int param_6 = _379 + _317;\n                int param_7 = _309;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _361.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _438 = tangent;\n    vec3 _440 = _438.xyz + dt;\n    tangent.x = _440.x;\n    tangent.y = _440.y;\n    tangent.z = _440.z;\n    bool _454;\n    if (shading)\n    {\n        _454 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _454 = shading;\n    }\n    if (_454)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_313 & 2) != 0)\n        {\n            vec4 _470 = tangent;\n            vec4 _472 = tangent;\n            vec4 _477 = tangent;\n            vec3 _479 = _477.xyz * inversesqrt(max(dot(_470.xyz, _472.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _479.x;\n            tangent.y = _479.y;\n            tangent.z = _479.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _145 = cross(model[1].xyz, model[2].xyz);\n    float _150 = (dot(model[0].xyz, _145) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_145 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _150, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _150), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_109",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_206",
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
            "inst_name": "_271",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _248 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _248) & 65535u);\n    return float((weights[i >> 1] >> _248) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _296 = int(fa_skin[1].x);\n    if (_296 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _313 = uintBitsToFloat(weights[i]);\n            int _326 = base + ((int(joints[i]) + ((_313 < 0.0) ? 256 : 0)) * 3);\n            float _329 = abs(_313);\n            int param = _326;\n            r0 += (fa_pal_texel(param) * _329);\n            int param_1 = _326 + 1;\n            r1 += (fa_pal_texel(param_1) * _329);\n            int param_2 = _326 + 2;\n            r2 += (fa_pal_texel(param_2) * _329);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _296)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _380 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_380 == 0.0)\n            {\n                break;\n            }\n            int _391 = base + (param_6 * 3);\n            total += _380;\n            int param_7 = _391;\n            r0 += (fa_pal_texel(param_7) * _380);\n            int param_8 = _391 + 1;\n            r1 += (fa_pal_texel(param_8) * _380);\n            int param_9 = _391 + 2;\n            r2 += (fa_pal_texel(param_9) * _380);\n        }\n        if ((_296 < 8) && (total > 0.0))\n        {\n            vec4 _429 = vec4(total);\n            r0 /= _429;\n            r1 /= _429;\n            r2 /= _429;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _557 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _557;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_99",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_195",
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
            "inst_name": "_282",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _274 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _274) & 65535u);\n    return float((weights[i >> 1] >> _274) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _322 = int(fa_skin[1].x);\n    if (_322 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _339 = uintBitsToFloat(weights[i]);\n            int _352 = base + ((int(joints[i]) + ((_339 < 0.0) ? 256 : 0)) * 3);\n            float _355 = abs(_339);\n            int param = _352;\n            r0 += (fa_pal_texel(param) * _355);\n            int param_1 = _352 + 1;\n            r1 += (fa_pal_texel(param_1) * _355);\n            int param_2 = _352 + 2;\n            r2 += (fa_pal_texel(param_2) * _355);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _322)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _406 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_406 == 0.0)\n            {\n                break;\n            }\n            int _417 = base + (param_6 * 3);\n            total += _406;\n            int param_7 = _417;\n            r0 += (fa_pal_texel(param_7) * _406);\n            int param_8 = _417 + 1;\n            r1 += (fa_pal_texel(param_8) * _406);\n            int param_9 = _417 + 2;\n            r2 += (fa_pal_texel(param_9) * _406);\n        }\n        if ((_322 < 8) && (total > 0.0))\n        {\n            vec4 _455 = vec4(total);\n            r0 /= _455;\n            r1 /= _455;\n            r2 /= _455;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _534 = int(fa_skin[0].y);\n    return (_534 == (-2)) ? fa_anim_header : _534;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _544 = fa_morph_header();\n    if (_544 < 0)\n    {\n        return;\n    }\n    int param = _544;\n    vec4 _553 = fa_pal_texel(param);\n    int _559 = min(int(_553.x), 64);\n    int _563 = int(_553.y);\n    int _568 = max(int(_553.z), 1);\n    int _572 = int(_553.w);\n    int _575 = _572 & 1;\n    int _576 = 1 + _575;\n    int _580 = _576 + ((_572 >> 1) & 1);\n    if (gl_VertexID >= _563)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _620;\n    for (int i = 0; i < _559; i++)\n    {\n        int param_1 = (_544 + 1) + (i >> 1);\n        vec4 _615 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _620 = _615.xy;\n        }\n        else\n        {\n            _620 = _615.zw;\n        }\n        int _638 = ((int(_620.x) * _563) + gl_VertexID) * _580;\n        int param_2 = _638;\n        int param_3 = _568;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _620.y);\n        if (shading)\n        {\n            if (_575 != 0)\n            {\n                int param_4 = _638 + 1;\n                int param_5 = _568;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _620.y);\n            }\n            if ((_572 & 2) != 0)\n            {\n                int param_6 = _638 + _576;\n                int param_7 = _568;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _620.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _697 = tangent;\n    vec3 _699 = _697.xyz + dt;\n    tangent.x = _699.x;\n    tangent.y = _699.y;\n    tangent.z = _699.z;\n    bool _713;\n    if (shading)\n    {\n        _713 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _713 = shading;\n    }\n    if (_713)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_572 & 2) != 0)\n        {\n            vec4 _729 = tangent;\n            vec4 _731 = tangent;\n            vec4 _736 = tangent;\n            vec3 _738 = _736.xyz * inversesqrt(max(dot(_729.xyz, _731.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _738.x;\n            tangent.y = _738.y;\n            tangent.z = _738.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _161 = cross(model[1].xyz, model[2].xyz);\n    float _166 = (dot(model[0].xyz, _161) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_161 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _166, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _166), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos += fa_material_vs[0].xyz;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _824 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _824;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "slot": 4,
            "stage": "vertex",
            "size": 16,
            "struct_name": "fa_material_vs",
            "inst_name": "_125",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 1,
                "offset": 0,
                "glsl_name": "fa_material_vs"
              }
            ]
          },
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_221",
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
            "inst_name": "_308",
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
