{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "ee87336b721b3f92fdff6e34cbb593b4913e474c021ac277b9ac506fcdc5e5b2",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _139 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_139 >> 16) & 255), float((_139 >> 8) & 255), float(_139 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _189 = cross(model[1].xyz, model[2].xyz);\n    float _193 = (dot(model[0].xyz, _189) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_189 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _193, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _193), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _66 = fa_mesh_vs_params[11].x > 0.0;\n    bool _73;\n    if (_66)\n    {\n        _73 = p.w > 0.0;\n    }\n    else\n    {\n        _73 = _66;\n    }\n    if (_73)\n    {\n        vec2 _87 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _88 = p;\n        float _91 = p.w;\n        float _102 = p.w;\n        vec2 _103 = (floor(((_88.xy / vec2(_91)) * _87) + vec2(0.5)) / _87) * _102;\n        p.x = _103.x;\n        p.y = _103.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _115;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _115 = uv * p.w;\n    }\n    else\n    {\n        _115 = uv;\n    }\n    return _115;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _278 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _419 = _278.world_pos;\n    fa_world_pos = _419;\n    fa_world_normal = _278.world_normal;\n    fa_world_tangent = _278.world_tangent;\n    fa_vertex_color = _278.color;\n    vec4 _305 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_419, 1.0);\n    vec4 clip = _305;\n    vec4 param_6 = _305;\n    vec4 _308 = fa_retro_snap(param_6);\n    clip = _308;\n    vec2 param_7 = _278.uv;\n    vec4 param_8 = _308;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _6376[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _7660;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _7660 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _7660 = uv;\n    }\n    return _7660;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1661 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1668;\n    if (!_1661)\n    {\n        _1668 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1668 = _1661;\n    }\n    bool _1676;\n    if (!_1668)\n    {\n        _1676 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1676 = _1668;\n    }\n    bool _1683;\n    if (!_1676)\n    {\n        _1683 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1683 = _1676;\n    }\n    bool _1690;\n    if (!_1683)\n    {\n        _1690 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1690 = _1683;\n    }\n    if (_1690)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1700 = vec4(world_pos, 1.0);\n    float _1706 = dot(fa_mesh_fs_params[16], _1700);\n    if (!(_1706 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1728 = vec2(dot(fa_mesh_fs_params[14], _1700), dot(fa_mesh_fs_params[15], _1700)) / vec2(_1706);\n    int _1732 = int(fa_mesh_fs_params[18].x);\n    int _1736 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1736) + clamp(int(floor(((_1728.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1736 - 1)) * _1732)) + clamp(int(floor(((_1728.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1732 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1812 = fa_cluster_texel(param);\n    return ivec2(int(_1812.x), int(_1812.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7363 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7366 = fwidth(_7363);\n    bool _7369 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7376;\n    if (!_7369)\n    {\n        _7376 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7376 = _7369;\n    }\n    if (_7376)\n    {\n        fa_rt_slope = min(1.5 * _7366, 0.100000001490116119384765625 * _7363);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7391 = fa_cluster_lookup(param);\n    fa_cl_slot = _7391.x;\n    fa_cl_local = _7391.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _7644 = fa_linear_to_srgb(param);\n        c = _7644;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _7652 = fa_srgb_to_linear(param_1);\n            c = _7652;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _493;\n    if (i.front_facing)\n    {\n        _493 = i.world_normal;\n    }\n    else\n    {\n        _493 = -i.world_normal;\n    }\n    vec3 _517 = normalize(i.world_tangent.xyz - (_493 * dot(_493, i.world_tangent.xyz)));\n    vec3 _544 = normalize(((_517 * m.x) + ((cross(_493, _517) * i.world_tangent.w) * m.y)) + (_493 * m.z));\n    vec3 _547;\n    if (i.front_facing)\n    {\n        _547 = _544;\n    }\n    else\n    {\n        _547 = -_544;\n    }\n    return _547;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _7806 = fa_tex_fix(param_2, param_3);\n    vec4 _10828 = base_t;\n    _10828.x = _7806.x;\n    _10828.y = _7806.y;\n    _10828.z = _7806.z;\n    base_t = _10828;\n    vec4 _7820 = (_10828 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _10536 = i.world_normal;\n    vec2 _10559 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _7855 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_7855 * 2.0) - vec3(1.0);\n        bool _7862 = fa_mesh_fs_params[57].w > 0.5;\n        bool _7869;\n        if (_7862)\n        {\n            _7869 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _7869 = _7862;\n        }\n        if (_7869)\n        {\n            _10559 = m.xy;\n        }\n        else\n        {\n            vec3 _7878 = m;\n            vec2 _7880 = _7878.xy * fa_mesh_fs_params[6].x;\n            vec3 _10836 = _7878;\n            _10836.x = _7880.x;\n            _10836.y = _7880.y;\n            m = _10836;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _10836;\n            _10536 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _7910 = fa_tex_fix(param_12, param_13);\n    vec4 _10839 = mrt;\n    _10839.x = _7910.x;\n    _10839.y = _7910.y;\n    _10839.z = _7910.z;\n    mrt = _10839;\n    vec4 _7940 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _7940.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _7951 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _7983 = fa_tex_fix(param_20, param_21);\n    float _10541 = fa_mesh_fs_params[20].x;\n    float _10542 = fa_mesh_fs_params[20].y;\n    float _10545 = fa_mesh_fs_params[20].z;\n    float _10544 = fa_mesh_fs_params[21].w;\n    float _10547 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _10541 *= _7951.y;\n            _10542 *= _7951.z;\n            _10544 *= _7940.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _10545 *= mrt.x;\n            _10547 *= mrt.w;\n        }\n    }\n    return Surface(_7820.xyz, _7820.w, _10536, clamp(fa_mesh_fs_params[5].x * _7910.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _7910.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_7951.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _7983), _10541, _10542, fa_mesh_fs_params[21].xyz, _10544, _10545, fa_mesh_fs_params[20].w, _10547, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _10559);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1892 = rect.zw - rect.xy;\n    vec2 _1896 = _1892 * atlas;\n    vec2 _1900 = ddx * _1896;\n    vec2 _1904 = ddy * _1896;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1892), clamp(0.5 * log2(max(max(dot(_1900, _1900), dot(_1904, _1904)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1937 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1944;\n    if (!_1937)\n    {\n        _1944 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1944 = _1937;\n    }\n    if (_1944)\n    {\n        return;\n    }\n    vec3 _1950 = dFdx(world_pos);\n    vec3 _1953 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1957 = fa_cluster_texel(param);\n    int _1961 = int(_1957.w);\n    if (_1961 < 1)\n    {\n        return;\n    }\n    int _1971 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _1971;\n    vec4 _1975 = fa_light_texel(param_1);\n    vec2 _1978 = _1975.yz;\n    int _1982 = int(_1975.w);\n    int param_2 = _1971 + 1;\n    vec4 _1987 = fa_light_texel(param_2);\n    float _1988 = _1987.x;\n    int _1994 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _1998 = int(_1957.z);\n    vec3 _2263;\n    for (int k = 0; k < _1961; k++)\n    {\n        int _2011 = _1998 + k;\n        int param_3 = _1982 + (_2011 >> 2);\n        int _2028 = (_1971 + 2) + (int(fa_light_texel(param_3)[_2011 & 3]) * 7);\n        int param_4 = _2028 + 6;\n        vec4 _2033 = fa_light_texel(param_4);\n        if (((int(_2033.w + 0.5) >> _1994) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2028;\n        vec4 _2048 = fa_light_texel(param_5);\n        int param_6 = _2028 + 1;\n        vec4 _2053 = fa_light_texel(param_6);\n        int param_7 = _2028 + 2;\n        vec4 _2058 = fa_light_texel(param_7);\n        vec3 _2061 = _2048.xyz;\n        float _2066 = dot(_2061, world_pos) + _2048.w;\n        vec3 _2068 = _2053.xyz;\n        float _2073 = dot(_2068, world_pos) + _2053.w;\n        vec3 _2075 = _2058.xyz;\n        float _2080 = dot(_2075, world_pos) + _2058.w;\n        bool _2085 = abs(_2066) > 0.5;\n        bool _2093;\n        if (!_2085)\n        {\n            _2093 = abs(_2073) > 0.5;\n        }\n        else\n        {\n            _2093 = _2085;\n        }\n        bool _2101;\n        if (!_2093)\n        {\n            _2101 = abs(_2080) > 0.5;\n        }\n        else\n        {\n            _2101 = _2093;\n        }\n        if (_2101)\n        {\n            continue;\n        }\n        float _2116 = clamp(dot(geo_normal, normalize(_2075)) * _2033.z, 0.0, 1.0);\n        if (_2116 <= 0.0)\n        {\n            continue;\n        }\n        float _2136 = (clamp((0.5 - abs(_2080)) * 10.0, 0.0, 1.0) * _2116) * _2033.x;\n        vec2 _2144 = vec2(_2066 + 0.5, 0.5 - _2073);\n        vec2 _2154 = vec2(dot(_2061, _1950), dot(_2068, _1950));\n        vec2 _2164 = vec2(dot(_2061, _1953), dot(_2068, _1953));\n        int param_8 = _2028 + 5;\n        vec4 _2169 = fa_light_texel(param_8);\n        int param_9 = _2028 + 3;\n        vec4 _2174 = fa_light_texel(param_9);\n        int param_10 = _2028 + 4;\n        vec4 _2179 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2169.xyz;\n        bool _2189 = _2174.z > _2174.x;\n        if (_2189)\n        {\n            vec4 param_11 = _2174;\n            vec2 param_12 = _2144;\n            vec2 param_13 = _1978;\n            vec2 param_14 = _2154;\n            vec2 param_15 = _2164;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_1988 > 0.5) && (_1988 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2215 = fa_dc_to_linear(param_16);\n                vec4 _10637 = tx;\n                _10637.x = _2215.x;\n                _10637.y = _2215.y;\n                _10637.z = _2215.z;\n                tx = _10637;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2136 * tex_a) * _2169.w, 0.0, 1.0)));\n        if (_2179.z > _2179.x)\n        {\n            vec4 param_17 = _2179;\n            vec2 param_18 = _2144;\n            vec2 param_19 = _1978;\n            vec2 param_20 = _2154;\n            vec2 param_21 = _2164;\n            vec4 _2259 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_1988 > 1.5)\n            {\n                vec3 param_22 = _2259.xyz;\n                vec3 _2269 = fa_dc_to_srgb(param_22);\n                _2263 = _2269;\n            }\n            else\n            {\n                _2263 = _2259.xyz;\n            }\n            vec3 _2278 = (_2263 * 2.0) - vec3(1.0);\n            vec2 _2283 = _2278.xy * _2033.y;\n            vec3 _2305 = (normalize(_2061) * _2283.x) + (normalize(_2068) * _2283.y);\n            vec3 _2308 = normalize(normal);\n            normal = normalize(mix(_2308, normalize((_2308 * max(_2278.z, 0.0500000007450580596923828125)) + (_2305 - (_2308 * dot(_2308, _2305)))), vec3(clamp(_2136 * (_2189 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _8314 = ix < org.x;\n    bool _8323;\n    if (!_8314)\n    {\n        _8323 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _8323 = _8314;\n    }\n    bool _8331;\n    if (!_8323)\n    {\n        _8331 = iz < org.y;\n    }\n    else\n    {\n        _8331 = _8323;\n    }\n    bool _8340;\n    if (!_8331)\n    {\n        _8340 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _8340 = _8331;\n    }\n    if (_8340)\n    {\n        return 0.0;\n    }\n    int _8350 = ((ix & 31) * 32) + (iz & 31);\n    int _8355 = base + (_8350 >> 2);\n    vec4 _8366 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_8355 & 1023, _8355 >> 10), 0);\n    int _8369 = _8350 & 3;\n    float _8373;\n    if (_8369 == 0)\n    {\n        _8373 = _8366.x;\n    }\n    else\n    {\n        float _8381;\n        if (_8369 == 1)\n        {\n            _8381 = _8366.y;\n        }\n        else\n        {\n            float _8389;\n            if (_8369 == 2)\n            {\n                _8389 = _8366.z;\n            }\n            else\n            {\n                _8389 = _8366.w;\n            }\n            _8381 = _8389;\n        }\n        _8373 = _8381;\n    }\n    return float(y < (_8373 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _8419 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _8424 = _8419.xz - vec2(0.5);\n    vec2 _8427 = floor(_8424);\n    vec2 _8431 = _8424 - _8427;\n    int _8435 = int(_8427.x);\n    int _8439 = int(_8427.y);\n    int _8443 = int(fa_mesh_fs_params[62].x);\n    ivec2 _8451 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _8435;\n    int param_1 = _8439;\n    float _8459 = _8419.y;\n    float param_2 = _8459;\n    int param_3 = _8443;\n    ivec2 param_4 = _8451;\n    int _8467 = _8435 + 1;\n    int param_5 = _8467;\n    int param_6 = _8439;\n    float param_7 = _8459;\n    int param_8 = _8443;\n    ivec2 param_9 = _8451;\n    int _8481 = _8439 + 1;\n    int param_10 = _8435;\n    int param_11 = _8481;\n    float param_12 = _8459;\n    int param_13 = _8443;\n    ivec2 param_14 = _8451;\n    int param_15 = _8467;\n    int param_16 = _8481;\n    float param_17 = _8459;\n    int param_18 = _8443;\n    ivec2 param_19 = _8451;\n    float _8511 = _8431.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _8511), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _8511), _8431.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _8101 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _8111 = _8101 + vec3(dot(_8101, _8101.yzx + vec3(33.3300018310546875)));\n    return fract((_8111.x + _8111.y) * _8111.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _8125 = floor(p);\n    vec2 _8128 = fract(p);\n    vec2 _8136 = (_8128 * _8128) * (vec2(3.0) - (_8128 * 2.0));\n    vec2 _8141 = mod(_8125, vec2(period));\n    vec2 _8148 = mod(_8125 + vec2(1.0), vec2(period));\n    vec2 param = _8141;\n    vec2 param_1 = vec2(_8148.x, _8141.y);\n    float _8160 = _8136.x;\n    vec2 param_2 = vec2(_8141.x, _8148.y);\n    vec2 param_3 = _8148;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _8160), mix(fa_hash21(param_2), fa_hash21(param_3), _8160), _8136.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _8203 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_8203 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _8211 = xz * 3.0;\n    vec2 _8217 = mod(floor(_8211), vec2(3840.0));\n    vec2 param = _8217 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _8235 = fract(_8211) - vec2(0.5);\n    vec2 param_1 = _8217 + vec2(3.0);\n    vec2 param_2 = _8217 + vec2(29.0);\n    vec2 _8253 = _8235 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _8217 + vec2(17.0);\n    float _8265 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _8268 = length(_8253);\n    float _8273 = _8268 - (_8265 * 0.3499999940395355224609375);\n    return (_8253 / vec2(max(_8268, 9.9999997473787516355514526367188e-05))) * ((sin(_8273 * 70.0) * (((1.0 - _8265) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_8273)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_8235.x), abs(_8235.y))))) * _8203);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _8527 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _8527;\n    float _8531 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _8531;\n    float _8535 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _8535;\n    if (((_8527 <= 0.0) && (_8531 <= 0.0)) && (_8535 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _8553 = 1.0 - fa_shelter(param);\n    float _8555 = wet;\n    float _8556 = _8555 * _8553;\n    wet = _8556;\n    float _8558 = snow;\n    float _8559 = _8558 * _8553;\n    snow = _8559;\n    float _8561 = pud;\n    float _8562 = _8561 * _8553;\n    pud = _8562;\n    if (((_8556 <= 0.0) && (_8559 <= 0.0)) && (_8562 <= 0.0))\n    {\n        return;\n    }\n    vec3 _8577 = s.normal;\n    float _8581 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_8577).y);\n    float _8584 = s.metallic;\n    float _8586 = 1.0 - clamp(_8584, 0.0, 1.0);\n    float _8590 = 1.0 - _8581;\n    float _8591 = wet * _8590;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _8591) * _8586));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _8591);\n    float _8614 = (0.300000011920928955078125 * _8591) * _8586;\n    if (_8614 > s.clearcoat)\n    {\n        s.clearcoat = _8614;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _8627;\n    if (pud > 0.0)\n    {\n        _8627 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _8627 = 0.0;\n    }\n    if (_8627 > 0.0)\n    {\n        vec2 _8645 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _8645 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_8645 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _8679 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _8627) * _8590;\n        if (_8679 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_8679));\n            float _8694 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_8694 > 0.0)\n            {\n                vec2 param_5 = _8645;\n                float param_6 = _8694;\n                float param_7 = fa_footprint;\n                vec2 _8706 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_8706.x, 0.0, _8706.y) * _8679);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _8679));\n            s.metallic *= (1.0 - _8679);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _8679);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _8679);\n            s.clearcoat = max(s.clearcoat, _8679);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_8581 * 0.949999988079071044921875));\n    s.metallic *= _8590;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _8581);\n    s.clearcoat *= _8590;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _5461 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _5461;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6113 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6118 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6113 > 0.0005000000237487256526947021484375)\n    {\n        if (_6118)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6113;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6113;\n        }\n    }\n    bool _6168 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6168)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6199 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6199)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6118 || _6168) || _6199)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _5481 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _5484 = _5481.x;\n    float _5486 = _5481.z;\n    vec2 e = vec2(_5484, _5486);\n    if (_5481.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_5486)) * ((_5484 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_5484)) * ((_5486 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _8795 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _8800 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _8805 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _8810 = fa_light_texel(param_3);\n    bool _8813 = _8810.z < 0.5;\n    bool _8821;\n    if (!_8813)\n    {\n        _8821 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _8821 = _8813;\n    }\n    if (_8821)\n    {\n        return vec3(0.0);\n    }\n    float _8828 = max(_8795.w, 9.9999997473787516355514526367188e-05);\n    vec3 _8831 = _8800.xyz;\n    vec3 _8835 = _8795.xyz;\n    vec3 _8839 = (fa_world_pos - _8835) / vec3(_8828);\n    vec3 _8848 = min(_8839 + vec3(0.5), (_8831 - vec3(0.5)) - _8839);\n    float _8857 = min(_8848.x, min(_8848.y, _8848.z));\n    if (!(_8857 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8872 = _8831 - vec3(1.0);\n    vec3 _8873 = clamp(_8839, vec3(0.0), _8872);\n    vec3 _8881 = min(floor(_8873), max(_8831 - vec3(2.0), vec3(0.0)));\n    vec3 _8885 = _8873 - _8881;\n    vec3 _8896 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _8828));\n    int _8901 = int(_8805.y + 0.5);\n    float _8906 = 0.3257350027561187744140625 * n.y;\n    float _8910 = 0.3257350027561187744140625 * n.z;\n    float _8914 = 0.3257350027561187744140625 * n.x;\n    float _8921 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _8928 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _8937 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _8944 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _8957 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _8964 = 8 + int(_8810.w);\n    float _8991;\n    float _9004;\n    float _9018;\n    for (int k = 0; k < _8964; k++)\n    {\n        float _8977 = float(k & 1);\n        float _8981 = float((k >> 1) & 1);\n        float _8985 = float((k >> 2) & 1);\n        if (_8977 > 0.5)\n        {\n            _8991 = _8885.x;\n        }\n        else\n        {\n            _8991 = 1.0 - _8885.x;\n        }\n        if (_8981 > 0.5)\n        {\n            _9004 = _8885.y;\n        }\n        else\n        {\n            _9004 = 1.0 - _8885.y;\n        }\n        if (_8985 > 0.5)\n        {\n            _9018 = _8885.z;\n        }\n        else\n        {\n            _9018 = 1.0 - _8885.z;\n        }\n        float _9028 = (_8991 * _9004) * _9018;\n        if (!(_9028 > 0.0))\n        {\n            continue;\n        }\n        vec3 _9041 = min(_8881 + vec3(_8977, _8981, _8985), _8872);\n        int _9061 = int(((_8805.x + _9041.x) + (_8800.x * (_9041.y + (_8800.y * _9041.z)))) + 0.5);\n        vec2 _9075 = vec2(float(_9061 % _8901) * 10.0, 1024.0 + (float(_9061 / _8901) * 11.0));\n        vec2 param_4 = _9075 + vec2(9.5, 10.5);\n        vec4 _9083 = fa_gi_fetch(param_4);\n        bool _9086 = _9083.y < 0.5;\n        bool _9095;\n        if (!_9086)\n        {\n            _9095 = _9083.x > _8810.y;\n        }\n        else\n        {\n            _9095 = _9086;\n        }\n        if (_9095)\n        {\n            continue;\n        }\n        vec3 _9107 = _8896 - (_8835 + (_9041 * _8828));\n        float _9110 = length(_9107);\n        vec3 _9116 = _9107 / vec3(max(_9110, 9.9999997473787516355514526367188e-05));\n        float _9126 = max(9.9999997473787516355514526367188e-05, (dot(-_9116, n) + 1.0) * 0.5);\n        float w = _9028 * (_9126 * _9126);\n        vec3 param_5 = _9116;\n        vec2 param_6 = (_9075 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _9145 = fa_gi_fetch(param_6);\n        float _9152 = _9110 / max(_8805.z, 9.9999997473787516355514526367188e-05);\n        float _9155 = _9145.x;\n        if (_9152 > _9155)\n        {\n            float _9168 = max(_9145.y - (_9155 * _9155), 0.0);\n            float _9173 = _9152 - _9155;\n            float _9182 = _9168 / max(_9168 + (_9173 * _9173), 9.9999999600419720025001879548654e-13);\n            w *= ((_9182 * _9182) * _9182);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _9075 + vec2(0.5, 10.5);\n        vec2 param_8 = _9075 + vec2(1.5, 10.5);\n        vec2 param_9 = _9075 + vec2(2.5, 10.5);\n        vec2 param_10 = _9075 + vec2(3.5, 10.5);\n        vec2 param_11 = _9075 + vec2(4.5, 10.5);\n        vec2 param_12 = _9075 + vec2(5.5, 10.5);\n        vec2 param_13 = _9075 + vec2(6.5, 10.5);\n        vec2 param_14 = _9075 + vec2(7.5, 10.5);\n        vec2 param_15 = _9075 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _8906)) + (fa_gi_fetch(param_9).xyz * _8910)) + (fa_gi_fetch(param_10).xyz * _8914)) + (fa_gi_fetch(param_11).xyz * _8921)) + (fa_gi_fetch(param_12).xyz * _8928)) + (fa_gi_fetch(param_13).xyz * _8937)) + (fa_gi_fetch(param_14).xyz * _8944)) + (fa_gi_fetch(param_15).xyz * _8957)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_8857 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _9307;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _9307 = _8810.x;\n    }\n    else\n    {\n        _9307 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_8805.w * _9307);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _9328 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9336;\n    if (_9328)\n    {\n        _9336 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9336 = _9328;\n    }\n    vec4 _9337;\n    if (_9336)\n    {\n        _9337 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9337 = fa_mesh_fs_params[0];\n    }\n    vec3 _9349 = normalize(_9337.xyz - fa_world_pos);\n    int _9354 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _9359 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _9359) && (k < 8); k++)\n    {\n        int param = _9354 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _9349;\n        vec3 _9384 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _9389 = param_3 * left;\n        acc += (_9384 * _9389);\n        left -= _9389;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _9418 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _9418;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _9459 = vec4(fa_world_pos, 1.0);\n        vec2 _9478 = vec2(dot(fa_mesh_fs_params[26], _9459), dot(fa_mesh_fs_params[27], _9459)) / vec2(max(dot(fa_mesh_fs_params[28], _9459), 9.9999997473787516355514526367188e-05));\n        float _9487;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9487 = (_9478.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9487 = 0.5 - (_9478.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_9478.x * 0.5) + 0.5, _9487) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6301 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6309 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6312 = int(_6301);\n    int _6315 = int(_6309);\n    float _6325 = _6309 - float(_6315);\n    int _6380 = (_6312 * 9) + _6315;\n    int _6400 = ((_6312 + 1) * 9) + _6315;\n    return mix(mix(_6376[_6380], _6376[_6380 + 1], _6325), mix(_6376[_6400], _6376[_6400 + 1], _6325), _6301 - float(_6312));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _10360 = false;\n    float _10361 = 1.0;\n    float _10362 = 1.0;\n    float _10363 = 1.0;\n    float _10364 = 0.0;\n    float _10365 = 0.0;\n    float _10366 = 0.0;\n    float _10367 = 0.0;\n    float _10369 = 1.0;\n    bool _10370 = false;\n    vec3 _10371 = vec3(0.0);\n    float _10372 = 1.0;\n    float _10373 = 1.0;\n    float _10374 = 1.0;\n    float _10375 = 0.0;\n    float _10376 = 0.0;\n    vec3 _10377 = vec3(1.0, 0.0, 0.0);\n    vec3 _10378 = vec3(0.0, 0.0, 1.0);\n    float _10379 = 1.0;\n    float _10380 = 1.0;\n    bool _10381 = false;\n    float _10382 = 0.0;\n    vec3 _10383 = vec3(1.0, 0.0, 0.0);\n    float _10384 = 0.0;\n    float _10385 = 0.0;\n    vec3 _10386 = vec3(1.0);\n    float _10387 = 0.0;\n    float _6459 = clamp(s.specular, 0.0, 1.0);\n    float _6463 = clamp(s.ior, 1.0, 3.0);\n    bool _6468 = (_6459 != 1.0) || (_6463 != 1.5);\n    bool _6476;\n    if (!_6468)\n    {\n        _6476 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _6476 = _6468;\n    }\n    if (_6476)\n    {\n        float _6484 = (_6463 - 1.0) / (_6463 + 1.0);\n        f0 = mix(min(vec3(_6484 * _6484) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _6459, s.albedo, vec3(metallic));\n        _10361 = mix(_6459, 1.0, metallic);\n        _10360 = true;\n    }\n    float _6511 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_6511 > 0.0)\n    {\n        float _6519 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _10364 = _6511;\n        _10365 = _6519;\n        float _6526 = _6519 * _6519;\n        _10366 = _6526;\n        _10367 = _6526 * _6526;\n        float _6538 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _10369 = _6538;\n        _10362 = 1.0 - (_6511 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _6538, 0.0, 1.0), 5.0))));\n        _10360 = true;\n    }\n    vec3 _6557 = max(s.sheen_color, vec3(0.0));\n    float _6566 = max(_6557.x, max(_6557.y, _6557.z));\n    if (_6566 > 0.0)\n    {\n        float _6574 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _10370 = true;\n        _10371 = _6557;\n        _10372 = _6574;\n        _10373 = _6574 * _6574;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6574;\n        float _6591 = fa_sheen_albedo(param, param_1);\n        _10375 = _6591;\n        _10374 = 1.0 - min(_6566 * _6591, 1.0);\n        _10360 = true;\n    }\n    _10363 = _10362 * _10374;\n    float _6610 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6610 != 0.0)\n    {\n        vec3 _6625 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6625;\n        if (dot(_6625, _6625) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6637 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6637.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6637.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6637.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6641 = t;\n        vec3 _6642 = normalize(_6641);\n        t = _6642;\n        vec3 _6667 = normalize((_6642 * cos(s.anisotropy_rotation)) + ((cross(n, _6642) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _10377 = _6667;\n        _10378 = cross(n, _6667);\n        float _6677 = roughness * roughness;\n        float _6683 = mix(_6677, 1.0, _6610 * _6610);\n        bool _6685 = _6610 > 0.0;\n        _10379 = _6685 ? _6683 : _6677;\n        _10380 = _6685 ? _6677 : _6683;\n        _10376 = _6610;\n        _10360 = true;\n    }\n    float _6702 = clamp(s.hair, 0.0, 1.0);\n    if (_6702 > 0.0)\n    {\n        vec3 _6717 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6717;\n        if (dot(_6717, _6717) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6728 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6728.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6728.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6728.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6732 = t_1;\n        vec3 _6733 = normalize(_6732);\n        t_1 = _6733;\n        vec3 _6742 = cross(n, _6733) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _10383 = normalize((t_1 * s.hair_flow.x) + (_6742 * s.hair_flow.y));\n        }\n        else\n        {\n            _10383 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6742 * sin(s.anisotropy_rotation)));\n        }\n        _10381 = true;\n        _10382 = _6702;\n        _10384 = clamp(s.hair_shift, -1.0, 1.0);\n        _10385 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _10386 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _10387 = clamp(s.hair_wrap, 0.0, 1.0) * _6702;\n        _10360 = true;\n    }\n    return FaLayers(_10360, _10361, _10362, _10363, _10364, _10365, _10366, _10367, i.world_normal, _10369, _10370, _10371, _10372, _10373, _10374, _10375, _10376, _10377, _10378, _10379, _10380, _10381, _10382, _10383, _10384, _10385, _10386, _10387);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6265 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6268 = _6265.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6268 * _6268, exp2((-9.27999973297119140625) * ndv)) * _6268) + _6265.y)) + _6265.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5700 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5707 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5714 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5720 = dot(bx.xyz, d);\n    float _5724 = dot(by.xyz, d);\n    float _5728 = dot(bz.xyz, d);\n    float _5734;\n    if (_5720 > 9.9999999747524270787835121154785e-07)\n    {\n        _5734 = (1.0 - _5700) / _5720;\n    }\n    else\n    {\n        float _5748;\n        if (_5720 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5748 = ((-1.0) - _5700) / _5720;\n        }\n        else\n        {\n            _5748 = 1000000015047466219876688855040.0;\n        }\n        _5734 = _5748;\n    }\n    float tx = _5734;\n    float _5765;\n    if (_5724 > 9.9999999747524270787835121154785e-07)\n    {\n        _5765 = (1.0 - _5707) / _5724;\n    }\n    else\n    {\n        float _5778;\n        if (_5724 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5778 = ((-1.0) - _5707) / _5724;\n        }\n        else\n        {\n            _5778 = 1000000015047466219876688855040.0;\n        }\n        _5765 = _5778;\n    }\n    float ty = _5765;\n    float _5794;\n    if (_5728 > 9.9999999747524270787835121154785e-07)\n    {\n        _5794 = (1.0 - _5714) / _5728;\n    }\n    else\n    {\n        float _5807;\n        if (_5728 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5807 = ((-1.0) - _5714) / _5728;\n        }\n        else\n        {\n            _5807 = 1000000015047466219876688855040.0;\n        }\n        _5794 = _5807;\n    }\n    float _5819 = tx;\n    float _5822 = (_5819 > 0.0) ? _5819 : 1000000015047466219876688855040.0;\n    tx = _5822;\n    float _5823 = ty;\n    float _5826 = (_5823 > 0.0) ? _5823 : 1000000015047466219876688855040.0;\n    ty = _5826;\n    float _5836 = min(_5822, min(_5826, (_5794 > 0.0) ? _5794 : 1000000015047466219876688855040.0));\n    if (_5836 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5852 = (fa_world_pos + (d * _5836)) - posw.xyz;\n    vec3 _5857;\n    if (dot(_5852, _5852) > 1.0000000133514319600180897396058e-10)\n    {\n        _5857 = normalize(_5852);\n    }\n    else\n    {\n        _5857 = d;\n    }\n    return _5857;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _5533;\n    if (lv == 0)\n    {\n        _5533 = 0.0;\n    }\n    else\n    {\n        _5533 = res + 2.0;\n    }\n    float _5543;\n    if (lv == 0)\n    {\n        _5543 = 0.0;\n    }\n    else\n    {\n        _5543 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_5533, _5543)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5589;\n    if (res > 64.5)\n    {\n        _5589 = 5.0;\n    }\n    else\n    {\n        _5589 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5604 = clamp(rough, 0.0, 1.0) * (_5589 - 1.0);\n    int _5611 = int(min(floor(_5604), _5589 - 2.0));\n    float _5616 = _5604 - float(_5611);\n    vec3 param = d;\n    vec2 _5620 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5611;\n    vec2 param_4 = _5620;\n    vec3 _5630 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5616 < 0.00200000009499490261077880859375)\n    {\n        return _5630;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5611 + 1;\n    vec2 param_8 = _5620;\n    return mix(_5630, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5616));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5883 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5887 = _5883 > 0.0005000000237487256526947021484375;\n    bool _5893;\n    if (_5887)\n    {\n        _5893 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5893 = _5887;\n    }\n    if (_5893)\n    {\n        float _5899 = rough * rough;\n        float _5928 = 0.60000002384185791015625 * _5899;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5899)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5928, 0.0500000007450580596923828125 + _5928, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5899 * 0.60000002384185791015625)) * _5883;\n    }\n    vec4 _5992;\n    vec4 _6013;\n    vec4 _6027;\n    vec4 _6041;\n    vec4 _6055;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5883;\n        bool _5982;\n        if (_5887)\n        {\n            _5982 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5982 = _5887;\n        }\n        bool run = _5982;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5992 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5992 = fa_mesh_fs_params[47];\n            }\n            origin = _5992.xy;\n            res = _5992.z;\n            wgt = _5992.w;\n            run = _5992.w > 0.0;\n            if (t == 1)\n            {\n                _6013 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6013 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6027 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6027 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6041 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6041 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6055 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6055 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6013;\n                vec4 param_2 = _6027;\n                vec4 param_3 = _6041;\n                vec4 param_4 = _6055;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6821 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6821, _6821) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6821), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6849;\n            if (L.aniso >= 0.0)\n            {\n                _6849 = L.b;\n            }\n            else\n            {\n                _6849 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6849, v), _6849), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6880 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6880.x) + (vec3(L.f90) * _6880.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6950 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6950.x) + _6950.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec3 fa_sky_light(SurfaceInput i, Surface s)\n{\n    float _7001 = clamp(s.metallic, 0.0, 1.0);\n    float _7005 = clamp(s.roughness, 0.0500000007450580596923828125, 1.0);\n    vec3 _7016 = normalize(s.normal);\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    vec3 param_2 = _7016;\n    vec3 param_3 = i.view_dir;\n    float param_4 = _7001;\n    float param_5 = _7005;\n    vec3 param_6 = mix(vec3(0.039999999105930328369140625), s.albedo, vec3(_7001));\n    FaLayers _7033 = fa_layers_setup(param, param_1, param_2, param_3, param_4, param_5, param_6);\n    FaLayers param_7 = _7033;\n    vec3 param_8 = _7016;\n    vec3 param_9 = i.view_dir;\n    vec3 param_10 = param_6;\n    float param_11 = _7005;\n    float param_12 = s.occlusion;\n    return fa_layers_ibl(param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\nvec3 ambient(SurfaceInput i, Surface s, vec3 ambientColor)\n{\n    SurfaceInput param = i;\n    Surface param_1 = s;\n    return fa_sky_light(param, param_1);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_reaches(int li)\n{\n    if (fa_mesh_fs_params[53].y < 0.5)\n    {\n        return true;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return (int(fa_light_texel(param_1).y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) != 0;\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    int param = li;\n    if (!fa_light_reaches(param))\n    {\n        return 0.0;\n    }\n    float _7334;\n    if (fa_lm.z > 0.5)\n    {\n        _7334 = 0.0;\n    }\n    else\n    {\n        _7334 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7344 = _7334 < 1.0;\n    bool _7350;\n    if (_7344)\n    {\n        int param_1 = li;\n        _7350 = fa_light_baked(param_1);\n    }\n    else\n    {\n        _7350 = _7344;\n    }\n    return _7350 ? _7334 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _889 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _902 = (c - (ru * hx)) - p;\n        vec3 _908 = ru * (2.0 * hx);\n        float _914 = max(dot(_908, _908), 9.9999999392252902907785028219223e-09);\n        float _918 = dot(_902, _908);\n        float t = clamp((-_918) / _914, 0.0, 1.0);\n        if (_889)\n        {\n            float _933 = dot(r, _908);\n            float _939 = _914 - (_933 * _933);\n            if (abs(_939) > (9.9999997473787516355514526367188e-06 * _914))\n            {\n                t = clamp(((dot(r, _902) * _933) - _918) / _939, 0.0, 1.0);\n            }\n        }\n        return (p + _902) + (_908 * t);\n    }\n    vec3 q = p;\n    float _971 = dot(r, axis);\n    bool _979;\n    if (_889)\n    {\n        _979 = abs(_971) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _979 = _889;\n    }\n    if (_979)\n    {\n        float _989 = dot(c - p, axis) / _971;\n        if (_989 > 0.0)\n        {\n            q = p + (r * _989);\n        }\n    }\n    vec3 _1002 = q - c;\n    vec2 xy = vec2(dot(_1002, ru), dot(_1002, uu));\n    if (shape > 0.5)\n    {\n        float _1017 = length(xy);\n        if (_1017 > hx)\n        {\n            xy *= (hx / _1017);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _809 = dot(d, right);\n    float _813 = dot(d, up);\n    float _824;\n    if (((_809 * _809) + (_813 * _813)) > 1.0000000133514319600180897396058e-10)\n    {\n        _824 = atan(_813, _809) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _824 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_824 - floor(_824)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _559 = abs(d);\n    float _561 = _559.x;\n    float _563 = _559.y;\n    bool _564 = _561 >= _563;\n    bool _572;\n    if (_564)\n    {\n        _572 = _561 >= _559.z;\n    }\n    else\n    {\n        _572 = _564;\n    }\n    int _573;\n    if (_572)\n    {\n        _573 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _587;\n        if (_563 >= _559.z)\n        {\n            _587 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _587 = (d.z > 0.0) ? 4 : 5;\n        }\n        _573 = _587;\n    }\n    return _573;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1055 = fa_light_base(param);\n    bool _1059 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1055;\n    vec4 _1063 = fa_light_texel(param_1);\n    int param_2 = _1055 + 1;\n    vec4 _1068 = fa_light_texel(param_2);\n    float _1071 = _1068.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1083 = _1059 && (_1071 > 2.5);\n    fa_light_is_area = _1083;\n    bool _1085 = _1071 < 0.5;\n    vec3 l;\n    if (_1085)\n    {\n        l = normalize(_1063.xyz);\n        if (_1059)\n        {\n            int param_3 = _1055 + 6;\n            vec4 _1099 = fa_light_texel(param_3);\n            if (_1099.z > 0.5)\n            {\n                int param_4 = _1055 + 4;\n                vec4 _1109 = fa_light_texel(param_4);\n                int param_5 = _1055 + 5;\n                vec4 _1114 = fa_light_texel(param_5);\n                vec2 param_6 = _1099.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1109.xyz) * _1109.w, (-dot(world_pos, _1114.xyz)) * _1114.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1144 = _1063.xyz;\n        vec3 _1146 = _1144 - world_pos;\n        vec3 to_light = _1146;\n        float _1149 = length(_1146);\n        float reach = _1149;\n        bool front = true;\n        if (_1083)\n        {\n            int param_8 = _1055 + 7;\n            reach = max(_1149 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1055 + 4;\n            vec4 _1172 = fa_light_texel(param_9);\n            int param_10 = _1055 + 5;\n            vec4 _1177 = fa_light_texel(param_10);\n            int param_11 = _1055 + 6;\n            vec4 _1182 = fa_light_texel(param_11);\n            float _1183 = _1182.w;\n            int param_12 = _1055 + 2;\n            vec3 _1190 = normalize(fa_light_texel(param_12).xyz);\n            bool _1192 = _1183 > 1.5;\n            bool _1200;\n            if (!_1192)\n            {\n                _1200 = dot(_1190, to_light) < 0.0;\n            }\n            else\n            {\n                _1200 = _1192;\n            }\n            front = _1200;\n            vec3 r = vec3(0.0);\n            bool _1207 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1218;\n            if (_1207)\n            {\n                _1218 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1218 = _1207;\n            }\n            vec4 _1219;\n            if (_1218)\n            {\n                _1219 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1219 = fa_mesh_fs_params[0];\n            }\n            vec3 _1232 = _1219.xyz - world_pos;\n            bool _1236 = dot(n, n) > 0.5;\n            bool _1244;\n            if (_1236)\n            {\n                _1244 = dot(_1232, _1232) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1244 = _1236;\n            }\n            if (_1244)\n            {\n                r = reflect(-normalize(_1232), normalize(n));\n            }\n            vec3 param_13 = _1144;\n            vec3 param_14 = _1190;\n            vec3 param_15 = _1172.xyz;\n            vec3 param_16 = _1177.xyz;\n            float param_17 = _1172.w;\n            float param_18 = _1177.w;\n            float param_19 = _1183;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1280 = length(to_light);\n        dist = _1280;\n        l = to_light / vec3(max(_1280, 9.9999997473787516355514526367188e-05));\n        float _1294 = reach / max(_1063.w, 0.001000000047497451305389404296875);\n        float _1300 = clamp(1.0 - (_1294 * _1294), 0.0, 1.0);\n        float _1302;\n        if (front)\n        {\n            _1302 = _1300 * _1300;\n        }\n        else\n        {\n            _1302 = 0.0;\n        }\n        atten = _1302;\n        bool _1313 = _1071 < 2.5;\n        if ((_1071 > 1.5) && _1313)\n        {\n            int param_22 = _1055 + 2;\n            vec4 _1321 = fa_light_texel(param_22);\n            float _1331 = _1321.w;\n            int param_23 = _1055 + 3;\n            vec4 _1336 = fa_light_texel(param_23);\n            float _1337 = _1336.x;\n            float cos_inner = _1337;\n            if (_1337 > 1.5)\n            {\n                cos_inner = mix(_1331, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1331, cos_inner, dot(-l, normalize(_1321.xyz)));\n        }\n        if (_1059 && (_1071 < 1.5))\n        {\n            int param_24 = _1055 + 6;\n            vec4 _1361 = fa_light_texel(param_24);\n            if (_1361.z > 0.5)\n            {\n                vec3 _1369 = -to_light;\n                int param_25 = _1055 + 4;\n                int param_26 = _1055 + 5;\n                vec3 _1383 = fa_light_texel(param_25).xyz;\n                vec3 _1387 = fa_light_texel(param_26).xyz;\n                vec3 _1396 = vec3(dot(_1369, _1383), dot(_1369, _1387), dot(_1369, cross(_1383, _1387)));\n                vec3 param_27 = _1396;\n                int _1400 = fa_cube_face(param_27);\n                int param_28 = _1400;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1427 = vec2(dot(_1396, cross(param_29, param_30)), dot(_1396, param_30)) / vec2(max(dot(_1396, param_29), 9.9999997473787516355514526367188e-05));\n                int _1431 = _1400 / 3;\n                vec2 param_31 = _1361.xy + (vec2(float(_1400 - (_1431 * 3)), float(_1431)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1427.x), 0.5 - (0.5 * _1427.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1055 + 7;\n            vec4 _1461 = fa_light_texel(param_33);\n            if (_1461.z > 0.5)\n            {\n                int param_34 = _1055 + 2;\n                int param_35 = _1055 + 4;\n                int param_36 = _1055 + 5;\n                vec2 param_37 = _1461.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1059 && _1313)\n            {\n                int param_42 = _1055 + 6;\n                vec4 _1508 = fa_light_texel(param_42);\n                int param_43 = _1055 + 7;\n                vec4 _1513 = fa_light_texel(param_43);\n                bool _1516 = _1508.z > 0.5;\n                bool _1523;\n                if (!_1516)\n                {\n                    _1523 = _1513.z > 0.5;\n                }\n                else\n                {\n                    _1523 = _1516;\n                }\n                if (_1523)\n                {\n                    int param_44 = _1055 + 2;\n                    vec4 _1530 = fa_light_texel(param_44);\n                    vec3 _1534 = normalize(_1530.xyz);\n                    int param_45 = _1055 + 4;\n                    vec4 _1539 = fa_light_texel(param_45);\n                    int param_46 = _1055 + 5;\n                    vec4 _1544 = fa_light_texel(param_46);\n                    if (_1516)\n                    {\n                        vec3 _1552 = -to_light;\n                        float _1559 = _1530.w;\n                        float _1575 = 0.5 / max(dot(_1552, _1534) * (sqrt(max(1.0 - (_1559 * _1559), 0.0)) / max(_1559, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1508.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1552, _1539.xyz) * _1575), 0.5 - (dot(_1552, _1544.xyz) * _1575));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1513.z > 0.5)\n                    {\n                        vec2 param_49 = _1513.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1534;\n                        vec3 param_52 = _1539.xyz;\n                        vec3 param_53 = _1544.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _10348 = _1068.xyz * atten;\n    if (_1059)\n    {\n        _10348 *= fa_light_tint;\n    }\n    int _1643;\n    if (_1085)\n    {\n        _1643 = 0;\n    }\n    else\n    {\n        _1643 = ((_1071 > 1.5) && (_1071 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _10348, atten, 1.0, dist, _1643);\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _5004 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _5007 = _5004.w > 0.5;\n    bool _5017;\n    if (_5007)\n    {\n        _5017 = abs(d - _5004.x) <= tol;\n    }\n    else\n    {\n        _5017 = _5007;\n    }\n    if (_5017)\n    {\n        best = min(best, mod(floor(_5004.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3234 = int(face.y + 0.5);\n    int _3245 = 32 >> _3234;\n    int _3248 = 32 >> ((want < _3234) ? _3234 : want);\n    int n = _3248;\n    vec2 _3260 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3272 = ivec2(clamp(floor(_3260 * float(_3248)), vec2(0.0), vec2(float(_3248 - 1))));\n    ivec2 page = _3272;\n    int _3290 = (((((_3245 * _3245) - (_3248 * _3248)) * 4) / 3) + (_3272.y * _3248)) + _3272.x;\n    int param = int(face.x + 0.5) + (_3290 >> 2);\n    vec4 _3300 = fa_light_texel(param);\n    int _3303 = _3290 & 3;\n    float _3307;\n    if (_3303 == 0)\n    {\n        _3307 = _3300.x;\n    }\n    else\n    {\n        float _3315;\n        if (_3303 == 1)\n        {\n            _3315 = _3300.y;\n        }\n        else\n        {\n            float _3323;\n            if (_3303 == 2)\n            {\n                _3323 = _3300.z;\n            }\n            else\n            {\n                _3323 = _3300.w;\n            }\n            _3315 = _3323;\n        }\n        _3307 = _3315;\n    }\n    if (_3307 < 0.5)\n    {\n        return -1;\n    }\n    int _3342 = int(_3307 + 0.5);\n    int _3346 = (_3342 >> 14) & 15;\n    int _3348 = 32 >> _3346;\n    n = _3348;\n    float _3351 = float(_3348);\n    page = ivec2(clamp(floor(_3260 * _3351), vec2(0.0), vec2(float(_3348 - 1))));\n    int _3363 = (_3342 & 16383) - 1;\n    int _3368 = int(fa_shadows[44].w + 0.5);\n    float _3379 = ((2.0 * face.z) * q.z) / (_3351 * 128.0);\n    float _3384;\n    if (biases.y > 0.0)\n    {\n        _3384 = biases.y;\n    }\n    else\n    {\n        _3384 = 1.5 * _3379;\n    }\n    vec3 _3398 = q + (dq * _3384);\n    float _3406 = _3398.z;\n    int _3426 = _3363 / _3368;\n    vec2 _3436 = vec2(float(_3363 - (_3426 * _3368)), float(_3426)) * 136.0;\n    uv = ((_3436 + vec2(4.0)) + clamp(((((_3398.xy / vec2((2.0 * face.z) * max(_3406, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3436 + vec2(0.5)) / fa_shadows[46].xy, (_3436 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3466;\n    if (biases.x > 0.0)\n    {\n        _3466 = biases.x;\n    }\n    else\n    {\n        _3466 = 1.5 * _3379;\n    }\n    z = vec4(_3406 - (_3466 * (1.0 + (0.5 * biases.z))), _3379, (_3379 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3342 >> 18);\n    return _3346;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2446 = fa_shadow_depth(param, param_1);\n    float _2450;\n    if (conv.x < 0.5)\n    {\n        _2450 = _2446;\n    }\n    else\n    {\n        _2450 = (conv.y * conv.z) / (conv.z - (_2446 * (conv.z - conv.y)));\n    }\n    return _2450;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2348;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2348 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2348 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2348, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2496 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2502 = vec2(cos(_2496), sin(_2496));\n    vec2 dir = _2502;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2511;\n        if (k < 0.0)\n        {\n            _2511 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2511 = k;\n        }\n        float _2534 = clamp((_2511 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2552 = sqrt((float(i) + 0.5) * 0.0625) * _2534;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2552));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2566 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2566 < (zr - (_2552 * plane)))\n            {\n                sum += _2566;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2594 = sum / cnt;\n        float _2604;\n        if (k < 0.0)\n        {\n            _2604 = (-k) / max(_2594, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2604 = k;\n        }\n        fa_shadow_want = ((max(zr - _2594, 0.0) * unit) * _2604) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2502;\n    }\n    float lit = 0.0;\n    int _2638 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2638; i_1++)\n    {\n        float _2657 = sqrt((float(i_1) + 0.5) / float(_2638)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2657));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2657 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2638);\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3500 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3507;\n    if (!_3500)\n    {\n        _3507 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3507 = _3500;\n    }\n    if (_3507)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3520 = fa_light_texel(param);\n    float _3521 = _3520.x;\n    if (_3521 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3530 = int(_3521 + 0.5);\n    int param_1 = _3530;\n    vec4 _3534 = fa_light_texel(param_1);\n    int param_2 = _3530 + 1;\n    vec4 _3539 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3542 = _3534.y;\n    if (_3542 > 0.0)\n    {\n        float _3559 = 1.0 - smoothstep(0.75 * _3542, _3542, length(world - fa_shadows[27].xyz));\n        fade = _3559;\n        if (_3559 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3567 = _3534.x;\n    bool _3568 = _3567 > 2.5;\n    int face = 0;\n    bool _3572 = _3567 > 3.5;\n    bool _3584;\n    if (!_3572)\n    {\n        bool _3577 = !_3568;\n        bool _3583;\n        if (_3577)\n        {\n            _3583 = _3567 > 1.5;\n        }\n        else\n        {\n            _3583 = _3577;\n        }\n        _3584 = _3583;\n    }\n    else\n    {\n        _3584 = _3572;\n    }\n    if (_3584)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3598 = clamp(dot(n, l), 0.0, 1.0);\n    float _3604 = sqrt(1.0 - (_3598 * _3598));\n    int _3609 = int(_3534.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3568)\n    {\n        int param_4 = _3530 + 2;\n        vec4 _3628 = fa_light_texel(param_4);\n        int param_5 = (_3530 + 3) + face;\n        vec4 _3635 = fa_light_texel(param_5);\n        if (_3635.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3646 = world - lpos;\n        vec3 axis;\n        if (_3572)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3646;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3604;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3530 + 4;\n            vec3 _3676 = fa_light_texel(param_12).xyz;\n            int param_13 = _3530 + 5;\n            vec3 _3682 = fa_light_texel(param_13).xyz;\n            int param_14 = _3530 + 6;\n            vec3 _3688 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3646, _3676), dot(_3646, _3682), dot(_3646, _3688));\n            vec3 _3708 = vec3(dot(n, _3676), dot(n, _3682), dot(n, _3688));\n            axis = _3708;\n            dq = _3708 * _3604;\n        }\n        planes = _3628.xy;\n        bool _3718 = q.z < _3628.x;\n        bool _3727;\n        if (!_3718)\n        {\n            _3727 = q.z > planes.y;\n        }\n        else\n        {\n            _3727 = _3718;\n        }\n        bool _3740;\n        if (!_3727)\n        {\n            _3740 = abs(q.x) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3740 = _3727;\n        }\n        bool _3753;\n        if (!_3740)\n        {\n            _3753 = abs(q.y) > (_3628.w * q.z);\n        }\n        else\n        {\n            _3753 = _3740;\n        }\n        if (_3753)\n        {\n            return 1.0;\n        }\n        float _3760 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3539.xy, min(sqrt(1.0 - (_3760 * _3760)) / max(abs(dot(n, _3646)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3635.xy, _3628.w, 0.0);\n        int _3833 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3628.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3539.z)), int(_3635.z + 0.5), 5);\n        own = _3833;\n        bool _3838 = (_3609 == 2) && (_3833 < 5);\n        wide = _3838;\n        tries = _3838 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _3847 = (_3530 + 2) + (face * 6);\n        int param_15 = _3847;\n        int param_16 = _3847 + 1;\n        int param_17 = _3847 + 3;\n        vec4 _3861 = fa_light_texel(param_17);\n        int param_18 = _3847 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _3847 + 5;\n        vec4 _3870 = fa_light_texel(param_19);\n        float _3882 = _3870.x * max(dot(_3861, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _3899 = clamp(dot(n, _3861.xyz), -1.0, 1.0);\n        float _3918 = min(sqrt(1.0 - (_3899 * _3899)) / max(abs(dot(n, world - lpos)) / max(dot(_3861, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _3921 = _3539.y;\n        float _3923;\n        if (_3921 > 0.0)\n        {\n            _3923 = _3921;\n        }\n        else\n        {\n            _3923 = 1.5 * _3882;\n        }\n        vec4 _3943 = vec4(world + (n * (_3923 * _3604)), 1.0);\n        float _3947 = dot(_3861, _3943);\n        if (_3947 < _3870.y)\n        {\n            return 1.0;\n        }\n        vec2 _3964 = vec2(dot(fa_light_texel(param_15), _3943), dot(fa_light_texel(param_16), _3943)) / vec2(_3947);\n        uv = _3964;\n        bool _3969 = _3964.x < rect.x;\n        bool _3978;\n        if (!_3969)\n        {\n            _3978 = uv.x > rect.z;\n        }\n        else\n        {\n            _3978 = _3969;\n        }\n        bool _3987;\n        if (!_3978)\n        {\n            _3987 = uv.y < rect.y;\n        }\n        else\n        {\n            _3987 = _3978;\n        }\n        bool _3996;\n        if (!_3987)\n        {\n            _3996 = uv.y > rect.w;\n        }\n        else\n        {\n            _3996 = _3987;\n        }\n        if (_3996)\n        {\n            return 1.0;\n        }\n        float _4002 = _3539.x;\n        float _4004;\n        if (_4002 > 0.0)\n        {\n            _4004 = _4002;\n        }\n        else\n        {\n            _4004 = 1.5 * _3882;\n        }\n        z = vec4(_3947 - (_4004 * (1.0 + (0.5 * _3918))), _3882, (_3882 * min(_3918, 3.0)) * 0.5, 0.0);\n        planes = _3870.yz;\n    }\n    float s = -1.0;\n    int _4044;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4076;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3568)\n        {\n            if (wide)\n            {\n                _4044 = min((own + 2), 5);\n            }\n            else\n            {\n                _4044 = own;\n            }\n            int param_20 = _4044;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4065 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4065;\n            if (_4065 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4076 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4076 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3609;\n        float param_37 = _3534.w;\n        float param_38 = _4076;\n        float _4119 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4119 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4119;\n        if (_3568)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4139;\n    if (s < 0.0)\n    {\n        _4139 = 1.0;\n    }\n    else\n    {\n        _4139 = mix(1.0, s, fade);\n    }\n    return _4139;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _5037 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5043;\n    if (_5037)\n    {\n        _5043 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5043 = _5037;\n    }\n    bool _5049;\n    if (_5043)\n    {\n        _5049 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5049 = _5043;\n    }\n    if (_5049)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5061 = fa_light_texel(param);\n        float _5062 = _5061.z;\n        if (_5062 > 0.5)\n        {\n            traced = true;\n            float _5075 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5081 = ((0.00200000009499490261077880859375 * _5075) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _5087 = vec4(world, 1.0);\n            float _5092 = dot(fa_mesh_fs_params[28], _5087);\n            if (_5092 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5109 = vec2(dot(fa_mesh_fs_params[26], _5087), dot(fa_mesh_fs_params[27], _5087)) / vec2(_5092);\n                float _5114 = (_5109.x * 0.5) + 0.5;\n                float _5118;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5118 = (_5109.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5118 = 0.5 - (_5109.y * 0.5);\n                }\n                bool _5134 = _5114 >= 0.0;\n                bool _5140;\n                if (_5134)\n                {\n                    _5140 = _5114 < 1.0;\n                }\n                else\n                {\n                    _5140 = _5134;\n                }\n                bool _5146;\n                if (_5140)\n                {\n                    _5146 = _5118 >= 0.0;\n                }\n                else\n                {\n                    _5146 = _5140;\n                }\n                bool _5152;\n                if (_5146)\n                {\n                    _5152 = _5118 < 1.0;\n                }\n                else\n                {\n                    _5152 = _5146;\n                }\n                if (_5152)\n                {\n                    ivec2 _5159 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5170 = clamp(ivec2(vec2(_5114, _5118) * fa_mesh_fs_params[24].zw), ivec2(0), _5159 - ivec2(1));\n                    float _5174;\n                    if (_5062 < 1.5)\n                    {\n                        _5174 = 1.0;\n                    }\n                    else\n                    {\n                        _5174 = (_5062 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5189 = texelFetch(fa_screen_tex_fa_shadow_smp, _5170, 0);\n                    bool _5192 = _5189.w > 0.5;\n                    bool _5202;\n                    if (_5192)\n                    {\n                        _5202 = abs(_5075 - _5189.x) <= _5081;\n                    }\n                    else\n                    {\n                        _5202 = _5192;\n                    }\n                    if (_5202)\n                    {\n                        best = mod(floor(_5189.z / _5174), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5170 + ivec2(-1);\n                        ivec2 param_2 = _5159;\n                        float param_3 = _5075;\n                        float param_4 = _5081;\n                        float param_5 = _5174;\n                        float param_6 = best;\n                        float _5227 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5227;\n                        ivec2 param_7 = _5170 + ivec2(0, -1);\n                        ivec2 param_8 = _5159;\n                        float param_9 = _5075;\n                        float param_10 = _5081;\n                        float param_11 = _5174;\n                        float param_12 = _5227;\n                        float _5242 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5242;\n                        ivec2 param_13 = _5170 + ivec2(1, -1);\n                        ivec2 param_14 = _5159;\n                        float param_15 = _5075;\n                        float param_16 = _5081;\n                        float param_17 = _5174;\n                        float param_18 = _5242;\n                        float _5257 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5257;\n                        ivec2 param_19 = _5170 + ivec2(-1, 0);\n                        ivec2 param_20 = _5159;\n                        float param_21 = _5075;\n                        float param_22 = _5081;\n                        float param_23 = _5174;\n                        float param_24 = _5257;\n                        float _5272 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5272;\n                        ivec2 param_25 = _5170 + ivec2(1, 0);\n                        ivec2 param_26 = _5159;\n                        float param_27 = _5075;\n                        float param_28 = _5081;\n                        float param_29 = _5174;\n                        float param_30 = _5272;\n                        float _5287 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5287;\n                        ivec2 param_31 = _5170 + ivec2(-1, 1);\n                        ivec2 param_32 = _5159;\n                        float param_33 = _5075;\n                        float param_34 = _5081;\n                        float param_35 = _5174;\n                        float param_36 = _5287;\n                        float _5302 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5302;\n                        ivec2 param_37 = _5170 + ivec2(0, 1);\n                        ivec2 param_38 = _5159;\n                        float param_39 = _5075;\n                        float param_40 = _5081;\n                        float param_41 = _5174;\n                        float param_42 = _5302;\n                        float _5317 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5317;\n                        ivec2 param_43 = _5170 + ivec2(1);\n                        ivec2 param_44 = _5159;\n                        float param_45 = _5075;\n                        float param_46 = _5081;\n                        float param_47 = _5174;\n                        float param_48 = _5317;\n                        float _5332 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5332;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5335 = !traced;\n    bool _5342;\n    if (!_5335)\n    {\n        _5342 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5342 = _5335;\n    }\n    if (_5342)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _5355 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _5355;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2387;\n    if (i == 0)\n    {\n        _2387 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2405;\n        if (i == 1)\n        {\n            _2405 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2413;\n            if (i == 2)\n            {\n                _2413 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2413 = fa_shadows[24].w;\n            }\n            _2405 = _2413;\n        }\n        _2387 = _2405;\n    }\n    return _2387;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2703 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2708 = clamp(dot(n, l), 0.0, 1.0);\n    float _2714 = sqrt(1.0 - (_2708 * _2708));\n    float _2722 = min(_2714 / max(_2708, 0.20000000298023223876953125), 4.0);\n    float _2727;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2727 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2727 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2752 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2727 * _2714)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2752.xy;\n    z = vec4(0.0);\n    float _2760 = _2752.x;\n    bool _2763 = _2760 < rect.x;\n    bool _2772;\n    if (!_2763)\n    {\n        _2772 = _2760 > rect.z;\n    }\n    else\n    {\n        _2772 = _2763;\n    }\n    bool _2781;\n    if (!_2772)\n    {\n        _2781 = _2752.y < rect.y;\n    }\n    else\n    {\n        _2781 = _2772;\n    }\n    bool _2790;\n    if (!_2781)\n    {\n        _2790 = _2752.y > rect.w;\n    }\n    else\n    {\n        _2790 = _2781;\n    }\n    bool _2797;\n    if (!_2790)\n    {\n        _2797 = _2752.z > 1.0;\n    }\n    else\n    {\n        _2797 = _2790;\n    }\n    if (_2797)\n    {\n        return false;\n    }\n    float _2806;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2806 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2806 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2752.z - ((_2806 * (1.0 + (0.5 * _2722))) / _2703), fa_shadows[ci * 1 + 20].x, _2703, ((fa_shadows[ci * 1 + 20].x * min(_2722, 3.0)) * 0.5) / _2703);\n    return true;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2856 = fa_vsm_texel(param);\n    int _2859 = entry & 3;\n    float _2862;\n    if (_2859 == 0)\n    {\n        _2862 = _2856.x;\n    }\n    else\n    {\n        float _2870;\n        if (_2859 == 1)\n        {\n            _2870 = _2856.y;\n        }\n        else\n        {\n            float _2878;\n            if (_2859 == 2)\n            {\n                _2878 = _2856.z;\n            }\n            else\n            {\n                _2878 = _2856.w;\n            }\n            _2870 = _2878;\n        }\n        _2862 = _2870;\n    }\n    return _2862;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2905 = 0.125 * exp2(float(level));\n    float _2911 = exp2(float(got - level));\n    float _2934 = _2905 * _2911;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2905)) + vec2(0.5))) / vec2(_2911)) * _2934), _2934, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _2953 = 0.125 * exp2(float(level));\n    vec2 _2962 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_2953));\n    float _2964 = _2962.x;\n    bool _2965 = _2964 < 0.0;\n    bool _2972;\n    if (!_2965)\n    {\n        _2972 = _2962.y < 0.0;\n    }\n    else\n    {\n        _2972 = _2965;\n    }\n    bool _2979;\n    if (!_2972)\n    {\n        _2979 = _2964 >= 64.0;\n    }\n    else\n    {\n        _2979 = _2972;\n    }\n    bool _2986;\n    if (!_2979)\n    {\n        _2986 = _2962.y >= 64.0;\n    }\n    else\n    {\n        _2986 = _2979;\n    }\n    if (_2986)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3002 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_2962)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3002.y * 64) + _3002.x;\n    float _3014 = fa_vsm_entry(param, param_1);\n    if (_3014 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3026 = (int(_3014 + 0.5) >> 14) & 15;\n    if (_3026 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3026;\n        vec2 param_4 = _2962;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3014);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_2962 * _2953), _2953, _3014);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3063 = int(found.w + 0.5);\n    int _3071 = (_3063 & 16383) - 1;\n    int _3077 = int(fa_shadows[44].w + 0.5);\n    float _3081 = found.z * 0.0078125;\n    float _3086;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3086 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3086 = found.z * 0.01171875;\n    }\n    float _3099 = _3086 * b.z;\n    int _3125 = _3071 / _3077;\n    vec2 _3136 = vec2(float(_3071 - (_3125 * _3077)), float(_3125)) * 136.0;\n    uv = ((_3136 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3099)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3136 + vec2(0.5)) / fa_shadows[46].xy, (_3136 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3170 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3175;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3175 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3175 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3099)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3175 * (1.0 + (0.5 * b.w))) / _3170), _3081, _3170, ((_3081 * min(b.w, 3.0)) * 0.5) / _3170);\n    fa_vsm_fresh = float(_3063 >> 18);\n    return (_3063 >> 14) & 15;\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4159 = int(fa_shadows[25].x + 0.5);\n    if (_4159 < 1)\n    {\n        return 1.0;\n    }\n    bool _4168 = fa_shadows[29].y > 0.5;\n    float _4178 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4181;\n    if (_4168)\n    {\n        _4181 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4159 - 1;\n        _4181 = fa_shadow_split_at(param);\n    }\n    if (_4178 > _4181)\n    {\n        return 1.0;\n    }\n    int _4203 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4168)\n    {\n        int _4220 = int(fa_shadows[45].w + 0.5);\n        float _4235 = log2(max(((fa_shadows[45].x * _4178) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4240 = clamp(int(floor(_4235)), 0, _4220);\n        own = _4240;\n        if (((fa_shadows[25].y > 0.0) && (_4235 > 0.0)) && (_4240 < _4220))\n        {\n            t = clamp((fract(_4235) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4265 = (_4203 == 2) && (own < _4220);\n        wide = _4265;\n        int _4267;\n        if (_4265)\n        {\n            _4267 = min((own + 2), _4220);\n        }\n        else\n        {\n            _4267 = own;\n        }\n        m = _4267;\n        end = _4220 + 1;\n        tries = _4220 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4283 = _4159 > 1;\n        bool _4290;\n        if (_4283)\n        {\n            _4290 = _4178 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4290 = _4283;\n        }\n        if (_4290)\n        {\n            m = 1;\n        }\n        bool _4294 = _4159 > 2;\n        bool _4301;\n        if (_4294)\n        {\n            _4301 = _4178 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4301 = _4294;\n        }\n        if (_4301)\n        {\n            m = 2;\n        }\n        bool _4305 = _4159 > 3;\n        bool _4312;\n        if (_4305)\n        {\n            _4312 = _4178 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4312 = _4305;\n        }\n        if (_4312)\n        {\n            m = 3;\n        }\n        int _4316 = min(_4159, 4);\n        end = _4316;\n        tries = _4316;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4168)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4352 = clamp(dot(n, l), 0.0, 1.0);\n        float _4358 = sqrt(1.0 - (_4352 * _4352));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4358, min(_4358 / max(_4352, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4451;\n    int _4522;\n    float _4550;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4168)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4405 = fa_vsm_page_at(param_1, param_2);\n            float _4407 = _4405.w;\n            bool _4408 = _4407 >= 0.0;\n            has = _4408;\n            none = (_4407 > (-1.5)) && (!_4408);\n            if (_4408)\n            {\n                vec4 param_3 = _4405;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4428 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4428;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4444 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4444;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4451 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4451 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4203;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4451;\n            float _4493 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4493;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4522 = end;\n            }\n            else\n            {\n                _4522 = m + 1;\n            }\n            m = _4522;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4168)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4550 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4550 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4569 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4550, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4178 - (fa_shadow_split_at(param_29) - _4569)) / _4569, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4168)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4168)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4618 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4178 - (fa_shadows[24].x - _4618)) / _4618, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4639;\n        if ((found + 1) < _4159)\n        {\n            _4639 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4639 = 1.0;\n        }\n        s = mix(s, _4639, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4811 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4817;\n    if (_4811)\n    {\n        _4817 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4817 = _4811;\n    }\n    if (_4817)\n    {\n        float _4831 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4839 = vec4(fa_world_pos, 1.0);\n        float _4845 = dot(fa_mesh_fs_params[28], _4839);\n        if (_4845 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4864 = vec2(dot(fa_mesh_fs_params[26], _4839), dot(fa_mesh_fs_params[27], _4839)) / vec2(_4845);\n            float _4869 = (_4864.x * 0.5) + 0.5;\n            float _4873;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4873 = (_4864.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4873 = 0.5 - (_4864.y * 0.5);\n            }\n            bool _4889 = _4869 >= 0.0;\n            bool _4895;\n            if (_4889)\n            {\n                _4895 = _4869 < 1.0;\n            }\n            else\n            {\n                _4895 = _4889;\n            }\n            bool _4901;\n            if (_4895)\n            {\n                _4901 = _4873 >= 0.0;\n            }\n            else\n            {\n                _4901 = _4895;\n            }\n            bool _4907;\n            if (_4901)\n            {\n                _4907 = _4873 < 1.0;\n            }\n            else\n            {\n                _4907 = _4901;\n            }\n            if (_4907)\n            {\n                vec4 _4932 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4869, _4873) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4935 = _4932.w > 0.5;\n                bool _4951;\n                if (_4935)\n                {\n                    _4951 = abs(_4831 - _4932.x) <= (((0.00200000009499490261077880859375 * _4831) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4951 = _4935;\n                }\n                if (_4951)\n                {\n                    rt_hit = true;\n                    rt_vis = _4932.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4958 = !rt_hit;\n    bool _4965;\n    if (!_4958)\n    {\n        _4965 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4965 = _4958;\n    }\n    if (_4965)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4974 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4974;\n    }\n    if (rt_hit)\n    {\n        float _4981;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4981 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4981 = rt_vis;\n        }\n        return _4981;\n    }\n    return sun;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _7054 = fa_mesh_fs_params[24].x < 0.5;\n    bool _7061;\n    if (!_7054)\n    {\n        _7061 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _7061 = _7054;\n    }\n    if (_7061)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _7074 = fa_light_texel(param);\n    float _7075 = _7074.y;\n    float len = _7075;\n    if (_7075 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _7085 = fa_mesh_fs_params[65].x > 0.0;\n    bool _7093;\n    if (_7085)\n    {\n        _7093 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _7093 = _7085;\n    }\n    vec4 _7094;\n    if (_7093)\n    {\n        _7094 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _7094 = fa_mesh_fs_params[0];\n    }\n    float _7105 = length(world - _7094.xyz);\n    float _7114 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _7105);\n    if (_7114 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _7120 = len;\n    float _7123 = min(_7120, 0.89999997615814208984375 * dist);\n    len = _7123;\n    float _7128 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _7105);\n    float _7133 = _7128 + (0.5 * _7123);\n    vec3 _7139 = world + (gn * _7128);\n    float _7141 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7202;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7156 = (float(k) + _7141) * 0.083333335816860198974609375;\n        vec3 _7164 = _7139 + (l * (_7156 * len));\n        vec4 _7170 = vec4(_7164, 1.0);\n        float _7175 = dot(fa_mesh_fs_params[28], _7170);\n        if (_7175 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7193 = vec2(dot(fa_mesh_fs_params[26], _7170), dot(fa_mesh_fs_params[27], _7170)) / vec2(_7175);\n        float _7197 = _7193.x * 0.5;\n        float _7198 = _7197 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7202 = (_7193.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7202 = 0.5 - (_7193.y * 0.5);\n        }\n        bool _7218 = _7198 < 0.0;\n        bool _7225;\n        if (!_7218)\n        {\n            _7225 = _7198 >= 1.0;\n        }\n        else\n        {\n            _7225 = _7218;\n        }\n        bool _7232;\n        if (!_7225)\n        {\n            _7232 = _7202 < 0.0;\n        }\n        else\n        {\n            _7232 = _7225;\n        }\n        bool _7239;\n        if (!_7232)\n        {\n            _7239 = _7202 >= 1.0;\n        }\n        else\n        {\n            _7239 = _7232;\n        }\n        if (_7239)\n        {\n            break;\n        }\n        vec4 _7263 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7198, _7202) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7263.w < 0.5)\n        {\n            continue;\n        }\n        float _7281 = (dot(fa_mesh_fs_params[29].xyz, _7164) + fa_mesh_fs_params[29].w) - _7263.x;\n        if ((_7281 > _7128) && (_7281 < _7133))\n        {\n            occ = max(occ, (1.0 - (_7156 * _7156)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7198, 0.5 - _7197), min(_7202, 1.0 - _7202))));\n        }\n    }\n    return 1.0 - (occ * _7114);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _7417 = fa_baked_keep(param);\n    if (_7417 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7443 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _10516 = _7443.color;\n    float _10517 = _7443.attenuation;\n    float _10518 = _7443.shadow;\n    bool _7447 = shadow_always || fa_light_is_area;\n    bool _7454;\n    if (!_7447)\n    {\n        _7454 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _7454 = _7447;\n    }\n    bool _7463;\n    if (!_7454)\n    {\n        _7463 = dot(seen, _7443.direction) > 0.0;\n    }\n    else\n    {\n        _7463 = _7454;\n    }\n    bool _7472;\n    if (!_7463)\n    {\n        _7472 = dot(coat, _7443.direction) > 0.0;\n    }\n    else\n    {\n        _7472 = _7463;\n    }\n    bool _7479;\n    if (_7472)\n    {\n        _7479 = _7443.type == 0;\n    }\n    else\n    {\n        _7479 = _7472;\n    }\n    if (_7479 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7443.direction;\n        float _7490 = fa_shadow_factor(param_5, param_6);\n        _10518 = _7490;\n        _10516 *= _7490;\n    }\n    else\n    {\n        bool _7505;\n        if (_7472)\n        {\n            _7505 = _7443.type != 0;\n        }\n        else\n        {\n            _7505 = _7472;\n        }\n        bool _7511;\n        if (_7505)\n        {\n            _7511 = _10517 > 0.0;\n        }\n        else\n        {\n            _7511 = _7505;\n        }\n        if (_7511)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7443.direction;\n            float _7530 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _10518 = _7530;\n            _10516 *= _7530;\n        }\n    }\n    bool _7544;\n    if (_7472)\n    {\n        _7544 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _7544 = _7472;\n    }\n    bool _7550;\n    if (_7544)\n    {\n        _7550 = _10517 > 0.0;\n    }\n    else\n    {\n        _7550 = _7544;\n    }\n    if (_7550)\n    {\n        float _7557;\n        if (_7443.type == 0)\n        {\n            _7557 = 1000000000.0;\n        }\n        else\n        {\n            _7557 = _7443._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7443.direction;\n        float param_18 = _7557;\n        float _7575 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _10518 *= _7575;\n        _10516 *= _7575;\n    }\n    float _7588 = _10517;\n    float _7589 = _7588 * _7417;\n    _10517 = _7589;\n    vec3 _7593 = _10516;\n    vec3 _7594 = _7593 * _7417;\n    _10516 = _7594;\n    return LightSample(_7443.direction, _7594, _7589, _10518, _7443._distance, _7443.type);\n}\n\nvec3 light(SurfaceInput i, Surface s, LightSample l)\n{\n    return vec3(0.0);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4683 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4686;\n            if (_4683 == 0)\n            {\n                _4686 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4694;\n                if (_4683 == 1)\n                {\n                    _4694 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4702;\n                    if (_4683 == 2)\n                    {\n                        _4702 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4710;\n                        if (_4683 == 3)\n                        {\n                            _4710 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4720 = bvec3(_4683 == 4);\n                            _4710 = vec3(_4720.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4720.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4720.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4702 = _4710;\n                    }\n                    _4694 = _4702;\n                }\n                _4686 = _4694;\n            }\n            paint = mix(_4686, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4742 = int(fa_shadows[25].x + 0.5);\n    float _4752 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4755 = _4742 > 0;\n    bool _4764;\n    if (_4755)\n    {\n        int param = _4742 - 1;\n        _4764 = _4752 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4764 = _4755;\n    }\n    if (_4764)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4768 = _4742 > 1;\n        bool _4775;\n        if (_4768)\n        {\n            _4775 = _4752 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4775 = _4768;\n        }\n        if (_4775)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4779 = _4742 > 2;\n        bool _4786;\n        if (_4779)\n        {\n            _4786 = _4752 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4786 = _4779;\n        }\n        if (_4786)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4790 = _4742 > 3;\n        bool _4797;\n        if (_4790)\n        {\n            _4797 = _4752 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4797 = _4790;\n        }\n        if (_4797)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _7676 = ivec2(frag) & ivec2(3);\n    int _7679 = _7676.x;\n    int _7682 = _7676.y;\n    int _7683 = _7682 & 1;\n    int _7696 = _7682 >> 1;\n    return (float((4 * ((2 * ((_7679 & 1) ^ _7683)) + _7683)) + ((2 * ((_7679 >> 1) ^ _7696)) + _7696)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _7719 = fa_mesh_fs_params[54].z > 0.5;\n    if (_7719)\n    {\n        vec3 param = c;\n        vec3 _7724 = fa_linear_to_srgb(param);\n        c = _7724;\n    }\n    float _7729 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _7734;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _7744;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _7744 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _7744 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_7744, 0.0);\n        _7734 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _7734 = 0.5;\n    }\n    c = floor((c * _7729) + vec3(_7734)) / vec3(_7729);\n    if (_7719)\n    {\n        vec3 param_2 = c;\n        vec3 _7774 = fa_srgb_to_linear(param_2);\n        c = _7774;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _10077 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _10077 = -_10077;\n    }\n    vec2 param = fa_uv;\n    vec2 _9593 = fa_retro_uv(param);\n    bool _9600 = fa_mesh_fs_params[65].x > 0.0;\n    bool _9608;\n    if (_9600)\n    {\n        _9608 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _9608 = _9600;\n    }\n    vec4 _9609;\n    if (_9608)\n    {\n        _9609 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _9609 = fa_mesh_fs_params[0];\n    }\n    vec3 _9621 = normalize(_9609.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _10077, fa_world_tangent, _9593, fa_vertex_color, _9621, gl_FrontFacing);\n    Surface _9629 = fa_standard_surface(param_2);\n    vec3 _10116 = _9629.albedo;\n    float _10117 = _9629.alpha;\n    vec3 _10118 = _9629.normal;\n    float _10119 = _9629.metallic;\n    float _10120 = _9629.roughness;\n    float _10121 = _9629.occlusion;\n    vec3 _10122 = _9629.emission;\n    float _10123 = _9629.clearcoat;\n    float _10124 = _9629.clearcoat_roughness;\n    vec3 _10125 = _9629.sheen_color;\n    float _10126 = _9629.sheen_roughness;\n    float _10127 = _9629.anisotropy;\n    float _10128 = _9629.anisotropy_rotation;\n    float _10129 = _9629.specular;\n    float _10130 = _9629.ior;\n    vec3 _10131 = _9629.specular_color;\n    float _10132 = _9629.transmission;\n    float _10133 = _9629.thickness;\n    vec3 _10134 = _9629.attenuation_color;\n    float _10135 = _9629.attenuation_distance;\n    float _10136 = _9629.hair;\n    float _10137 = _9629.hair_shift;\n    float _10138 = _9629.hair_secondary_shift;\n    vec3 _10139 = _9629.hair_secondary_color;\n    float _10140 = _9629.hair_wrap;\n    vec2 _10141 = _9629.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _10077, fa_world_tangent, _9593, fa_vertex_color, _9621, gl_FrontFacing);\n    Surface param_4 = _9629;\n    surface(param_3, param_4);\n    _10116 = param_4.albedo;\n    _10117 = param_4.alpha;\n    _10118 = param_4.normal;\n    _10119 = param_4.metallic;\n    _10120 = param_4.roughness;\n    _10121 = param_4.occlusion;\n    _10122 = param_4.emission;\n    _10123 = param_4.clearcoat;\n    _10124 = param_4.clearcoat_roughness;\n    _10125 = param_4.sheen_color;\n    _10126 = param_4.sheen_roughness;\n    _10127 = param_4.anisotropy;\n    _10128 = param_4.anisotropy_rotation;\n    _10129 = param_4.specular;\n    _10130 = param_4.ior;\n    _10131 = param_4.specular_color;\n    _10132 = param_4.transmission;\n    _10133 = param_4.thickness;\n    _10134 = param_4.attenuation_color;\n    _10135 = param_4.attenuation_distance;\n    _10136 = param_4.hair;\n    _10137 = param_4.hair_shift;\n    _10138 = param_4.hair_secondary_shift;\n    _10139 = param_4.hair_secondary_color;\n    _10140 = param_4.hair_wrap;\n    _10141 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _10077;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _10116 = param_7;\n    _10118 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130, _10131, _10132, _10133, _10134, _10135, _10136, _10137, _10138, _10139, _10140, _10141);\n        vec3 param_10 = _10077;\n        fa_apply_weather(param_9, param_10);\n        _10116 = param_9.albedo;\n        _10117 = param_9.alpha;\n        _10118 = param_9.normal;\n        _10119 = param_9.metallic;\n        _10120 = param_9.roughness;\n        _10121 = param_9.occlusion;\n        _10122 = param_9.emission;\n        _10123 = param_9.clearcoat;\n        _10124 = param_9.clearcoat_roughness;\n        _10125 = param_9.sheen_color;\n        _10126 = param_9.sheen_roughness;\n        _10127 = param_9.anisotropy;\n        _10128 = param_9.anisotropy_rotation;\n        _10129 = param_9.specular;\n        _10130 = param_9.ior;\n        _10131 = param_9.specular_color;\n        _10132 = param_9.transmission;\n        _10133 = param_9.thickness;\n        _10134 = param_9.attenuation_color;\n        _10135 = param_9.attenuation_distance;\n        _10136 = param_9.hair;\n        _10137 = param_9.hair_shift;\n        _10138 = param_9.hair_secondary_shift;\n        _10139 = param_9.hair_secondary_color;\n        _10140 = param_9.hair_wrap;\n        _10141 = param_9.hair_flow;\n    }\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _10116;\n    }\n    else\n    {\n        vec3 _9680 = _10118;\n        vec3 _9681 = normalize(_9680);\n        _10118 = _9681;\n        vec3 param_11 = _9681;\n        SurfaceInput param_12 = SurfaceInput(fa_world_pos, _10077, fa_world_tangent, _9593, fa_vertex_color, _9621, gl_FrontFacing);\n        Surface param_13 = Surface(_10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130, _10131, _10132, _10133, _10134, _10135, _10136, _10137, _10138, _10139, _10140, _10141);\n        vec3 param_14 = fa_indirect_diffuse(param_11);\n        vec3 lit = ambient(param_12, param_13, param_14);\n        int _9700 = fa_cl_ndir + fa_cl_local;\n        for (int ln = 0; ln < _9700; ln++)\n        {\n            int param_15 = ln;\n            int _9713 = fa_cl_light(param_15);\n            int param_16 = _9713;\n            if (fa_baked_keep(param_16) <= 0.0)\n            {\n                continue;\n            }\n            int param_17 = _9713;\n            vec3 param_18 = fa_world_pos;\n            vec3 param_19 = _10077;\n            vec3 param_20 = _10077;\n            vec3 param_21 = _10077;\n            bool param_22 = true;\n            LightSample _9734 = fa_light_shadowed(param_17, param_18, param_19, param_20, param_21, param_22);\n            SurfaceInput param_23 = SurfaceInput(fa_world_pos, _10077, fa_world_tangent, _9593, fa_vertex_color, _9621, gl_FrontFacing);\n            Surface param_24 = Surface(_10116, _10117, _10118, _10119, _10120, _10121, _10122, _10123, _10124, _10125, _10126, _10127, _10128, _10129, _10130, _10131, _10132, _10133, _10134, _10135, _10136, _10137, _10138, _10139, _10140, _10141);\n            LightSample param_25 = _9734;\n            lit += light(param_23, param_24, param_25);\n        }\n        result = lit;\n    }\n    vec3 _9749 = result;\n    vec3 _9750 = _9749 + _10122;\n    result = _9750;\n    vec3 param_26 = _9750;\n    vec3 param_27 = fa_world_pos;\n    result = fa_shadow_debug(param_26, param_27);\n    bool _9759 = fa_mesh_fs_params[7].w > 0.0;\n    bool _9766;\n    if (!_9759)\n    {\n        _9766 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _9766 = _9759;\n    }\n    if (_9766)\n    {\n        bool _9782;\n        if (_9600)\n        {\n            _9782 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9782 = _9600;\n        }\n        vec4 _9783;\n        if (_9782)\n        {\n            _9783 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _9783 = fa_mesh_fs_params[0];\n        }\n        vec3 _9793 = fa_world_pos - _9783.xyz;\n        float _9799 = dot(_9793, fa_mesh_fs_params[9].xyz);\n        bool _9803 = fa_mesh_fs_params[9].w > 0.5;\n        float _9804;\n        if (_9803)\n        {\n            _9804 = _9799;\n        }\n        else\n        {\n            _9804 = length(_9793);\n        }\n        float _9816 = _9804 - fa_mesh_fs_params[8].x;\n        if (_9816 > 0.0)\n        {\n            float _9825 = fa_mesh_fs_params[7].w * _9816;\n            float tau = _9825 * _9825;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _9841;\n                if (_9803)\n                {\n                    _9841 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _9799);\n                }\n                else\n                {\n                    bool _9861;\n                    if (_9600)\n                    {\n                        _9861 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _9861 = _9600;\n                    }\n                    vec4 _9862;\n                    if (_9861)\n                    {\n                        _9862 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _9862 = fa_mesh_fs_params[0];\n                    }\n                    _9841 = _9862.y;\n                }\n                float _9881 = mix(_9841, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _9804, 0.0, 1.0));\n                float _9885 = fa_world_pos.y - _9881;\n                float _9890 = _9881 - fa_mesh_fs_params[8].z;\n                float _9895 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _9898 = _9890 <= 0.0;\n                bool _9899 = !_9898;\n                bool _9905;\n                if (_9899)\n                {\n                    _9905 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9905 = _9898;\n                }\n                float _9906;\n                if (_9905)\n                {\n                    _9906 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _9906 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _9890, 80.0));\n                }\n                bool _9933;\n                if (_9899)\n                {\n                    _9933 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9933 = _9898;\n                }\n                float _9934;\n                if (_9933)\n                {\n                    _9934 = fa_mesh_fs_params[8].y * _9890;\n                }\n                else\n                {\n                    _9934 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9890, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _9959 = _9895 <= 0.0;\n                bool _9966;\n                if (!_9959)\n                {\n                    _9966 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _9966 = _9959;\n                }\n                float _9967;\n                if (_9966)\n                {\n                    _9967 = fa_mesh_fs_params[8].y * _9895;\n                }\n                else\n                {\n                    _9967 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _9895, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _9994;\n                if (abs(_9885) < 0.001000000047497451305389404296875)\n                {\n                    _9994 = _9906;\n                }\n                else\n                {\n                    _9994 = (_9967 - _9934) / _9885;\n                }\n                tau += (_9816 * max(_9994, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_9804 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_28 = result;\n        vec3 _10064 = fa_retro_depth(param_28);\n        result = _10064;\n    }\n    fa_frag_color = vec4(result, _10117);\n}\n\n",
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
            "inst_name": "_685",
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
            "inst_name": "_2399",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _169 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_169 >> 16) & 255), float((_169 >> 8) & 255), float(_169 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _338 = int(fa_skin[0].y);\n    return (_338 == (-2)) ? fa_anim_header : _338;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _348 = fa_morph_header();\n    if (_348 < 0)\n    {\n        return;\n    }\n    int param = _348;\n    vec4 _357 = fa_pal_texel(param);\n    int _363 = min(int(_357.x), 64);\n    int _367 = int(_357.y);\n    int _372 = max(int(_357.z), 1);\n    int _376 = int(_357.w);\n    int _379 = _376 & 1;\n    int _380 = 1 + _379;\n    int _384 = _380 + ((_376 >> 1) & 1);\n    if (gl_VertexID >= _367)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _424;\n    for (int i = 0; i < _363; i++)\n    {\n        int param_1 = (_348 + 1) + (i >> 1);\n        vec4 _419 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _424 = _419.xy;\n        }\n        else\n        {\n            _424 = _419.zw;\n        }\n        int _442 = ((int(_424.x) * _367) + gl_VertexID) * _384;\n        int param_2 = _442;\n        int param_3 = _372;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _424.y);\n        if (shading)\n        {\n            if (_379 != 0)\n            {\n                int param_4 = _442 + 1;\n                int param_5 = _372;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _424.y);\n            }\n            if ((_376 & 2) != 0)\n            {\n                int param_6 = _442 + _380;\n                int param_7 = _372;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _424.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _501 = tangent;\n    vec3 _503 = _501.xyz + dt;\n    tangent.x = _503.x;\n    tangent.y = _503.y;\n    tangent.z = _503.z;\n    bool _517;\n    if (shading)\n    {\n        _517 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _517 = shading;\n    }\n    if (_517)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_376 & 2) != 0)\n        {\n            vec4 _533 = tangent;\n            vec4 _535 = tangent;\n            vec4 _540 = tangent;\n            vec3 _542 = _540.xyz * inversesqrt(max(dot(_533.xyz, _535.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _542.x;\n            tangent.y = _542.y;\n            tangent.z = _542.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _219 = cross(model[1].xyz, model[2].xyz);\n    float _223 = (dot(model[0].xyz, _219) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_219 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _223, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _223), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _97 = fa_mesh_vs_params[11].x > 0.0;\n    bool _104;\n    if (_97)\n    {\n        _104 = p.w > 0.0;\n    }\n    else\n    {\n        _104 = _97;\n    }\n    if (_104)\n    {\n        vec2 _118 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _119 = p;\n        float _122 = p.w;\n        float _133 = p.w;\n        vec2 _134 = (floor(((_119.xy / vec2(_122)) * _118) + vec2(0.5)) / _118) * _133;\n        p.x = _134.x;\n        p.y = _134.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _146;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _146 = uv * p.w;\n    }\n    else\n    {\n        _146 = uv;\n    }\n    return _146;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _574 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _733 = _574.world_pos;\n    fa_world_pos = _733;\n    fa_world_normal = _574.world_normal;\n    fa_world_tangent = _574.world_tangent;\n    fa_vertex_color = _574.color;\n    vec4 _601 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_733, 1.0);\n    vec4 clip = _601;\n    vec4 param_6 = _601;\n    vec4 _604 = fa_retro_snap(param_6);\n    clip = _604;\n    vec2 param_7 = _574.uv;\n    vec4 param_8 = _604;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_685",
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
            "inst_name": "_2399",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _158 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_158 >> 16) & 255), float((_158 >> 8) & 255), float(_158 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _312 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _312) & 65535u);\n    return float((weights[i >> 1] >> _312) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _359 = int(fa_skin[1].x);\n    if (_359 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _376 = uintBitsToFloat(weights[i]);\n            int _389 = base + ((int(joints[i]) + ((_376 < 0.0) ? 256 : 0)) * 3);\n            float _392 = abs(_376);\n            int param = _389;\n            r0 += (fa_pal_texel(param) * _392);\n            int param_1 = _389 + 1;\n            r1 += (fa_pal_texel(param_1) * _392);\n            int param_2 = _389 + 2;\n            r2 += (fa_pal_texel(param_2) * _392);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _359)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _443 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_443 == 0.0)\n            {\n                break;\n            }\n            int _454 = base + (param_6 * 3);\n            total += _443;\n            int param_7 = _454;\n            r0 += (fa_pal_texel(param_7) * _443);\n            int param_8 = _454 + 1;\n            r1 += (fa_pal_texel(param_8) * _443);\n            int param_9 = _454 + 2;\n            r2 += (fa_pal_texel(param_9) * _443);\n        }\n        if ((_359 < 8) && (total > 0.0))\n        {\n            vec4 _492 = vec4(total);\n            r0 /= _492;\n            r1 /= _492;\n            r2 /= _492;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _208 = cross(model[1].xyz, model[2].xyz);\n    float _212 = (dot(model[0].xyz, _208) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_208 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _212, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _212), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _86 = fa_mesh_vs_params[11].x > 0.0;\n    bool _93;\n    if (_86)\n    {\n        _93 = p.w > 0.0;\n    }\n    else\n    {\n        _93 = _86;\n    }\n    if (_93)\n    {\n        vec2 _107 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _108 = p;\n        float _111 = p.w;\n        float _122 = p.w;\n        vec2 _123 = (floor(((_108.xy / vec2(_111)) * _107) + vec2(0.5)) / _107) * _122;\n        p.x = _123.x;\n        p.y = _123.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _135;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _135 = uv * p.w;\n    }\n    else\n    {\n        _135 = uv;\n    }\n    return _135;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _566 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _720 = _566.world_pos;\n    fa_world_pos = _720;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_vertex_color = _566.color;\n    vec4 _593 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_720, 1.0);\n    vec4 clip = _593;\n    vec4 param_6 = _593;\n    vec4 _596 = fa_retro_snap(param_6);\n    clip = _596;\n    vec2 param_7 = _566.uv;\n    vec4 param_8 = _596;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _678 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _678;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_685",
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
            "inst_name": "_2399",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _184 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_184 >> 16) & 255), float((_184 >> 8) & 255), float(_184 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _597 = int(fa_skin[0].y);\n    return (_597 == (-2)) ? fa_anim_header : _597;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _607 = fa_morph_header();\n    if (_607 < 0)\n    {\n        return;\n    }\n    int param = _607;\n    vec4 _616 = fa_pal_texel(param);\n    int _622 = min(int(_616.x), 64);\n    int _626 = int(_616.y);\n    int _631 = max(int(_616.z), 1);\n    int _635 = int(_616.w);\n    int _638 = _635 & 1;\n    int _639 = 1 + _638;\n    int _643 = _639 + ((_635 >> 1) & 1);\n    if (gl_VertexID >= _626)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _683;\n    for (int i = 0; i < _622; i++)\n    {\n        int param_1 = (_607 + 1) + (i >> 1);\n        vec4 _678 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _683 = _678.xy;\n        }\n        else\n        {\n            _683 = _678.zw;\n        }\n        int _701 = ((int(_683.x) * _626) + gl_VertexID) * _643;\n        int param_2 = _701;\n        int param_3 = _631;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _683.y);\n        if (shading)\n        {\n            if (_638 != 0)\n            {\n                int param_4 = _701 + 1;\n                int param_5 = _631;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _683.y);\n            }\n            if ((_635 & 2) != 0)\n            {\n                int param_6 = _701 + _639;\n                int param_7 = _631;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _683.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _760 = tangent;\n    vec3 _762 = _760.xyz + dt;\n    tangent.x = _762.x;\n    tangent.y = _762.y;\n    tangent.z = _762.z;\n    bool _776;\n    if (shading)\n    {\n        _776 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _776 = shading;\n    }\n    if (_776)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_635 & 2) != 0)\n        {\n            vec4 _792 = tangent;\n            vec4 _794 = tangent;\n            vec4 _799 = tangent;\n            vec3 _801 = _799.xyz * inversesqrt(max(dot(_792.xyz, _794.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _801.x;\n            tangent.y = _801.y;\n            tangent.z = _801.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _338 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _338) & 65535u);\n    return float((weights[i >> 1] >> _338) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _385 = int(fa_skin[1].x);\n    if (_385 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _402 = uintBitsToFloat(weights[i]);\n            int _415 = base + ((int(joints[i]) + ((_402 < 0.0) ? 256 : 0)) * 3);\n            float _418 = abs(_402);\n            int param = _415;\n            r0 += (fa_pal_texel(param) * _418);\n            int param_1 = _415 + 1;\n            r1 += (fa_pal_texel(param_1) * _418);\n            int param_2 = _415 + 2;\n            r2 += (fa_pal_texel(param_2) * _418);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _385)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _469 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_469 == 0.0)\n            {\n                break;\n            }\n            int _480 = base + (param_6 * 3);\n            total += _469;\n            int param_7 = _480;\n            r0 += (fa_pal_texel(param_7) * _469);\n            int param_8 = _480 + 1;\n            r1 += (fa_pal_texel(param_8) * _469);\n            int param_9 = _480 + 2;\n            r2 += (fa_pal_texel(param_9) * _469);\n        }\n        if ((_385 < 8) && (total > 0.0))\n        {\n            vec4 _518 = vec4(total);\n            r0 /= _518;\n            r1 /= _518;\n            r2 /= _518;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _234 = cross(model[1].xyz, model[2].xyz);\n    float _238 = (dot(model[0].xyz, _234) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_234 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _238, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _238), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _112 = fa_mesh_vs_params[11].x > 0.0;\n    bool _119;\n    if (_112)\n    {\n        _119 = p.w > 0.0;\n    }\n    else\n    {\n        _119 = _112;\n    }\n    if (_119)\n    {\n        vec2 _133 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _134 = p;\n        float _137 = p.w;\n        float _148 = p.w;\n        vec2 _149 = (floor(((_134.xy / vec2(_137)) * _133) + vec2(0.5)) / _133) * _148;\n        p.x = _149.x;\n        p.y = _149.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _161;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _161 = uv * p.w;\n    }\n    else\n    {\n        _161 = uv;\n    }\n    return _161;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _833 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1002 = _833.world_pos;\n    fa_world_pos = _1002;\n    fa_world_normal = _833.world_normal;\n    fa_world_tangent = _833.world_tangent;\n    fa_vertex_color = _833.color;\n    vec4 _860 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1002, 1.0);\n    vec4 clip = _860;\n    vec4 param_6 = _860;\n    vec4 _863 = fa_retro_snap(param_6);\n    clip = _863;\n    vec2 param_7 = _833.uv;\n    vec4 param_8 = _863;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _965 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _965;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_685",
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
            "inst_name": "_2399",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _156 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_156 >> 16) & 255), float((_156 >> 8) & 255), float(_156 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _212 = cross(model[1].xyz, model[2].xyz);\n    float _216 = (dot(model[0].xyz, _212) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_212 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _216, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _216), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _83 = fa_mesh_vs_params[11].x > 0.0;\n    bool _90;\n    if (_83)\n    {\n        _90 = p.w > 0.0;\n    }\n    else\n    {\n        _90 = _83;\n    }\n    if (_90)\n    {\n        vec2 _104 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _105 = p;\n        float _108 = p.w;\n        float _119 = p.w;\n        vec2 _120 = (floor(((_105.xy / vec2(_108)) * _104) + vec2(0.5)) / _104) * _119;\n        p.x = _120.x;\n        p.y = _120.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _132;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _132 = uv * p.w;\n    }\n    else\n    {\n        _132 = uv;\n    }\n    return _132;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _347;\n    if (has_prev)\n    {\n        _347 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _347 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _362 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _612 = _362.world_pos;\n    mat4 _366 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _373 = vec4(_612, 1.0);\n    fa_world_pos = _612;\n    fa_world_normal = _362.world_normal;\n    fa_world_tangent = _362.world_tangent;\n    fa_vertex_color = _362.color;\n    vec4 _392 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _373;\n    vec4 clip = _392;\n    vec4 param_6 = _392;\n    vec4 _398 = fa_retro_snap(param_6);\n    clip = _398;\n    vec2 param_7 = _362.uv;\n    vec4 param_8 = _398;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_366 * _373).z;\n    fa_pre_r0 = vec3(_366[0].x, _366[1].x, _366[2].x);\n    fa_pre_r1 = vec3(_366[0].y, _366[1].y, _366[2].y);\n    fa_pre_r2 = vec3(_366[0].z, _366[1].z, _366[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_347)\n    {\n        vec4 _462 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _373).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_612 + (fa_prev_model() * _462).xyz) - (model * _462).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _205;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _205 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _205 = uv;\n    }\n    return _205;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _182 = fa_linear_to_srgb(param);\n        c = _182;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _191 = fa_srgb_to_linear(param_1);\n            c = _191;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _258 = fa_tex_fix(param_2, param_3);\n    vec4 _1020 = base_t;\n    _1020.x = _258.x;\n    _1020.y = _258.y;\n    _1020.z = _258.z;\n    base_t = _1020;\n    vec4 _274 = (_1020 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _963 = i.world_normal;\n    vec2 _986 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _313 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_313 * 2.0) - vec3(1.0);\n        bool _321 = fa_mesh_fs_params[57].w > 0.5;\n        bool _328;\n        if (_321)\n        {\n            _328 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _328 = _321;\n        }\n        if (_328)\n        {\n            _986 = m.xy;\n        }\n        else\n        {\n            vec3 _337 = m;\n            vec2 _339 = _337.xy * fa_mesh_fs_params[6].x;\n            vec3 _1028 = _337;\n            _1028.x = _339.x;\n            _1028.y = _339.y;\n            m = _1028;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _1028;\n            _963 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _370 = fa_tex_fix(param_12, param_13);\n    vec4 _1031 = mrt;\n    _1031.x = _370.x;\n    _1031.y = _370.y;\n    _1031.z = _370.z;\n    mrt = _1031;\n    vec4 _402 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _402.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _414 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _446 = fa_tex_fix(param_20, param_21);\n    float _968 = fa_mesh_fs_params[20].x;\n    float _969 = fa_mesh_fs_params[20].y;\n    float _972 = fa_mesh_fs_params[20].z;\n    float _971 = fa_mesh_fs_params[21].w;\n    float _974 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _968 *= _414.y;\n            _969 *= _414.z;\n            _971 *= _402.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _972 *= mrt.x;\n            _974 *= mrt.w;\n        }\n    }\n    return Surface(_274.xyz, _274.w, _963, clamp(fa_mesh_fs_params[5].x * _370.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _370.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_414.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _446), _968, _969, fa_mesh_fs_params[21].xyz, _971, _972, fa_mesh_fs_params[20].w, _974, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _986);\n}\n\nvoid surface(SurfaceInput i, Surface s)\n{\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _834 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _834 = -_834;\n    }\n    vec2 param = fa_uv;\n    vec2 _616 = fa_retro_uv(param);\n    bool _624 = fa_mesh_fs_params[65].x > 0.0;\n    bool _632;\n    if (_624)\n    {\n        _632 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _632 = _624;\n    }\n    vec4 _633;\n    if (_632)\n    {\n        _633 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _633 = fa_mesh_fs_params[0];\n    }\n    vec3 _646 = normalize(_633.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _834, fa_world_tangent, _616, fa_vertex_color, _646, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _661 = normalize(param_3.normal);\n    vec3 _676 = normalize(vec3(dot(fa_pre_r0, _661), dot(fa_pre_r1, _661), dot(fa_pre_r2, _661)));\n    float _688 = _676.z;\n    vec2 e = _676.xy / vec2((abs(_676.x) + abs(_676.y)) + abs(_688));\n    if (_688 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _731 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _738;\n    if (_731)\n    {\n        _738 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _738 = _731;\n    }\n    if (_738)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _191 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_191 >> 16) & 255), float((_191 >> 8) & 255), float(_191 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _364 = int(fa_skin[0].y);\n    return (_364 == (-2)) ? fa_anim_header : _364;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _374 = fa_morph_header();\n    if (_374 < 0)\n    {\n        return;\n    }\n    int param = _374;\n    vec4 _383 = fa_pal_texel(param);\n    int _389 = min(int(_383.x), 64);\n    int _393 = int(_383.y);\n    int _398 = max(int(_383.z), 1);\n    int _402 = int(_383.w);\n    int _405 = _402 & 1;\n    int _406 = 1 + _405;\n    int _410 = _406 + ((_402 >> 1) & 1);\n    if (gl_VertexID >= _393)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _450;\n    for (int i = 0; i < _389; i++)\n    {\n        int param_1 = (_374 + 1) + (i >> 1);\n        vec4 _445 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _450 = _445.xy;\n        }\n        else\n        {\n            _450 = _445.zw;\n        }\n        int _468 = ((int(_450.x) * _393) + gl_VertexID) * _410;\n        int param_2 = _468;\n        int param_3 = _398;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _450.y);\n        if (shading)\n        {\n            if (_405 != 0)\n            {\n                int param_4 = _468 + 1;\n                int param_5 = _398;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _450.y);\n            }\n            if ((_402 & 2) != 0)\n            {\n                int param_6 = _468 + _406;\n                int param_7 = _398;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _450.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _527 = tangent;\n    vec3 _529 = _527.xyz + dt;\n    tangent.x = _529.x;\n    tangent.y = _529.y;\n    tangent.z = _529.z;\n    bool _543;\n    if (shading)\n    {\n        _543 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _543 = shading;\n    }\n    if (_543)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_402 & 2) != 0)\n        {\n            vec4 _559 = tangent;\n            vec4 _561 = tangent;\n            vec4 _566 = tangent;\n            vec3 _568 = _566.xyz * inversesqrt(max(dot(_559.xyz, _561.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _568.x;\n            tangent.y = _568.y;\n            tangent.z = _568.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _247 = cross(model[1].xyz, model[2].xyz);\n    float _251 = (dot(model[0].xyz, _247) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_247 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _251, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _251), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _119 = fa_mesh_vs_params[11].x > 0.0;\n    bool _126;\n    if (_119)\n    {\n        _126 = p.w > 0.0;\n    }\n    else\n    {\n        _126 = _119;\n    }\n    if (_126)\n    {\n        vec2 _140 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _141 = p;\n        float _144 = p.w;\n        float _155 = p.w;\n        vec2 _156 = (floor(((_141.xy / vec2(_144)) * _140) + vec2(0.5)) / _140) * _155;\n        p.x = _156.x;\n        p.y = _156.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _168;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _168 = uv * p.w;\n    }\n    else\n    {\n        _168 = uv;\n    }\n    return _168;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _595 = fa_pal_texel(param);\n    int _600 = min(int(_595.x), 64);\n    int _604 = int(_595.y);\n    int _609 = max(int(_595.z), 1);\n    int _613 = int(_595.w);\n    int _621 = (1 + (_613 & 1)) + ((_613 >> 1) & 1);\n    if (gl_VertexID >= _604)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _652;\n    for (int i = 0; i < _600; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _647 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _652 = _647.xy;\n        }\n        else\n        {\n            _652 = _647.zw;\n        }\n        int param_2 = ((int(_652.x) * _604) + gl_VertexID) * _621;\n        int param_3 = _609;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _652.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _688 = int(fa_skin[0].z);\n    int hp = _688;\n    if (_688 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _801;\n    if (has_prev)\n    {\n        _801 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _801 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _816 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1088 = _816.world_pos;\n    mat4 _820 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _827 = vec4(_1088, 1.0);\n    fa_world_pos = _1088;\n    fa_world_normal = _816.world_normal;\n    fa_world_tangent = _816.world_tangent;\n    fa_vertex_color = _816.color;\n    vec4 _846 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _827;\n    vec4 clip = _846;\n    vec4 param_6 = _846;\n    vec4 _852 = fa_retro_snap(param_6);\n    clip = _852;\n    vec2 param_7 = _816.uv;\n    vec4 param_8 = _852;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_820 * _827).z;\n    fa_pre_r0 = vec3(_820[0].x, _820[1].x, _820[2].x);\n    fa_pre_r1 = vec3(_820[0].y, _820[1].y, _820[2].y);\n    fa_pre_r2 = vec3(_820[0].z, _820[1].z, _820[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_801)\n    {\n        vec4 _915 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _827).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1088 + (fa_prev_model() * _915).xyz) - (model * _915).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _183 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_183 >> 16) & 255), float((_183 >> 8) & 255), float(_183 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _341 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _341) & 65535u);\n    return float((weights[i >> 1] >> _341) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _387 = int(fa_skin[1].x);\n    if (_387 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _404 = uintBitsToFloat(weights[i]);\n            int _417 = base + ((int(joints[i]) + ((_404 < 0.0) ? 256 : 0)) * 3);\n            float _420 = abs(_404);\n            int param = _417;\n            r0 += (fa_pal_texel(param) * _420);\n            int param_1 = _417 + 1;\n            r1 += (fa_pal_texel(param_1) * _420);\n            int param_2 = _417 + 2;\n            r2 += (fa_pal_texel(param_2) * _420);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _387)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _471 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_471 == 0.0)\n            {\n                break;\n            }\n            int _482 = base + (param_6 * 3);\n            total += _471;\n            int param_7 = _482;\n            r0 += (fa_pal_texel(param_7) * _471);\n            int param_8 = _482 + 1;\n            r1 += (fa_pal_texel(param_8) * _471);\n            int param_9 = _482 + 2;\n            r2 += (fa_pal_texel(param_9) * _471);\n        }\n        if ((_387 < 8) && (total > 0.0))\n        {\n            vec4 _520 = vec4(total);\n            r0 /= _520;\n            r1 /= _520;\n            r2 /= _520;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _239 = cross(model[1].xyz, model[2].xyz);\n    float _243 = (dot(model[0].xyz, _239) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_239 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _243, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _243), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _111 = fa_mesh_vs_params[11].x > 0.0;\n    bool _118;\n    if (_111)\n    {\n        _118 = p.w > 0.0;\n    }\n    else\n    {\n        _118 = _111;\n    }\n    if (_118)\n    {\n        vec2 _132 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _133 = p;\n        float _136 = p.w;\n        float _147 = p.w;\n        vec2 _148 = (floor(((_133.xy / vec2(_136)) * _132) + vec2(0.5)) / _132) * _147;\n        p.x = _148.x;\n        p.y = _148.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _160;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _160 = uv * p.w;\n    }\n    else\n    {\n        _160 = uv;\n    }\n    return _160;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _605 = int(fa_skin[1].x);\n    if (_605 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _622 = uintBitsToFloat(weights[i]);\n            int _634 = base + ((int(joints[i]) + ((_622 < 0.0) ? 256 : 0)) * 3);\n            float _637 = abs(_622);\n            int param = _634;\n            r0 += (fa_prev_pal_texel(param) * _637);\n            int param_1 = _634 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _637);\n            int param_2 = _634 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _637);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _605)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _688 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_688 == 0.0)\n            {\n                break;\n            }\n            int _699 = base + (param_6 * 3);\n            total += _688;\n            int param_7 = _699;\n            r0 += (fa_prev_pal_texel(param_7) * _688);\n            int param_8 = _699 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _688);\n            int param_9 = _699 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _688);\n        }\n        if ((_605 < 8) && (total > 0.0))\n        {\n            vec4 _737 = vec4(total);\n            r0 /= _737;\n            r1 /= _737;\n            r2 /= _737;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1045 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1045;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _859;\n    if (has_prev)\n    {\n        _859 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _859 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _874 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1150 = _874.world_pos;\n    mat4 _878 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _885 = vec4(_1150, 1.0);\n    fa_world_pos = _1150;\n    fa_world_normal = _874.world_normal;\n    fa_world_tangent = _874.world_tangent;\n    fa_vertex_color = _874.color;\n    vec4 _904 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _885;\n    vec4 clip = _904;\n    vec4 param_6 = _904;\n    vec4 _910 = fa_retro_snap(param_6);\n    clip = _910;\n    vec2 param_7 = _874.uv;\n    vec4 param_8 = _910;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_878 * _885).z;\n    fa_pre_r0 = vec3(_878[0].x, _878[1].x, _878[2].x);\n    fa_pre_r1 = vec3(_878[0].y, _878[1].y, _878[2].y);\n    fa_pre_r2 = vec3(_878[0].z, _878[1].z, _878[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_859)\n    {\n        vec4 _974 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _885).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1150 + (fa_prev_model() * _974).xyz) - (model * _974).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1105 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1105;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _214 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_214 >> 16) & 255), float((_214 >> 8) & 255), float(_214 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _847 = int(fa_skin[0].y);\n    return (_847 == (-2)) ? fa_anim_header : _847;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _857 = fa_morph_header();\n    if (_857 < 0)\n    {\n        return;\n    }\n    int param = _857;\n    vec4 _866 = fa_pal_texel(param);\n    int _872 = min(int(_866.x), 64);\n    int _876 = int(_866.y);\n    int _881 = max(int(_866.z), 1);\n    int _885 = int(_866.w);\n    int _888 = _885 & 1;\n    int _889 = 1 + _888;\n    int _893 = _889 + ((_885 >> 1) & 1);\n    if (gl_VertexID >= _876)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _933;\n    for (int i = 0; i < _872; i++)\n    {\n        int param_1 = (_857 + 1) + (i >> 1);\n        vec4 _928 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _933 = _928.xy;\n        }\n        else\n        {\n            _933 = _928.zw;\n        }\n        int _951 = ((int(_933.x) * _876) + gl_VertexID) * _893;\n        int param_2 = _951;\n        int param_3 = _881;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _933.y);\n        if (shading)\n        {\n            if (_888 != 0)\n            {\n                int param_4 = _951 + 1;\n                int param_5 = _881;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _933.y);\n            }\n            if ((_885 & 2) != 0)\n            {\n                int param_6 = _951 + _889;\n                int param_7 = _881;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _933.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1010 = tangent;\n    vec3 _1012 = _1010.xyz + dt;\n    tangent.x = _1012.x;\n    tangent.y = _1012.y;\n    tangent.z = _1012.z;\n    bool _1026;\n    if (shading)\n    {\n        _1026 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1026 = shading;\n    }\n    if (_1026)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_885 & 2) != 0)\n        {\n            vec4 _1042 = tangent;\n            vec4 _1044 = tangent;\n            vec4 _1049 = tangent;\n            vec3 _1051 = _1049.xyz * inversesqrt(max(dot(_1042.xyz, _1044.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1051.x;\n            tangent.y = _1051.y;\n            tangent.z = _1051.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _372 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _372) & 65535u);\n    return float((weights[i >> 1] >> _372) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _418 = int(fa_skin[1].x);\n    if (_418 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _435 = uintBitsToFloat(weights[i]);\n            int _448 = base + ((int(joints[i]) + ((_435 < 0.0) ? 256 : 0)) * 3);\n            float _451 = abs(_435);\n            int param = _448;\n            r0 += (fa_pal_texel(param) * _451);\n            int param_1 = _448 + 1;\n            r1 += (fa_pal_texel(param_1) * _451);\n            int param_2 = _448 + 2;\n            r2 += (fa_pal_texel(param_2) * _451);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _418)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _502 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_502 == 0.0)\n            {\n                break;\n            }\n            int _513 = base + (param_6 * 3);\n            total += _502;\n            int param_7 = _513;\n            r0 += (fa_pal_texel(param_7) * _502);\n            int param_8 = _513 + 1;\n            r1 += (fa_pal_texel(param_8) * _502);\n            int param_9 = _513 + 2;\n            r2 += (fa_pal_texel(param_9) * _502);\n        }\n        if ((_418 < 8) && (total > 0.0))\n        {\n            vec4 _551 = vec4(total);\n            r0 /= _551;\n            r1 /= _551;\n            r2 /= _551;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _270 = cross(model[1].xyz, model[2].xyz);\n    float _274 = (dot(model[0].xyz, _270) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_270 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _274, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _274), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _142 = fa_mesh_vs_params[11].x > 0.0;\n    bool _149;\n    if (_142)\n    {\n        _149 = p.w > 0.0;\n    }\n    else\n    {\n        _149 = _142;\n    }\n    if (_149)\n    {\n        vec2 _163 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _164 = p;\n        float _167 = p.w;\n        float _178 = p.w;\n        vec2 _179 = (floor(((_164.xy / vec2(_167)) * _163) + vec2(0.5)) / _163) * _178;\n        p.x = _179.x;\n        p.y = _179.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _191;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _191 = uv * p.w;\n    }\n    else\n    {\n        _191 = uv;\n    }\n    return _191;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _636 = int(fa_skin[1].x);\n    if (_636 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _653 = uintBitsToFloat(weights[i]);\n            int _665 = base + ((int(joints[i]) + ((_653 < 0.0) ? 256 : 0)) * 3);\n            float _668 = abs(_653);\n            int param = _665;\n            r0 += (fa_prev_pal_texel(param) * _668);\n            int param_1 = _665 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _668);\n            int param_2 = _665 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _668);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _636)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _719 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_719 == 0.0)\n            {\n                break;\n            }\n            int _730 = base + (param_6 * 3);\n            total += _719;\n            int param_7 = _730;\n            r0 += (fa_prev_pal_texel(param_7) * _719);\n            int param_8 = _730 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _719);\n            int param_9 = _730 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _719);\n        }\n        if ((_636 < 8) && (total > 0.0))\n        {\n            vec4 _768 = vec4(total);\n            r0 /= _768;\n            r1 /= _768;\n            r2 /= _768;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1078 = fa_pal_texel(param);\n    int _1083 = min(int(_1078.x), 64);\n    int _1087 = int(_1078.y);\n    int _1092 = max(int(_1078.z), 1);\n    int _1096 = int(_1078.w);\n    int _1104 = (1 + (_1096 & 1)) + ((_1096 >> 1) & 1);\n    if (gl_VertexID >= _1087)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1135;\n    for (int i = 0; i < _1083; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1130 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1135 = _1130.xy;\n        }\n        else\n        {\n            _1135 = _1130.zw;\n        }\n        int param_2 = ((int(_1135.x) * _1087) + gl_VertexID) * _1104;\n        int param_3 = _1092;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1135.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1171 = int(fa_skin[0].z);\n    int hp = _1171;\n    if (_1171 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1464 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1464) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1279;\n    if (has_prev)\n    {\n        _1279 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1279 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1294 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1587 = _1294.world_pos;\n    mat4 _1298 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1305 = vec4(_1587, 1.0);\n    fa_world_pos = _1587;\n    fa_world_normal = _1294.world_normal;\n    fa_world_tangent = _1294.world_tangent;\n    fa_vertex_color = _1294.color;\n    vec4 _1324 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1305;\n    vec4 clip = _1324;\n    vec4 param_6 = _1324;\n    vec4 _1330 = fa_retro_snap(param_6);\n    clip = _1330;\n    vec2 param_7 = _1294.uv;\n    vec4 param_8 = _1330;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1298 * _1305).z;\n    fa_pre_r0 = vec3(_1298[0].x, _1298[1].x, _1298[2].x);\n    fa_pre_r1 = vec3(_1298[0].y, _1298[1].y, _1298[2].y);\n    fa_pre_r2 = vec3(_1298[0].z, _1298[1].z, _1298[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1279)\n    {\n        vec4 _1393 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1305).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1587 + (fa_prev_model() * _1393).xyz) - (model * _1393).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1546 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1546;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
  }
}
