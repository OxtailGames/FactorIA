{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "219f954b2f4ba1f4153e040b758d2cfbe17481f0e018d0a6a2c9cb0920a33e8e",
  "slang": "glsl430",
  "params": [
    "lift"
  ],
  "textures": [
    "height"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _218 = cross(model[1].xyz, model[2].xyz);\n    float _222 = (dot(model[0].xyz, _218) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_218 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _222, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _222), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _306 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _448 = _306.uv;\n    VertexData param_6 = _306;\n    vertex(param_6);\n    _448 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _337 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _337;\n    vec4 param_7 = _337;\n    vec4 _340 = fa_retro_snap(param_7);\n    clip = _340;\n    vec2 param_8 = _448;\n    vec4 param_9 = _340;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3(0.0);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5651[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D height_height_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8848;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8848 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8848 = uv;\n    }\n    return _8848;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1697 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1704;\n    if (!_1697)\n    {\n        _1704 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1704 = _1697;\n    }\n    bool _1712;\n    if (!_1704)\n    {\n        _1712 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1712 = _1704;\n    }\n    bool _1719;\n    if (!_1712)\n    {\n        _1719 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1719 = _1712;\n    }\n    bool _1726;\n    if (!_1719)\n    {\n        _1726 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1726 = _1719;\n    }\n    if (_1726)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1736 = vec4(world_pos, 1.0);\n    float _1742 = dot(fa_mesh_fs_params[16], _1736);\n    if (!(_1742 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1764 = vec2(dot(fa_mesh_fs_params[14], _1736), dot(fa_mesh_fs_params[15], _1736)) / vec2(_1742);\n    int _1768 = int(fa_mesh_fs_params[18].x);\n    int _1772 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1772) + clamp(int(floor(((_1764.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1772 - 1)) * _1768)) + clamp(int(floor(((_1764.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1768 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1848 = fa_cluster_texel(param);\n    return ivec2(int(_1848.x), int(_1848.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7594 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7597 = fwidth(_7594);\n    bool _7600 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7607;\n    if (!_7600)\n    {\n        _7607 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7607 = _7600;\n    }\n    if (_7607)\n    {\n        fa_rt_slope = min(1.5 * _7597, 0.100000001490116119384765625 * _7594);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7622 = fa_cluster_lookup(param);\n    fa_cl_slot = _7622.x;\n    fa_cl_local = _7622.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8832 = fa_linear_to_srgb(param);\n        c = _8832;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8840 = fa_srgb_to_linear(param_1);\n            c = _8840;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _619;\n    if (i.front_facing)\n    {\n        _619 = i.world_normal;\n    }\n    else\n    {\n        _619 = -i.world_normal;\n    }\n    vec3 _643 = normalize(i.world_tangent.xyz - (_619 * dot(_619, i.world_tangent.xyz)));\n    vec3 _670 = normalize(((_643 * m.x) + ((cross(_619, _643) * i.world_tangent.w) * m.y)) + (_619 * m.z));\n    vec3 _673;\n    if (i.front_facing)\n    {\n        _673 = _670;\n    }\n    else\n    {\n        _673 = -_670;\n    }\n    return _673;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _8994 = fa_tex_fix(param_2, param_3);\n    vec4 _12431 = base_t;\n    _12431.x = _8994.x;\n    _12431.y = _8994.y;\n    _12431.z = _8994.z;\n    base_t = _12431;\n    vec4 _9008 = (_12431 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12137 = i.world_normal;\n    vec2 _12160 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9043 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9043 * 2.0) - vec3(1.0);\n        bool _9050 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9057;\n        if (_9050)\n        {\n            _9057 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9057 = _9050;\n        }\n        if (_9057)\n        {\n            _12160 = m.xy;\n        }\n        else\n        {\n            vec3 _9066 = m;\n            vec2 _9068 = _9066.xy * fa_mesh_fs_params[6].x;\n            vec3 _12439 = _9066;\n            _12439.x = _9068.x;\n            _12439.y = _9068.y;\n            m = _12439;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12439;\n            _12137 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9098 = fa_tex_fix(param_12, param_13);\n    vec4 _12442 = mrt;\n    _12442.x = _9098.x;\n    _12442.y = _9098.y;\n    _12442.z = _9098.z;\n    mrt = _12442;\n    vec4 _9128 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9128.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9139 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9171 = fa_tex_fix(param_20, param_21);\n    float _12142 = fa_mesh_fs_params[20].x;\n    float _12143 = fa_mesh_fs_params[20].y;\n    float _12146 = fa_mesh_fs_params[20].z;\n    float _12145 = fa_mesh_fs_params[21].w;\n    float _12148 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12142 *= _9139.y;\n            _12143 *= _9139.z;\n            _12145 *= _9128.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12146 *= mrt.x;\n            _12148 *= mrt.w;\n        }\n    }\n    return Surface(_9008.xyz, _9008.w, _12137, clamp(fa_mesh_fs_params[5].x * _9098.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9098.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9139.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9171), _12142, _12143, fa_mesh_fs_params[21].xyz, _12145, _12146, fa_mesh_fs_params[20].w, _12148, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12160);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1928 = rect.zw - rect.xy;\n    vec2 _1932 = _1928 * atlas;\n    vec2 _1936 = ddx * _1932;\n    vec2 _1940 = ddy * _1932;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1928), clamp(0.5 * log2(max(max(dot(_1936, _1936), dot(_1940, _1940)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1973 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1980;\n    if (!_1973)\n    {\n        _1980 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1980 = _1973;\n    }\n    if (_1980)\n    {\n        return;\n    }\n    vec3 _1986 = dFdx(world_pos);\n    vec3 _1989 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1993 = fa_cluster_texel(param);\n    int _1997 = int(_1993.w);\n    if (_1997 < 1)\n    {\n        return;\n    }\n    int _2007 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2007;\n    vec4 _2011 = fa_light_texel(param_1);\n    vec2 _2014 = _2011.yz;\n    int _2018 = int(_2011.w);\n    int param_2 = _2007 + 1;\n    vec4 _2023 = fa_light_texel(param_2);\n    float _2024 = _2023.x;\n    int _2030 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2034 = int(_1993.z);\n    vec3 _2299;\n    for (int k = 0; k < _1997; k++)\n    {\n        int _2047 = _2034 + k;\n        int param_3 = _2018 + (_2047 >> 2);\n        int _2064 = (_2007 + 2) + (int(fa_light_texel(param_3)[_2047 & 3]) * 7);\n        int param_4 = _2064 + 6;\n        vec4 _2069 = fa_light_texel(param_4);\n        if (((int(_2069.w + 0.5) >> _2030) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2064;\n        vec4 _2084 = fa_light_texel(param_5);\n        int param_6 = _2064 + 1;\n        vec4 _2089 = fa_light_texel(param_6);\n        int param_7 = _2064 + 2;\n        vec4 _2094 = fa_light_texel(param_7);\n        vec3 _2097 = _2084.xyz;\n        float _2102 = dot(_2097, world_pos) + _2084.w;\n        vec3 _2104 = _2089.xyz;\n        float _2109 = dot(_2104, world_pos) + _2089.w;\n        vec3 _2111 = _2094.xyz;\n        float _2116 = dot(_2111, world_pos) + _2094.w;\n        bool _2121 = abs(_2102) > 0.5;\n        bool _2129;\n        if (!_2121)\n        {\n            _2129 = abs(_2109) > 0.5;\n        }\n        else\n        {\n            _2129 = _2121;\n        }\n        bool _2137;\n        if (!_2129)\n        {\n            _2137 = abs(_2116) > 0.5;\n        }\n        else\n        {\n            _2137 = _2129;\n        }\n        if (_2137)\n        {\n            continue;\n        }\n        float _2152 = clamp(dot(geo_normal, normalize(_2111)) * _2069.z, 0.0, 1.0);\n        if (_2152 <= 0.0)\n        {\n            continue;\n        }\n        float _2172 = (clamp((0.5 - abs(_2116)) * 10.0, 0.0, 1.0) * _2152) * _2069.x;\n        vec2 _2180 = vec2(_2102 + 0.5, 0.5 - _2109);\n        vec2 _2190 = vec2(dot(_2097, _1986), dot(_2104, _1986));\n        vec2 _2200 = vec2(dot(_2097, _1989), dot(_2104, _1989));\n        int param_8 = _2064 + 5;\n        vec4 _2205 = fa_light_texel(param_8);\n        int param_9 = _2064 + 3;\n        vec4 _2210 = fa_light_texel(param_9);\n        int param_10 = _2064 + 4;\n        vec4 _2215 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2205.xyz;\n        bool _2225 = _2210.z > _2210.x;\n        if (_2225)\n        {\n            vec4 param_11 = _2210;\n            vec2 param_12 = _2180;\n            vec2 param_13 = _2014;\n            vec2 param_14 = _2190;\n            vec2 param_15 = _2200;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2024 > 0.5) && (_2024 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2251 = fa_dc_to_linear(param_16);\n                vec4 _12238 = tx;\n                _12238.x = _2251.x;\n                _12238.y = _2251.y;\n                _12238.z = _2251.z;\n                tx = _12238;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2172 * tex_a) * _2205.w, 0.0, 1.0)));\n        if (_2215.z > _2215.x)\n        {\n            vec4 param_17 = _2215;\n            vec2 param_18 = _2180;\n            vec2 param_19 = _2014;\n            vec2 param_20 = _2190;\n            vec2 param_21 = _2200;\n            vec4 _2295 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2024 > 1.5)\n            {\n                vec3 param_22 = _2295.xyz;\n                vec3 _2305 = fa_dc_to_srgb(param_22);\n                _2299 = _2305;\n            }\n            else\n            {\n                _2299 = _2295.xyz;\n            }\n            vec3 _2314 = (_2299 * 2.0) - vec3(1.0);\n            vec2 _2319 = _2314.xy * _2069.y;\n            vec3 _2341 = (normalize(_2097) * _2319.x) + (normalize(_2104) * _2319.y);\n            vec3 _2344 = normalize(normal);\n            normal = normalize(mix(_2344, normalize((_2344 * max(_2314.z, 0.0500000007450580596923828125)) + (_2341 - (_2344 * dot(_2344, _2341)))), vec3(clamp(_2172 * (_2225 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9500 = ix < org.x;\n    bool _9509;\n    if (!_9500)\n    {\n        _9509 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9509 = _9500;\n    }\n    bool _9517;\n    if (!_9509)\n    {\n        _9517 = iz < org.y;\n    }\n    else\n    {\n        _9517 = _9509;\n    }\n    bool _9526;\n    if (!_9517)\n    {\n        _9526 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9526 = _9517;\n    }\n    if (_9526)\n    {\n        return 0.0;\n    }\n    int _9536 = ((ix & 31) * 32) + (iz & 31);\n    int _9541 = base + (_9536 >> 2);\n    vec4 _9552 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9541 & 1023, _9541 >> 10), 0);\n    int _9555 = _9536 & 3;\n    float _9559;\n    if (_9555 == 0)\n    {\n        _9559 = _9552.x;\n    }\n    else\n    {\n        float _9567;\n        if (_9555 == 1)\n        {\n            _9567 = _9552.y;\n        }\n        else\n        {\n            float _9575;\n            if (_9555 == 2)\n            {\n                _9575 = _9552.z;\n            }\n            else\n            {\n                _9575 = _9552.w;\n            }\n            _9567 = _9575;\n        }\n        _9559 = _9567;\n    }\n    return float(y < (_9559 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9605 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9610 = _9605.xz - vec2(0.5);\n    vec2 _9613 = floor(_9610);\n    vec2 _9617 = _9610 - _9613;\n    int _9621 = int(_9613.x);\n    int _9625 = int(_9613.y);\n    int _9629 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9637 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9621;\n    int param_1 = _9625;\n    float _9645 = _9605.y;\n    float param_2 = _9645;\n    int param_3 = _9629;\n    ivec2 param_4 = _9637;\n    int _9653 = _9621 + 1;\n    int param_5 = _9653;\n    int param_6 = _9625;\n    float param_7 = _9645;\n    int param_8 = _9629;\n    ivec2 param_9 = _9637;\n    int _9667 = _9625 + 1;\n    int param_10 = _9621;\n    int param_11 = _9667;\n    float param_12 = _9645;\n    int param_13 = _9629;\n    ivec2 param_14 = _9637;\n    int param_15 = _9653;\n    int param_16 = _9667;\n    float param_17 = _9645;\n    int param_18 = _9629;\n    ivec2 param_19 = _9637;\n    float _9697 = _9617.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9697), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9697), _9617.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9287 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9297 = _9287 + vec3(dot(_9287, _9287.yzx + vec3(33.3300018310546875)));\n    return fract((_9297.x + _9297.y) * _9297.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9311 = floor(p);\n    vec2 _9314 = fract(p);\n    vec2 _9322 = (_9314 * _9314) * (vec2(3.0) - (_9314 * 2.0));\n    vec2 _9327 = mod(_9311, vec2(period));\n    vec2 _9334 = mod(_9311 + vec2(1.0), vec2(period));\n    vec2 param = _9327;\n    vec2 param_1 = vec2(_9334.x, _9327.y);\n    float _9346 = _9322.x;\n    vec2 param_2 = vec2(_9327.x, _9334.y);\n    vec2 param_3 = _9334;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9346), mix(fa_hash21(param_2), fa_hash21(param_3), _9346), _9322.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9389 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9389 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9397 = xz * 3.0;\n    vec2 _9403 = mod(floor(_9397), vec2(3840.0));\n    vec2 param = _9403 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9421 = fract(_9397) - vec2(0.5);\n    vec2 param_1 = _9403 + vec2(3.0);\n    vec2 param_2 = _9403 + vec2(29.0);\n    vec2 _9439 = _9421 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9403 + vec2(17.0);\n    float _9451 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9454 = length(_9439);\n    float _9459 = _9454 - (_9451 * 0.3499999940395355224609375);\n    return (_9439 / vec2(max(_9454, 9.9999997473787516355514526367188e-05))) * ((sin(_9459 * 70.0) * (((1.0 - _9451) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9459)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9421.x), abs(_9421.y))))) * _9389);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9713 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9713;\n    float _9717 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9717;\n    float _9721 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9721;\n    if (((_9713 <= 0.0) && (_9717 <= 0.0)) && (_9721 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9739 = 1.0 - fa_shelter(param);\n    float _9741 = wet;\n    float _9742 = _9741 * _9739;\n    wet = _9742;\n    float _9744 = snow;\n    float _9745 = _9744 * _9739;\n    snow = _9745;\n    float _9747 = pud;\n    float _9748 = _9747 * _9739;\n    pud = _9748;\n    if (((_9742 <= 0.0) && (_9745 <= 0.0)) && (_9748 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9763 = s.normal;\n    float _9767 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9763).y);\n    float _9770 = s.metallic;\n    float _9772 = 1.0 - clamp(_9770, 0.0, 1.0);\n    float _9776 = 1.0 - _9767;\n    float _9777 = wet * _9776;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9777) * _9772));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9777);\n    float _9800 = (0.300000011920928955078125 * _9777) * _9772;\n    if (_9800 > s.clearcoat)\n    {\n        s.clearcoat = _9800;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9813;\n    if (pud > 0.0)\n    {\n        _9813 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9813 = 0.0;\n    }\n    if (_9813 > 0.0)\n    {\n        vec2 _9831 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9831 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9831 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9864 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9813) * _9776;\n        if (_9864 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9864));\n            float _9879 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9879 > 0.0)\n            {\n                vec2 param_5 = _9831;\n                float param_6 = _9879;\n                float param_7 = fa_footprint;\n                vec2 _9891 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9891.x, 0.0, _9891.y) * _9864);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9864));\n            s.metallic *= (1.0 - _9864);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9864);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9864);\n            s.clearcoat = max(s.clearcoat, _9864);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9767 * 0.949999988079071044921875));\n    s.metallic *= _9776;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9767);\n    s.clearcoat *= _9776;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5576 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5584 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5587 = int(_5576);\n    int _5590 = int(_5584);\n    float _5600 = _5584 - float(_5590);\n    int _5655 = (_5587 * 9) + _5590;\n    int _5675 = ((_5587 + 1) * 9) + _5590;\n    return mix(mix(_5651[_5655], _5651[_5655 + 1], _5600), mix(_5651[_5675], _5651[_5675 + 1], _5600), _5576 - float(_5587));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12046 = false;\n    float _12047 = 1.0;\n    float _12048 = 1.0;\n    float _12049 = 1.0;\n    float _12050 = 0.0;\n    float _12051 = 0.0;\n    float _12052 = 0.0;\n    float _12053 = 0.0;\n    float _12055 = 1.0;\n    bool _12056 = false;\n    vec3 _12057 = vec3(0.0);\n    float _12058 = 1.0;\n    float _12059 = 1.0;\n    float _12060 = 1.0;\n    float _12061 = 0.0;\n    float _12062 = 0.0;\n    vec3 _12063 = vec3(1.0, 0.0, 0.0);\n    vec3 _12064 = vec3(0.0, 0.0, 1.0);\n    float _12065 = 1.0;\n    float _12066 = 1.0;\n    bool _12067 = false;\n    float _12068 = 0.0;\n    vec3 _12069 = vec3(1.0, 0.0, 0.0);\n    float _12070 = 0.0;\n    float _12071 = 0.0;\n    vec3 _12072 = vec3(1.0);\n    float _12073 = 0.0;\n    float _5734 = clamp(s.specular, 0.0, 1.0);\n    float _5738 = clamp(s.ior, 1.0, 3.0);\n    bool _5743 = (_5734 != 1.0) || (_5738 != 1.5);\n    bool _5751;\n    if (!_5743)\n    {\n        _5751 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5751 = _5743;\n    }\n    if (_5751)\n    {\n        float _5759 = (_5738 - 1.0) / (_5738 + 1.0);\n        f0 = mix(min(vec3(_5759 * _5759) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5734, s.albedo, vec3(metallic));\n        _12047 = mix(_5734, 1.0, metallic);\n        _12046 = true;\n    }\n    float _5786 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5786 > 0.0)\n    {\n        float _5794 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12050 = _5786;\n        _12051 = _5794;\n        float _5801 = _5794 * _5794;\n        _12052 = _5801;\n        _12053 = _5801 * _5801;\n        float _5813 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12055 = _5813;\n        _12048 = 1.0 - (_5786 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5813, 0.0, 1.0), 5.0))));\n        _12046 = true;\n    }\n    vec3 _5832 = max(s.sheen_color, vec3(0.0));\n    float _5841 = max(_5832.x, max(_5832.y, _5832.z));\n    if (_5841 > 0.0)\n    {\n        float _5849 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12056 = true;\n        _12057 = _5832;\n        _12058 = _5849;\n        _12059 = _5849 * _5849;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5849;\n        float _5866 = fa_sheen_albedo(param, param_1);\n        _12061 = _5866;\n        _12060 = 1.0 - min(_5841 * _5866, 1.0);\n        _12046 = true;\n    }\n    _12049 = _12048 * _12060;\n    float _5885 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5885 != 0.0)\n    {\n        vec3 _5900 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5900;\n        if (dot(_5900, _5900) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5912 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5912.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5912.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5912.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5916 = t;\n        vec3 _5917 = normalize(_5916);\n        t = _5917;\n        vec3 _5942 = normalize((_5917 * cos(s.anisotropy_rotation)) + ((cross(n, _5917) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12063 = _5942;\n        _12064 = cross(n, _5942);\n        float _5952 = roughness * roughness;\n        float _5958 = mix(_5952, 1.0, _5885 * _5885);\n        bool _5960 = _5885 > 0.0;\n        _12065 = _5960 ? _5958 : _5952;\n        _12066 = _5960 ? _5952 : _5958;\n        _12062 = _5885;\n        _12046 = true;\n    }\n    float _5977 = clamp(s.hair, 0.0, 1.0);\n    if (_5977 > 0.0)\n    {\n        vec3 _5992 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5992;\n        if (dot(_5992, _5992) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6003 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6003.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6003.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6003.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6007 = t_1;\n        vec3 _6008 = normalize(_6007);\n        t_1 = _6008;\n        vec3 _6017 = cross(n, _6008) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12069 = normalize((t_1 * s.hair_flow.x) + (_6017 * s.hair_flow.y));\n        }\n        else\n        {\n            _12069 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6017 * sin(s.anisotropy_rotation)));\n        }\n        _12067 = true;\n        _12068 = _5977;\n        _12070 = clamp(s.hair_shift, -1.0, 1.0);\n        _12071 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12072 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12073 = clamp(s.hair_wrap, 0.0, 1.0) * _5977;\n        _12046 = true;\n    }\n    return FaLayers(_12046, _12047, _12048, _12049, _12050, _12051, _12052, _12053, i.world_normal, _12055, _12056, _12057, _12058, _12059, _12060, _12061, _12062, _12063, _12064, _12065, _12066, _12067, _12068, _12069, _12070, _12071, _12072, _12073);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4734 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4734;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5387 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5392 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5387 > 0.0005000000237487256526947021484375)\n    {\n        if (_5392)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5387;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5387;\n        }\n    }\n    bool _5443 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5443)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5474 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5474)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5392 || _5443) || _5474)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4754 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4757 = _4754.x;\n    float _4759 = _4754.z;\n    vec2 e = vec2(_4757, _4759);\n    if (_4754.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4759)) * ((_4757 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4757)) * ((_4759 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _9979 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _9984 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _9989 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _9994 = fa_light_texel(param_3);\n    bool _9997 = _9994.z < 0.5;\n    bool _10005;\n    if (!_9997)\n    {\n        _10005 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10005 = _9997;\n    }\n    if (_10005)\n    {\n        return vec3(0.0);\n    }\n    float _10012 = max(_9979.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10015 = _9984.xyz;\n    vec3 _10019 = _9979.xyz;\n    vec3 _10023 = (fa_world_pos - _10019) / vec3(_10012);\n    vec3 _10032 = min(_10023 + vec3(0.5), (_10015 - vec3(0.5)) - _10023);\n    float _10041 = min(_10032.x, min(_10032.y, _10032.z));\n    if (!(_10041 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10056 = _10015 - vec3(1.0);\n    vec3 _10057 = clamp(_10023, vec3(0.0), _10056);\n    vec3 _10065 = min(floor(_10057), max(_10015 - vec3(2.0), vec3(0.0)));\n    vec3 _10069 = _10057 - _10065;\n    vec3 _10080 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10012));\n    int _10085 = int(_9989.y + 0.5);\n    float _10090 = 0.3257350027561187744140625 * n.y;\n    float _10094 = 0.3257350027561187744140625 * n.z;\n    float _10098 = 0.3257350027561187744140625 * n.x;\n    float _10105 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10112 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10121 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10128 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10141 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10148 = 8 + int(_9994.w);\n    float _10175;\n    float _10188;\n    float _10202;\n    for (int k = 0; k < _10148; k++)\n    {\n        float _10161 = float(k & 1);\n        float _10165 = float((k >> 1) & 1);\n        float _10169 = float((k >> 2) & 1);\n        if (_10161 > 0.5)\n        {\n            _10175 = _10069.x;\n        }\n        else\n        {\n            _10175 = 1.0 - _10069.x;\n        }\n        if (_10165 > 0.5)\n        {\n            _10188 = _10069.y;\n        }\n        else\n        {\n            _10188 = 1.0 - _10069.y;\n        }\n        if (_10169 > 0.5)\n        {\n            _10202 = _10069.z;\n        }\n        else\n        {\n            _10202 = 1.0 - _10069.z;\n        }\n        float _10212 = (_10175 * _10188) * _10202;\n        if (!(_10212 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10225 = min(_10065 + vec3(_10161, _10165, _10169), _10056);\n        int _10245 = int(((_9989.x + _10225.x) + (_9984.x * (_10225.y + (_9984.y * _10225.z)))) + 0.5);\n        vec2 _10259 = vec2(float(_10245 % _10085) * 10.0, 1024.0 + (float(_10245 / _10085) * 11.0));\n        vec2 param_4 = _10259 + vec2(9.5, 10.5);\n        vec4 _10267 = fa_gi_fetch(param_4);\n        bool _10270 = _10267.y < 0.5;\n        bool _10279;\n        if (!_10270)\n        {\n            _10279 = _10267.x > _9994.y;\n        }\n        else\n        {\n            _10279 = _10270;\n        }\n        if (_10279)\n        {\n            continue;\n        }\n        vec3 _10291 = _10080 - (_10019 + (_10225 * _10012));\n        float _10294 = length(_10291);\n        vec3 _10300 = _10291 / vec3(max(_10294, 9.9999997473787516355514526367188e-05));\n        float _10310 = max(9.9999997473787516355514526367188e-05, (dot(-_10300, n) + 1.0) * 0.5);\n        float w = _10212 * (_10310 * _10310);\n        vec3 param_5 = _10300;\n        vec2 param_6 = (_10259 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10329 = fa_gi_fetch(param_6);\n        float _10336 = _10294 / max(_9989.z, 9.9999997473787516355514526367188e-05);\n        float _10339 = _10329.x;\n        if (_10336 > _10339)\n        {\n            float _10352 = max(_10329.y - (_10339 * _10339), 0.0);\n            float _10357 = _10336 - _10339;\n            float _10366 = _10352 / max(_10352 + (_10357 * _10357), 9.9999999600419720025001879548654e-13);\n            w *= ((_10366 * _10366) * _10366);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10259 + vec2(0.5, 10.5);\n        vec2 param_8 = _10259 + vec2(1.5, 10.5);\n        vec2 param_9 = _10259 + vec2(2.5, 10.5);\n        vec2 param_10 = _10259 + vec2(3.5, 10.5);\n        vec2 param_11 = _10259 + vec2(4.5, 10.5);\n        vec2 param_12 = _10259 + vec2(5.5, 10.5);\n        vec2 param_13 = _10259 + vec2(6.5, 10.5);\n        vec2 param_14 = _10259 + vec2(7.5, 10.5);\n        vec2 param_15 = _10259 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10090)) + (fa_gi_fetch(param_9).xyz * _10094)) + (fa_gi_fetch(param_10).xyz * _10098)) + (fa_gi_fetch(param_11).xyz * _10105)) + (fa_gi_fetch(param_12).xyz * _10112)) + (fa_gi_fetch(param_13).xyz * _10121)) + (fa_gi_fetch(param_14).xyz * _10128)) + (fa_gi_fetch(param_15).xyz * _10141)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10041 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10490;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10490 = _9994.x;\n    }\n    else\n    {\n        _10490 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_9989.w * _10490);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10511 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10519;\n    if (_10511)\n    {\n        _10519 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10519 = _10511;\n    }\n    vec4 _10520;\n    if (_10519)\n    {\n        _10520 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10520 = fa_mesh_fs_params[0];\n    }\n    vec3 _10532 = normalize(_10520.xyz - fa_world_pos);\n    int _10537 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10542 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10542) && (k < 8); k++)\n    {\n        int param = _10537 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10532;\n        vec3 _10567 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10572 = param_3 * left;\n        acc += (_10567 * _10572);\n        left -= _10572;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10601 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10601;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10643 = vec4(fa_world_pos, 1.0);\n        vec2 _10662 = vec2(dot(fa_mesh_fs_params[26], _10643), dot(fa_mesh_fs_params[27], _10643)) / vec2(max(dot(fa_mesh_fs_params[28], _10643), 9.9999997473787516355514526367188e-05));\n        float _10671;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10671 = (_10662.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10671 = 0.5 - (_10662.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10662.x * 0.5) + 0.5, _10671) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7564;\n    if (fa_lm.z > 0.5)\n    {\n        _7564 = 0.0;\n    }\n    else\n    {\n        _7564 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7575 = _7564 < 1.0;\n    bool _7581;\n    if (_7575)\n    {\n        int param = li;\n        _7581 = fa_light_baked(param);\n    }\n    else\n    {\n        _7581 = _7575;\n    }\n    return _7581 ? _7564 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7795 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7801;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7801 = normalize(_7795);\n    }\n    else\n    {\n        _7801 = normalize(_7795 - world_pos);\n    }\n    vec3 _7816;\n    if (dot(gn, _7801) < 0.0)\n    {\n        _7816 = -gn;\n    }\n    else\n    {\n        _7816 = gn;\n    }\n    return _7816;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _923 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _936 = (c - (ru * hx)) - p;\n        vec3 _942 = ru * (2.0 * hx);\n        float _948 = max(dot(_942, _942), 9.9999999392252902907785028219223e-09);\n        float _952 = dot(_936, _942);\n        float t = clamp((-_952) / _948, 0.0, 1.0);\n        if (_923)\n        {\n            float _967 = dot(r, _942);\n            float _973 = _948 - (_967 * _967);\n            if (abs(_973) > (9.9999997473787516355514526367188e-06 * _948))\n            {\n                t = clamp(((dot(r, _936) * _967) - _952) / _973, 0.0, 1.0);\n            }\n        }\n        return (p + _936) + (_942 * t);\n    }\n    vec3 q = p;\n    float _1005 = dot(r, axis);\n    bool _1013;\n    if (_923)\n    {\n        _1013 = abs(_1005) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1013 = _923;\n    }\n    if (_1013)\n    {\n        float _1023 = dot(c - p, axis) / _1005;\n        if (_1023 > 0.0)\n        {\n            q = p + (r * _1023);\n        }\n    }\n    vec3 _1036 = q - c;\n    vec2 xy = vec2(dot(_1036, ru), dot(_1036, uu));\n    if (shape > 0.5)\n    {\n        float _1051 = length(xy);\n        if (_1051 > hx)\n        {\n            xy *= (hx / _1051);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _685 = abs(d);\n    float _687 = _685.x;\n    float _689 = _685.y;\n    bool _690 = _687 >= _689;\n    bool _698;\n    if (_690)\n    {\n        _698 = _687 >= _685.z;\n    }\n    else\n    {\n        _698 = _690;\n    }\n    int _699;\n    if (_698)\n    {\n        _699 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _713;\n        if (_689 >= _685.z)\n        {\n            _713 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _713 = (d.z > 0.0) ? 4 : 5;\n        }\n        _699 = _713;\n    }\n    return _699;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _843 = dot(d, right);\n    float _847 = dot(d, up);\n    float _858;\n    if (((_843 * _843) + (_847 * _847)) > 1.0000000133514319600180897396058e-10)\n    {\n        _858 = atan(_847, _843) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _858 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_858 - floor(_858)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1089 = fa_light_base(param);\n    bool _1093 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1089;\n    vec4 _1097 = fa_light_texel(param_1);\n    int param_2 = _1089 + 1;\n    vec4 _1102 = fa_light_texel(param_2);\n    float _1105 = _1102.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1117 = _1093 && (_1105 > 2.5);\n    fa_light_is_area = _1117;\n    bool _1119 = _1105 < 0.5;\n    vec3 l;\n    if (_1119)\n    {\n        l = normalize(_1097.xyz);\n        if (_1093)\n        {\n            int param_3 = _1089 + 6;\n            vec4 _1133 = fa_light_texel(param_3);\n            if (_1133.z > 0.5)\n            {\n                int param_4 = _1089 + 4;\n                vec4 _1143 = fa_light_texel(param_4);\n                int param_5 = _1089 + 5;\n                vec4 _1148 = fa_light_texel(param_5);\n                vec2 param_6 = _1133.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1143.xyz) * _1143.w, (-dot(world_pos, _1148.xyz)) * _1148.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1178 = _1097.xyz;\n        vec3 _1180 = _1178 - world_pos;\n        vec3 to_light = _1180;\n        float _1183 = length(_1180);\n        float reach = _1183;\n        bool front = true;\n        if (_1117)\n        {\n            int param_8 = _1089 + 7;\n            reach = max(_1183 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1089 + 4;\n            vec4 _1207 = fa_light_texel(param_9);\n            int param_10 = _1089 + 5;\n            vec4 _1212 = fa_light_texel(param_10);\n            int param_11 = _1089 + 6;\n            vec4 _1217 = fa_light_texel(param_11);\n            float _1218 = _1217.w;\n            int param_12 = _1089 + 2;\n            vec3 _1225 = normalize(fa_light_texel(param_12).xyz);\n            bool _1227 = _1218 > 1.5;\n            bool _1235;\n            if (!_1227)\n            {\n                _1235 = dot(_1225, to_light) < 0.0;\n            }\n            else\n            {\n                _1235 = _1227;\n            }\n            front = _1235;\n            vec3 r = vec3(0.0);\n            bool _1242 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1253;\n            if (_1242)\n            {\n                _1253 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1253 = _1242;\n            }\n            vec4 _1254;\n            if (_1253)\n            {\n                _1254 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1254 = fa_mesh_fs_params[0];\n            }\n            vec3 _1267 = _1254.xyz - world_pos;\n            bool _1271 = dot(n, n) > 0.5;\n            bool _1279;\n            if (_1271)\n            {\n                _1279 = dot(_1267, _1267) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1279 = _1271;\n            }\n            if (_1279)\n            {\n                r = reflect(-normalize(_1267), normalize(n));\n            }\n            vec3 param_13 = _1178;\n            vec3 param_14 = _1225;\n            vec3 param_15 = _1207.xyz;\n            vec3 param_16 = _1212.xyz;\n            float param_17 = _1207.w;\n            float param_18 = _1212.w;\n            float param_19 = _1218;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1315 = length(to_light);\n        dist = _1315;\n        l = to_light / vec3(max(_1315, 9.9999997473787516355514526367188e-05));\n        float _1329 = reach / max(_1097.w, 0.001000000047497451305389404296875);\n        float _1335 = clamp(1.0 - (_1329 * _1329), 0.0, 1.0);\n        float _1337;\n        if (front)\n        {\n            _1337 = _1335 * _1335;\n        }\n        else\n        {\n            _1337 = 0.0;\n        }\n        atten = _1337;\n        bool _1348 = _1105 < 2.5;\n        if ((_1105 > 1.5) && _1348)\n        {\n            int param_22 = _1089 + 2;\n            vec4 _1356 = fa_light_texel(param_22);\n            float _1366 = _1356.w;\n            int param_23 = _1089 + 3;\n            vec4 _1371 = fa_light_texel(param_23);\n            float _1372 = _1371.x;\n            float cos_inner = _1372;\n            if (_1372 > 1.5)\n            {\n                cos_inner = mix(_1366, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1366, cos_inner, dot(-l, normalize(_1356.xyz)));\n        }\n        if (_1093 && (_1105 < 1.5))\n        {\n            int param_24 = _1089 + 6;\n            vec4 _1396 = fa_light_texel(param_24);\n            if (_1396.z > 0.5)\n            {\n                vec3 _1404 = -to_light;\n                int param_25 = _1089 + 4;\n                int param_26 = _1089 + 5;\n                vec3 _1418 = fa_light_texel(param_25).xyz;\n                vec3 _1422 = fa_light_texel(param_26).xyz;\n                vec3 _1431 = vec3(dot(_1404, _1418), dot(_1404, _1422), dot(_1404, cross(_1418, _1422)));\n                vec3 param_27 = _1431;\n                int _1435 = fa_cube_face(param_27);\n                int param_28 = _1435;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1462 = vec2(dot(_1431, cross(param_29, param_30)), dot(_1431, param_30)) / vec2(max(dot(_1431, param_29), 9.9999997473787516355514526367188e-05));\n                int _1466 = _1435 / 3;\n                vec2 param_31 = _1396.xy + (vec2(float(_1435 - (_1466 * 3)), float(_1466)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1462.x), 0.5 - (0.5 * _1462.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1089 + 7;\n            vec4 _1496 = fa_light_texel(param_33);\n            if (_1496.z > 0.5)\n            {\n                int param_34 = _1089 + 2;\n                int param_35 = _1089 + 4;\n                int param_36 = _1089 + 5;\n                vec2 param_37 = _1496.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1093 && _1348)\n            {\n                int param_42 = _1089 + 6;\n                vec4 _1543 = fa_light_texel(param_42);\n                int param_43 = _1089 + 7;\n                vec4 _1548 = fa_light_texel(param_43);\n                bool _1551 = _1543.z > 0.5;\n                bool _1558;\n                if (!_1551)\n                {\n                    _1558 = _1548.z > 0.5;\n                }\n                else\n                {\n                    _1558 = _1551;\n                }\n                if (_1558)\n                {\n                    int param_44 = _1089 + 2;\n                    vec4 _1565 = fa_light_texel(param_44);\n                    vec3 _1569 = normalize(_1565.xyz);\n                    int param_45 = _1089 + 4;\n                    vec4 _1574 = fa_light_texel(param_45);\n                    int param_46 = _1089 + 5;\n                    vec4 _1579 = fa_light_texel(param_46);\n                    if (_1551)\n                    {\n                        vec3 _1587 = -to_light;\n                        float _1594 = _1565.w;\n                        float _1610 = 0.5 / max(dot(_1587, _1569) * (sqrt(max(1.0 - (_1594 * _1594), 0.0)) / max(_1594, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1543.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1587, _1574.xyz) * _1610), 0.5 - (dot(_1587, _1579.xyz) * _1610));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1548.z > 0.5)\n                    {\n                        vec2 param_49 = _1548.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1569;\n                        vec3 param_52 = _1574.xyz;\n                        vec3 param_53 = _1579.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12034 = _1102.xyz * atten;\n    if (_1093)\n    {\n        _12034 *= fa_light_tint;\n    }\n    int _1679;\n    if (_1119)\n    {\n        _1679 = 0;\n    }\n    else\n    {\n        _1679 = ((_1105 > 1.5) && (_1105 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12034, atten, 1.0, dist, _1679);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2423;\n    if (i == 0)\n    {\n        _2423 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2439;\n        if (i == 1)\n        {\n            _2439 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2447;\n            if (i == 2)\n            {\n                _2447 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2447 = fa_shadows[24].w;\n            }\n            _2439 = _2447;\n        }\n        _2423 = _2439;\n    }\n    return _2423;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nbool fa_vsm_page_at(int level, vec3 world, vec3 n, vec3 l, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int param = level;\n    vec4 _2880 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _2884 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _2888 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _2891 = fa_vsm_texel(param_3);\n    float _2896 = exp2(float(level));\n    vec3 _2901 = _2884.xyz;\n    vec3 _2905 = _2888.xyz;\n    vec2 _2909 = _2880.xy;\n    vec2 _2912 = vec2(0.125 * _2896);\n    vec2 _2914 = floor((vec2(dot(world, _2901), dot(world, _2905)) - _2909) / _2912);\n    float _2916 = _2914.x;\n    bool _2917 = _2916 < 0.0;\n    bool _2924;\n    if (!_2917)\n    {\n        _2924 = _2914.y < 0.0;\n    }\n    else\n    {\n        _2924 = _2917;\n    }\n    bool _2931;\n    if (!_2924)\n    {\n        _2931 = _2916 >= 64.0;\n    }\n    else\n    {\n        _2931 = _2924;\n    }\n    bool _2938;\n    if (!_2931)\n    {\n        _2938 = _2914.y >= 64.0;\n    }\n    else\n    {\n        _2938 = _2931;\n    }\n    if (_2938)\n    {\n        return false;\n    }\n    ivec2 _2952 = (ivec2(_2880.zw + vec2(0.5)) + ivec2(_2914)) & ivec2(63);\n    int _2960 = (_2952.y * 64) + _2952.x;\n    int param_4 = (1024 * (1 + level)) + (_2960 >> 2);\n    vec4 _2970 = fa_vsm_texel(param_4);\n    int _2973 = _2960 & 3;\n    float _2977;\n    if (_2973 == 0)\n    {\n        _2977 = _2970.x;\n    }\n    else\n    {\n        float _2985;\n        if (_2973 == 1)\n        {\n            _2985 = _2970.y;\n        }\n        else\n        {\n            float _2993;\n            if (_2973 == 2)\n            {\n                _2993 = _2970.z;\n            }\n            else\n            {\n                _2993 = _2970.w;\n            }\n            _2985 = _2993;\n        }\n        _2977 = _2985;\n    }\n    if (_2977 < 0.5)\n    {\n        return false;\n    }\n    float _3013 = float(_2977 > 8191.5);\n    int _3022 = int((_2977 - (_3013 * 8192.0)) + 0.5) - 1;\n    int _3027 = int(_2891.w + 0.5);\n    int param_5 = 16;\n    vec4 _3030 = fa_vsm_texel(param_5);\n    float _3034 = _2896 * 0.0009765625;\n    float _3039 = clamp(dot(n, l), 0.0, 1.0);\n    float _3045 = sqrt(1.0 - (_3039 * _3039));\n    float _3051 = min(_3045 / max(_3039, 0.20000000298023223876953125), 4.0);\n    float _3056;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3056 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3056 = _2896 * 0.00146484375;\n    }\n    vec3 _3072 = world + (n * (_3056 * _3045));\n    int _3102 = _3022 / _3027;\n    vec2 _3118 = (vec2(float(_3022 - (_3102 * _3027)), float(_3102)) * 136.0) + vec2(4.0, 4.0 + _3030.w);\n    vec2 _3123 = _3030.xy;\n    uv = (_3118 + clamp((((vec2(dot(_3072, _2901), dot(_3072, _2905)) - _2909) / _2912) - _2914) * 128.0, vec2(-4.0), vec2(132.0))) / _3123;\n    rect = vec4((_3118 - vec2(3.5)) / _3123, (_3118 + vec2(131.5)) / _3123);\n    float _3147 = max(_3030.z, 0.001000000047497451305389404296875);\n    float _3152;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3152 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3152 = _2896 * 0.00146484375;\n    }\n    z = vec4(clamp((dot(_3072, _2891.xyz) - _2884.w) * _2888.w, 0.0, 1.0) - ((_3152 * (1.0 + (0.5 * _3051))) / _3147), _3034, _3147, ((_3034 * min(_3051, 3.0)) * 0.5) / _3147);\n    fa_vsm_fresh = _3013;\n    return true;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2731 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2736 = clamp(dot(n, l), 0.0, 1.0);\n    float _2742 = sqrt(1.0 - (_2736 * _2736));\n    float _2750 = min(_2742 / max(_2736, 0.20000000298023223876953125), 4.0);\n    float _2755;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2755 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2755 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2780 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2755 * _2742)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2780.xy;\n    z = vec4(0.0);\n    float _2788 = _2780.x;\n    bool _2791 = _2788 < rect.x;\n    bool _2800;\n    if (!_2791)\n    {\n        _2800 = _2788 > rect.z;\n    }\n    else\n    {\n        _2800 = _2791;\n    }\n    bool _2809;\n    if (!_2800)\n    {\n        _2809 = _2780.y < rect.y;\n    }\n    else\n    {\n        _2809 = _2800;\n    }\n    bool _2818;\n    if (!_2809)\n    {\n        _2818 = _2780.y > rect.w;\n    }\n    else\n    {\n        _2818 = _2809;\n    }\n    bool _2825;\n    if (!_2818)\n    {\n        _2825 = _2780.z > 1.0;\n    }\n    else\n    {\n        _2825 = _2818;\n    }\n    if (_2825)\n    {\n        return false;\n    }\n    float _2834;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2834 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2834 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2780.z - ((_2834 * (1.0 + (0.5 * _2750))) / _2731), fa_shadows[ci * 1 + 20].x, _2731, ((fa_shadows[ci * 1 + 20].x * min(_2750, 3.0)) * 0.5) / _2731);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2480 = fa_shadow_depth(param, param_1);\n    float _2484;\n    if (conv.x < 0.5)\n    {\n        _2484 = _2480;\n    }\n    else\n    {\n        _2484 = (conv.y * conv.z) / (conv.z - (_2480 * (conv.z - conv.y)));\n    }\n    return _2484;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2384;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2384 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2384 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2384, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2530 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2536 = vec2(cos(_2530), sin(_2530));\n    vec2 dir = _2536;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2545;\n        if (k < 0.0)\n        {\n            _2545 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2545 = k;\n        }\n        float _2568 = clamp((_2545 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2586 = sqrt((float(i) + 0.5) * 0.0625) * _2568;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2586));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2600 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2600 < (zr - (_2586 * plane)))\n            {\n                sum += _2600;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2628 = sum / cnt;\n        float _2638;\n        if (k < 0.0)\n        {\n            _2638 = (-k) / max(_2628, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2638 = k;\n        }\n        fa_shadow_want = ((max(zr - _2628, 0.0) * unit) * _2638) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2536;\n    }\n    float lit = 0.0;\n    int _2666 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2666; i_1++)\n    {\n        float _2685 = sqrt((float(i_1) + 0.5) / float(_2666)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2685));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2685 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2666);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3517 = int(fa_shadows[25].x + 0.5);\n    if (_3517 < 1)\n    {\n        return 1.0;\n    }\n    bool _3526 = fa_shadows[29].y > 0.5;\n    float _3536 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3539;\n    if (_3526)\n    {\n        _3539 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3517 - 1;\n        _3539 = fa_shadow_split_at(param);\n    }\n    if (_3536 > _3539)\n    {\n        return 1.0;\n    }\n    int _3561 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3526)\n    {\n        int param_1 = 15;\n        vec4 _3573 = fa_vsm_texel(param_1);\n        int _3578 = int(_3573.w + 0.5);\n        float _3593 = log2(max(((_3573.x * _3536) + _3573.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3573.z;\n        int _3598 = clamp(int(floor(_3593)), 0, _3578);\n        own = _3598;\n        if (((fa_shadows[25].y > 0.0) && (_3593 > 0.0)) && (_3598 < _3578))\n        {\n            t = clamp((fract(_3593) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3623 = (_3561 == 2) && (own < _3578);\n        wide = _3623;\n        int _3625;\n        if (_3623)\n        {\n            _3625 = min((own + 2), _3578);\n        }\n        else\n        {\n            _3625 = own;\n        }\n        m = _3625;\n        end = _3578 + 1;\n        tries = _3578 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3641 = _3517 > 1;\n        bool _3648;\n        if (_3641)\n        {\n            _3648 = _3536 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3648 = _3641;\n        }\n        if (_3648)\n        {\n            m = 1;\n        }\n        bool _3652 = _3517 > 2;\n        bool _3659;\n        if (_3652)\n        {\n            _3659 = _3536 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3659 = _3652;\n        }\n        if (_3659)\n        {\n            m = 2;\n        }\n        bool _3663 = _3517 > 3;\n        bool _3670;\n        if (_3663)\n        {\n            _3670 = _3536 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3670 = _3663;\n        }\n        if (_3670)\n        {\n            m = 3;\n        }\n        int _3674 = min(_3517, 4);\n        end = _3674;\n        tries = _3674;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _3826;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        if (_3526)\n        {\n            int param_2 = m;\n            vec3 param_3 = world;\n            vec3 param_4 = n;\n            vec3 param_5 = l;\n            bool _3713 = fa_vsm_page_at(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n            uv = param_6;\n            rect = param_7;\n            z = param_8;\n            has = _3713;\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3729 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3729;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3561;\n            float param_25 = fa_shadows[25].w;\n            float _3763 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3763;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3772 = (v >= 0.0) && (v < 1.0);\n            bool _3783;\n            if (_3772)\n            {\n                _3783 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3783 = _3772;\n            }\n            if (!_3783)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            m++;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3526)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3826 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3826 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _3845 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3826, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3536 - (fa_shadow_split_at(param_28) - _3845)) / _3845, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3526)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3526)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3894 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3536 - (fa_shadows[24].x - _3894)) / _3894, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3915;\n        if ((found + 1) < _3517)\n        {\n            _3915 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3915 = 1.0;\n        }\n        s = mix(s, _3915, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4084 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4090;\n    if (_4084)\n    {\n        _4090 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4090 = _4084;\n    }\n    if (_4090)\n    {\n        float _4104 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4112 = vec4(fa_world_pos, 1.0);\n        float _4118 = dot(fa_mesh_fs_params[28], _4112);\n        if (_4118 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4137 = vec2(dot(fa_mesh_fs_params[26], _4112), dot(fa_mesh_fs_params[27], _4112)) / vec2(_4118);\n            float _4142 = (_4137.x * 0.5) + 0.5;\n            float _4146;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4146 = (_4137.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4146 = 0.5 - (_4137.y * 0.5);\n            }\n            bool _4162 = _4142 >= 0.0;\n            bool _4168;\n            if (_4162)\n            {\n                _4168 = _4142 < 1.0;\n            }\n            else\n            {\n                _4168 = _4162;\n            }\n            bool _4174;\n            if (_4168)\n            {\n                _4174 = _4146 >= 0.0;\n            }\n            else\n            {\n                _4174 = _4168;\n            }\n            bool _4180;\n            if (_4174)\n            {\n                _4180 = _4146 < 1.0;\n            }\n            else\n            {\n                _4180 = _4174;\n            }\n            if (_4180)\n            {\n                vec4 _4205 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4142, _4146) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4208 = _4205.w > 0.5;\n                bool _4224;\n                if (_4208)\n                {\n                    _4224 = abs(_4104 - _4205.x) <= (((0.00200000009499490261077880859375 * _4104) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4224 = _4208;\n                }\n                if (_4224)\n                {\n                    rt_hit = true;\n                    rt_vis = _4205.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4231 = !rt_hit;\n    bool _4238;\n    if (!_4231)\n    {\n        _4238 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4238 = _4231;\n    }\n    if (_4238)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4247 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4247;\n    }\n    if (rt_hit)\n    {\n        float _4254;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4254 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4254 = rt_vis;\n        }\n        return _4254;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4277 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4280 = _4277.w > 0.5;\n    bool _4290;\n    if (_4280)\n    {\n        _4290 = abs(d - _4277.x) <= tol;\n    }\n    else\n    {\n        _4290 = _4280;\n    }\n    if (_4290)\n    {\n        best = min(best, mod(floor(_4277.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3197 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3204;\n    if (!_3197)\n    {\n        _3204 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3204 = _3197;\n    }\n    if (_3204)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3217 = fa_light_texel(param);\n    float _3218 = _3217.x;\n    if (_3218 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3227 = int(_3218 + 0.5);\n    int param_1 = _3227;\n    vec4 _3231 = fa_light_texel(param_1);\n    int param_2 = _3227 + 1;\n    vec4 _3236 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3239 = _3231.y;\n    if (_3239 > 0.0)\n    {\n        float _3256 = 1.0 - smoothstep(0.75 * _3239, _3239, length(world - fa_shadows[27].xyz));\n        fade = _3256;\n        if (_3256 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3231.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3280 = (_3227 + 2) + (face * 6);\n    int param_4 = _3280;\n    int param_5 = _3280 + 1;\n    int param_6 = _3280 + 3;\n    vec4 _3294 = fa_light_texel(param_6);\n    int param_7 = _3280 + 4;\n    vec4 _3299 = fa_light_texel(param_7);\n    int param_8 = _3280 + 5;\n    vec4 _3304 = fa_light_texel(param_8);\n    float _3316 = _3304.x * max(dot(_3294, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3321 = clamp(dot(n, l), 0.0, 1.0);\n    float _3344 = clamp(dot(n, _3294.xyz), -1.0, 1.0);\n    float _3363 = min(sqrt(1.0 - (_3344 * _3344)) / max(abs(dot(n, world - lpos)) / max(dot(_3294, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3366 = _3236.y;\n    float _3368;\n    if (_3366 > 0.0)\n    {\n        _3368 = _3366;\n    }\n    else\n    {\n        _3368 = 1.5 * _3316;\n    }\n    vec4 _3388 = vec4(world + (n * (_3368 * sqrt(1.0 - (_3321 * _3321)))), 1.0);\n    float _3392 = dot(_3294, _3388);\n    float _3395 = _3304.y;\n    if (_3392 < _3395)\n    {\n        return 1.0;\n    }\n    vec2 _3410 = vec2(dot(fa_light_texel(param_4), _3388), dot(fa_light_texel(param_5), _3388)) / vec2(_3392);\n    float _3412 = _3410.x;\n    bool _3415 = _3412 < _3299.x;\n    bool _3424;\n    if (!_3415)\n    {\n        _3424 = _3412 > _3299.z;\n    }\n    else\n    {\n        _3424 = _3415;\n    }\n    bool _3433;\n    if (!_3424)\n    {\n        _3433 = _3410.y < _3299.y;\n    }\n    else\n    {\n        _3433 = _3424;\n    }\n    bool _3442;\n    if (!_3433)\n    {\n        _3442 = _3410.y > _3299.w;\n    }\n    else\n    {\n        _3442 = _3433;\n    }\n    if (_3442)\n    {\n        return 1.0;\n    }\n    float _3448 = _3236.x;\n    float _3450;\n    if (_3448 > 0.0)\n    {\n        _3450 = _3448;\n    }\n    else\n    {\n        _3450 = 1.5 * _3316;\n    }\n    vec2 param_9 = _3410;\n    vec4 param_10 = _3299;\n    float param_11 = _3392 - (_3450 * (1.0 + (0.5 * _3363)));\n    float param_12 = _3316;\n    float param_13 = 1.0;\n    float param_14 = _3304.z * 0.25;\n    float param_15 = (_3316 * min(_3363, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3395, _3304.z);\n    int param_17 = int(_3231.z + 0.5);\n    float param_18 = _3231.w;\n    float _3501 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3501, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4310 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4316;\n    if (_4310)\n    {\n        _4316 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4316 = _4310;\n    }\n    bool _4322;\n    if (_4316)\n    {\n        _4322 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4322 = _4316;\n    }\n    if (_4322)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4334 = fa_light_texel(param);\n        float _4335 = _4334.z;\n        if (_4335 > 0.5)\n        {\n            traced = true;\n            float _4348 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4354 = ((0.00200000009499490261077880859375 * _4348) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4360 = vec4(world, 1.0);\n            float _4365 = dot(fa_mesh_fs_params[28], _4360);\n            if (_4365 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4382 = vec2(dot(fa_mesh_fs_params[26], _4360), dot(fa_mesh_fs_params[27], _4360)) / vec2(_4365);\n                float _4387 = (_4382.x * 0.5) + 0.5;\n                float _4391;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4391 = (_4382.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4391 = 0.5 - (_4382.y * 0.5);\n                }\n                bool _4407 = _4387 >= 0.0;\n                bool _4413;\n                if (_4407)\n                {\n                    _4413 = _4387 < 1.0;\n                }\n                else\n                {\n                    _4413 = _4407;\n                }\n                bool _4419;\n                if (_4413)\n                {\n                    _4419 = _4391 >= 0.0;\n                }\n                else\n                {\n                    _4419 = _4413;\n                }\n                bool _4425;\n                if (_4419)\n                {\n                    _4425 = _4391 < 1.0;\n                }\n                else\n                {\n                    _4425 = _4419;\n                }\n                if (_4425)\n                {\n                    ivec2 _4432 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4443 = clamp(ivec2(vec2(_4387, _4391) * fa_mesh_fs_params[24].zw), ivec2(0), _4432 - ivec2(1));\n                    float _4447;\n                    if (_4335 < 1.5)\n                    {\n                        _4447 = 1.0;\n                    }\n                    else\n                    {\n                        _4447 = (_4335 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4462 = texelFetch(fa_screen_tex_fa_shadow_smp, _4443, 0);\n                    bool _4465 = _4462.w > 0.5;\n                    bool _4475;\n                    if (_4465)\n                    {\n                        _4475 = abs(_4348 - _4462.x) <= _4354;\n                    }\n                    else\n                    {\n                        _4475 = _4465;\n                    }\n                    if (_4475)\n                    {\n                        best = mod(floor(_4462.z / _4447), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4443 + ivec2(-1);\n                        ivec2 param_2 = _4432;\n                        float param_3 = _4348;\n                        float param_4 = _4354;\n                        float param_5 = _4447;\n                        float param_6 = best;\n                        float _4500 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4500;\n                        ivec2 param_7 = _4443 + ivec2(0, -1);\n                        ivec2 param_8 = _4432;\n                        float param_9 = _4348;\n                        float param_10 = _4354;\n                        float param_11 = _4447;\n                        float param_12 = _4500;\n                        float _4515 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4515;\n                        ivec2 param_13 = _4443 + ivec2(1, -1);\n                        ivec2 param_14 = _4432;\n                        float param_15 = _4348;\n                        float param_16 = _4354;\n                        float param_17 = _4447;\n                        float param_18 = _4515;\n                        float _4530 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4530;\n                        ivec2 param_19 = _4443 + ivec2(-1, 0);\n                        ivec2 param_20 = _4432;\n                        float param_21 = _4348;\n                        float param_22 = _4354;\n                        float param_23 = _4447;\n                        float param_24 = _4530;\n                        float _4545 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4545;\n                        ivec2 param_25 = _4443 + ivec2(1, 0);\n                        ivec2 param_26 = _4432;\n                        float param_27 = _4348;\n                        float param_28 = _4354;\n                        float param_29 = _4447;\n                        float param_30 = _4545;\n                        float _4560 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4560;\n                        ivec2 param_31 = _4443 + ivec2(-1, 1);\n                        ivec2 param_32 = _4432;\n                        float param_33 = _4348;\n                        float param_34 = _4354;\n                        float param_35 = _4447;\n                        float param_36 = _4560;\n                        float _4575 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4575;\n                        ivec2 param_37 = _4443 + ivec2(0, 1);\n                        ivec2 param_38 = _4432;\n                        float param_39 = _4348;\n                        float param_40 = _4354;\n                        float param_41 = _4447;\n                        float param_42 = _4575;\n                        float _4590 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4590;\n                        ivec2 param_43 = _4443 + ivec2(1);\n                        ivec2 param_44 = _4432;\n                        float param_45 = _4348;\n                        float param_46 = _4354;\n                        float param_47 = _4447;\n                        float param_48 = _4590;\n                        float _4605 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4605;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4608 = !traced;\n    bool _4615;\n    if (!_4608)\n    {\n        _4615 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4615 = _4608;\n    }\n    if (_4615)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4628 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4628;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6762 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6769;\n    if (!_6762)\n    {\n        _6769 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6769 = _6762;\n    }\n    if (_6769)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6782 = fa_light_texel(param);\n    float _6783 = _6782.y;\n    float len = _6783;\n    if (_6783 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6793 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6801;\n    if (_6793)\n    {\n        _6801 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6801 = _6793;\n    }\n    vec4 _6802;\n    if (_6801)\n    {\n        _6802 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6802 = fa_mesh_fs_params[0];\n    }\n    float _6813 = length(world - _6802.xyz);\n    float _6822 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6813);\n    if (_6822 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6828 = len;\n    float _6831 = min(_6828, 0.89999997615814208984375 * dist);\n    len = _6831;\n    float _6836 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6813);\n    float _6841 = _6836 + (0.5 * _6831);\n    vec3 _6847 = world + (gn * _6836);\n    float _6849 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6910;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6864 = (float(k) + _6849) * 0.083333335816860198974609375;\n        vec3 _6872 = _6847 + (l * (_6864 * len));\n        vec4 _6878 = vec4(_6872, 1.0);\n        float _6883 = dot(fa_mesh_fs_params[28], _6878);\n        if (_6883 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6901 = vec2(dot(fa_mesh_fs_params[26], _6878), dot(fa_mesh_fs_params[27], _6878)) / vec2(_6883);\n        float _6905 = _6901.x * 0.5;\n        float _6906 = _6905 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6910 = (_6901.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6910 = 0.5 - (_6901.y * 0.5);\n        }\n        bool _6926 = _6906 < 0.0;\n        bool _6933;\n        if (!_6926)\n        {\n            _6933 = _6906 >= 1.0;\n        }\n        else\n        {\n            _6933 = _6926;\n        }\n        bool _6940;\n        if (!_6933)\n        {\n            _6940 = _6910 < 0.0;\n        }\n        else\n        {\n            _6940 = _6933;\n        }\n        bool _6947;\n        if (!_6940)\n        {\n            _6947 = _6910 >= 1.0;\n        }\n        else\n        {\n            _6947 = _6940;\n        }\n        if (_6947)\n        {\n            break;\n        }\n        vec4 _6971 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6906, _6910) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6971.w < 0.5)\n        {\n            continue;\n        }\n        float _6989 = (dot(fa_mesh_fs_params[29].xyz, _6872) + fa_mesh_fs_params[29].w) - _6971.x;\n        if ((_6989 > _6836) && (_6989 < _6841))\n        {\n            occ = max(occ, (1.0 - (_6864 * _6864)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6906, 0.5 - _6905), min(_6910, 1.0 - _6910))));\n        }\n    }\n    return 1.0 - (occ * _6822);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7648 = fa_baked_keep(param);\n    if (_7648 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7674 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12117 = _7674.color;\n    float _12118 = _7674.attenuation;\n    float _12119 = _7674.shadow;\n    bool _7677 = _7674.type == 0;\n    if (_7677 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7674.direction;\n        float _7688 = fa_shadow_factor(param_5, param_6);\n        _12119 = _7688;\n        _12117 *= _7688;\n    }\n    else\n    {\n        bool _7699 = _7674.type != 0;\n        bool _7705;\n        if (_7699)\n        {\n            _7705 = _12118 > 0.0;\n        }\n        else\n        {\n            _7705 = _7699;\n        }\n        if (_7705)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7674.direction;\n            float _7724 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12119 = _7724;\n            _12117 *= _7724;\n        }\n    }\n    bool _7734 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7740;\n    if (_7734)\n    {\n        _7740 = _12118 > 0.0;\n    }\n    else\n    {\n        _7740 = _7734;\n    }\n    if (_7740)\n    {\n        float _7747;\n        if (_7677)\n        {\n            _7747 = 1000000000.0;\n        }\n        else\n        {\n            _7747 = _7674._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7674.direction;\n        float param_18 = _7747;\n        float _7765 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12119 *= _7765;\n        _12117 *= _7765;\n    }\n    float _7778 = _12118;\n    float _7779 = _7778 * _7648;\n    _12118 = _7779;\n    vec3 _7783 = _12117;\n    vec3 _7784 = _7783 * _7648;\n    _12117 = _7784;\n    return LightSample(_7674.direction, _7784, _7779, _12119, _7674._distance, _7674.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7855 = v - (n * dot(v, n));\n    vec3 t = _7855;\n    float _7859 = dot(_7855, _7855);\n    float l2 = _7859;\n    if (_7859 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7869;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7869 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7869 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7869;\n        l2 = dot(_7869, _7869);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8256;\n    if ((j == 0) || (j == 7))\n    {\n        _8256 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8266;\n        if ((j == 3) || (j == 4))\n        {\n            _8266 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8266 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8256 = _8266;\n    }\n    float _8287;\n    if ((j == 1) || (j == 2))\n    {\n        _8287 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8296;\n        if ((j == 5) || (j == 6))\n        {\n            _8296 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8296 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8287 = _8296;\n    }\n    return (pc + (ex * _8256)) + (ey * _8287);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7904 = dot(a, a);\n    float _7908 = dot(b, b);\n    if ((_7904 < 1.0000000195414813782625560981111e-24) || (_7908 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7922 = a * inversesqrt(_7904);\n    vec3 _7927 = b * inversesqrt(_7908);\n    float _7931 = dot(_7922, _7927);\n    float _7934 = abs(_7931);\n    float g = (((((((((((0.0416471660137176513671875 * _7934) - 0.1924748718738555908203125) * _7934) + 0.4179156124591827392578125) * _7934) - 0.616057217121124267578125) * _7934) + 0.777722418308258056640625) * _7934) - 0.999542415142059326171875) * _7934) + 1.570791721343994140625;\n    if (_7931 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7931 * _7931), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7922, _7927) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7991 = a.z > 0.0;\n    bool _7995 = b.z > 0.0;\n    if (_7991 && _7995)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7991 != _7995)\n        {\n            vec3 _8030 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8030.z = 0.0;\n            if (_7991)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8030;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8030;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8030;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8030;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8079 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8105 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8131 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8157 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8079;\n    vec3 param_1 = _8105;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8105;\n    vec3 param_7 = _8131;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8131;\n    vec3 param_13 = _8157;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8157;\n    vec3 param_19 = _8079;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8325 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8343;\n    for (int k = 0; k < (2 * _8325); k++)\n    {\n        bool _8340 = k >= _8325;\n        if (_8340)\n        {\n            _8343 = k - _8325;\n        }\n        else\n        {\n            _8343 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8325 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8389 = 2 * _8343;\n            int param_4 = _8389 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8389 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8389 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8426 = bvec4(_8340);\n        vec4 param_16 = vec4(_8426.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8426.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8426.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8426.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8437 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8340)\n        {\n            vec2 _12408 = sum;\n            _12408.y = _12408.y + _8437;\n            sum = _12408;\n        }\n        else\n        {\n            vec2 _12411 = sum;\n            _12411.x = _12411.x + _8437;\n            sum = _12411;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8461 = fa_light_base(param);\n    int param_1 = _8461;\n    int param_2 = _8461 + 1;\n    int param_3 = _8461 + 2;\n    int param_4 = _8461 + 4;\n    vec4 _8483 = fa_light_texel(param_4);\n    int param_5 = _8461 + 5;\n    vec4 _8488 = fa_light_texel(param_5);\n    int param_6 = _8461 + 6;\n    vec4 _8493 = fa_light_texel(param_6);\n    float _8494 = _8493.w;\n    vec3 _8499 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8501 = _8494 < 1.5;\n    bool _8508;\n    if (_8501)\n    {\n        _8508 = dot(normalize(fa_light_texel(param_3).xyz), _8499) >= 0.0;\n    }\n    else\n    {\n        _8508 = _8501;\n    }\n    if (_8508)\n    {\n        return vec3(0.0);\n    }\n    bool _8517 = (_8494 > 0.5) && _8501;\n    float _8521 = _8517 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8524 = _8483.xyz;\n    float _8526 = _8483.w;\n    vec3 _8532 = _8488.xyz;\n    float _8534 = _8488.w;\n    vec3 up = _8532 * (_8534 * _8521);\n    float _8540;\n    if (_8517)\n    {\n        _8540 = (3.1415927410125732421875 * _8526) * _8526;\n    }\n    else\n    {\n        _8540 = (4.0 * _8526) * _8534;\n    }\n    if (_8494 > 1.5)\n    {\n        vec3 _8566 = cross(_8524, -_8499);\n        vec3 perp = _8566;\n        float _8570 = dot(_8566, _8566);\n        vec3 _8573;\n        if (_8570 > 1.0000000133514319600180897396058e-10)\n        {\n            _8573 = perp * inversesqrt(_8570);\n        }\n        else\n        {\n            _8573 = _8532;\n        }\n        perp = _8573;\n        up = _8573 * _8534;\n    }\n    float _8594 = max(_8540, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8604 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8604;\n    vec3 param_10 = n;\n    vec3 param_11 = _8499;\n    vec3 param_12 = _8604;\n    vec3 param_13 = n;\n    vec3 param_14 = _8524 * (_8526 * _8521);\n    vec3 param_15 = _8604;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8635 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8635;\n    vec2 param_21 = _8635 + vec2(64.0, 0.0);\n    vec4 _8645 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8494;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8657 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8657.x) + (((f0 * _8645.x) + ((vec3(f90) - f0) * _8645.y)) * _8657.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8499, _8499)) + _8594) / _8594) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6373 = 1.0 / alpha;\n    return ((2.0 + _6373) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6373)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6408 = max(dot(L.nc, l), 0.0);\n    float _6414 = max(dot(L.nc, h), 0.0);\n    float _6423 = ((_6414 * _6414) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6423) * _6423)) * (0.5 / max(mix((2.0 * _6408) * L.coat_ndv, _6408 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6408)) * _6408;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8694;\n    if (L.sheen_on)\n    {\n        _8694 = L.sheen_scale;\n    }\n    else\n    {\n        _8694 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8694);\n    vec3 _8707 = normalize(l + v);\n    int param = li;\n    vec3 _8718 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8727 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8707), 0.0);\n        float param_3 = _8727;\n        float param_4 = ndv;\n        result += ((L.sheen * _8718) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8727)) * _8727) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8707;\n        float param_8 = max(dot(v, _8707), 0.0);\n        result += (_8718 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6276 = tdh / at;\n    float _6280 = bdh / ab;\n    float _6292 = ((_6276 * _6276) + (_6280 * _6280)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6292) * _6292);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6476 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6480 = max(_6476 * 0.25, 1.0);\n    float _6502 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6506 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6502) * pow(sqrt(max(1.0 - (_6502 * _6502), 0.0)), _6476)) * (_6476 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6506) * pow(sqrt(max(1.0 - (_6506 * _6506), 0.0)), _6480)) * (_6480 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6553 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6566 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6632 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6632) * _6632);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6566 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6553);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6566;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6566 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6553, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6553));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5540 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5543 = _5540.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5543 * _5543, exp2((-9.27999973297119140625) * ndv)) * _5543) + _5540.y)) + _5540.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4973 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4980 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4987 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4993 = dot(bx.xyz, d);\n    float _4997 = dot(by.xyz, d);\n    float _5001 = dot(bz.xyz, d);\n    float _5007;\n    if (_4993 > 9.9999999747524270787835121154785e-07)\n    {\n        _5007 = (1.0 - _4973) / _4993;\n    }\n    else\n    {\n        float _5021;\n        if (_4993 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5021 = ((-1.0) - _4973) / _4993;\n        }\n        else\n        {\n            _5021 = 1000000015047466219876688855040.0;\n        }\n        _5007 = _5021;\n    }\n    float tx = _5007;\n    float _5038;\n    if (_4997 > 9.9999999747524270787835121154785e-07)\n    {\n        _5038 = (1.0 - _4980) / _4997;\n    }\n    else\n    {\n        float _5051;\n        if (_4997 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5051 = ((-1.0) - _4980) / _4997;\n        }\n        else\n        {\n            _5051 = 1000000015047466219876688855040.0;\n        }\n        _5038 = _5051;\n    }\n    float ty = _5038;\n    float _5067;\n    if (_5001 > 9.9999999747524270787835121154785e-07)\n    {\n        _5067 = (1.0 - _4987) / _5001;\n    }\n    else\n    {\n        float _5080;\n        if (_5001 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5080 = ((-1.0) - _4987) / _5001;\n        }\n        else\n        {\n            _5080 = 1000000015047466219876688855040.0;\n        }\n        _5067 = _5080;\n    }\n    float _5092 = tx;\n    float _5095 = (_5092 > 0.0) ? _5092 : 1000000015047466219876688855040.0;\n    tx = _5095;\n    float _5096 = ty;\n    float _5099 = (_5096 > 0.0) ? _5096 : 1000000015047466219876688855040.0;\n    ty = _5099;\n    float _5109 = min(_5095, min(_5099, (_5067 > 0.0) ? _5067 : 1000000015047466219876688855040.0));\n    if (_5109 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5125 = (fa_world_pos + (d * _5109)) - posw.xyz;\n    vec3 _5130;\n    if (dot(_5125, _5125) > 1.0000000133514319600180897396058e-10)\n    {\n        _5130 = normalize(_5125);\n    }\n    else\n    {\n        _5130 = d;\n    }\n    return _5130;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4806;\n    if (lv == 0)\n    {\n        _4806 = 0.0;\n    }\n    else\n    {\n        _4806 = res + 2.0;\n    }\n    float _4816;\n    if (lv == 0)\n    {\n        _4816 = 0.0;\n    }\n    else\n    {\n        _4816 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4806, _4816)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4862;\n    if (res > 64.5)\n    {\n        _4862 = 5.0;\n    }\n    else\n    {\n        _4862 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4877 = clamp(rough, 0.0, 1.0) * (_4862 - 1.0);\n    int _4884 = int(min(floor(_4877), _4862 - 2.0));\n    float _4889 = _4877 - float(_4884);\n    vec3 param = d;\n    vec2 _4893 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4884;\n    vec2 param_4 = _4893;\n    vec3 _4903 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4889 < 0.00200000009499490261077880859375)\n    {\n        return _4903;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4884 + 1;\n    vec2 param_8 = _4893;\n    return mix(_4903, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4889));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5156 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5160 = _5156 > 0.0005000000237487256526947021484375;\n    bool _5167;\n    if (_5160)\n    {\n        _5167 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5167 = _5160;\n    }\n    if (_5167)\n    {\n        float _5173 = rough * rough;\n        float _5202 = 0.60000002384185791015625 * _5173;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5173)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5202, 0.0500000007450580596923828125 + _5202, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5173 * 0.60000002384185791015625)) * _5156;\n    }\n    vec4 _5266;\n    vec4 _5287;\n    vec4 _5301;\n    vec4 _5315;\n    vec4 _5329;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5156;\n        bool _5256;\n        if (_5160)\n        {\n            _5256 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5256 = _5160;\n        }\n        bool run = _5256;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5266 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5266 = fa_mesh_fs_params[47];\n            }\n            origin = _5266.xy;\n            res = _5266.z;\n            wgt = _5266.w;\n            run = _5266.w > 0.0;\n            if (t == 1)\n            {\n                _5287 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5287 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5301 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5301 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5315 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5315 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5329 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5329 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5287;\n                vec4 param_2 = _5301;\n                vec4 param_3 = _5315;\n                vec4 param_4 = _5329;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6096 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6096, _6096) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6096), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6124;\n            if (L.aniso >= 0.0)\n            {\n                _6124 = L.b;\n            }\n            else\n            {\n                _6124 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6124, v), _6124), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6155 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6155.x) + (vec3(L.f90) * _6155.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6225 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6225.x) + _6225.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7092 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7096 = fa_xm_origin(param_1);\n    vec2 _7102 = (uv * _7092) - vec2(0.5);\n    vec2 _7105 = fract(_7102);\n    vec2 _7108 = floor(_7102);\n    vec2 param_2 = _7092;\n    vec2 param_3 = _7096;\n    vec2 param_4 = _7108;\n    vec2 param_5 = _7092;\n    vec2 param_6 = _7096;\n    vec2 param_7 = _7108 + vec2(1.0, 0.0);\n    vec2 param_8 = _7092;\n    vec2 param_9 = _7096;\n    vec2 param_10 = _7108 + vec2(0.0, 1.0);\n    vec2 param_11 = _7092;\n    vec2 param_12 = _7096;\n    vec2 param_13 = _7108 + vec2(1.0);\n    vec3 _7150 = vec3(_7105.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7150), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7150), vec3(_7105.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7169 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7173 = clamp(lod, 0.0, _7169);\n    int _7177 = int(floor(_7173));\n    int param = _7177;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7187 = float(_7177);\n    float _7188 = _7173 - _7187;\n    bool _7190 = _7188 > 0.001000000047497451305389404296875;\n    bool _7197;\n    if (_7190)\n    {\n        _7197 = _7187 < _7169;\n    }\n    else\n    {\n        _7197 = _7190;\n    }\n    if (_7197)\n    {\n        int param_2 = _7177 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7188));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7223 = fa_env_brdf(param, param_1);\n    vec3 _7247 = ((vec3(1.0) - clamp((f0 * _7223.x) + (vec3(f90) * _7223.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7247;\n    float _7253 = max(s.thickness, 0.0);\n    bool _7258 = _7253 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7258)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7253);\n    }\n    bool _7283 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7289;\n    if (_7283)\n    {\n        _7289 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7289 = _7283;\n    }\n    bool _7296;\n    if (!_7289)\n    {\n        _7296 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7296 = _7289;\n    }\n    if (_7296)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7311 = vec4(fa_world_pos, 1.0);\n    float _7316 = dot(fa_mesh_fs_params[28], _7311);\n    vec2 uv0 = vec2(0.5);\n    if (_7316 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7334 = vec2(dot(fa_mesh_fs_params[26], _7311), dot(fa_mesh_fs_params[27], _7311)) / vec2(_7316);\n        float _7342;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7342 = (_7334.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7342 = 0.5 - (_7334.y * 0.5);\n        }\n        uv0 = vec2((_7334.x * 0.5) + 0.5, _7342);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7363 = fa_xm_size(param_2);\n        vec2 _7371 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7363);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7371), 0).w > 0.5)\n        {\n            int _7391 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7414 = abs(dx) > _7391;\n                    bool _7422;\n                    if (!_7414)\n                    {\n                        _7422 = abs(dy) > _7391;\n                    }\n                    else\n                    {\n                        _7422 = _7414;\n                    }\n                    if (_7422)\n                    {\n                        continue;\n                    }\n                    vec4 _7443 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7371 + vec2(float(dx), float(dy)), vec2(0.0), _7363 - vec2(1.0))), 0);\n                    if (_7443.w > 0.5)\n                    {\n                        acc += _7443.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7247 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7258)\n    {\n        vec4 _7491 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7253), 1.0);\n        float _7496 = dot(fa_mesh_fs_params[28], _7491);\n        uv = vec2(0.5);\n        if (_7496 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7513 = vec2(dot(fa_mesh_fs_params[26], _7491), dot(fa_mesh_fs_params[27], _7491)) / vec2(_7496);\n            float _7521;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7521 = (_7513.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7521 = 0.5 - (_7513.y * 0.5);\n            }\n            uv = vec2((_7513.x * 0.5) + 0.5, _7521);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3956 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _3959;\n            if (_3956 == 0)\n            {\n                _3959 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _3967;\n                if (_3956 == 1)\n                {\n                    _3967 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _3975;\n                    if (_3956 == 2)\n                    {\n                        _3975 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _3983;\n                        if (_3956 == 3)\n                        {\n                            _3983 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _3993 = bvec3(_3956 == 4);\n                            _3983 = vec3(_3993.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _3993.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _3993.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _3975 = _3983;\n                    }\n                    _3967 = _3975;\n                }\n                _3959 = _3967;\n            }\n            paint = mix(_3959, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4015 = int(fa_shadows[25].x + 0.5);\n    float _4025 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _4028 = _4015 > 0;\n    bool _4037;\n    if (_4028)\n    {\n        int param = _4015 - 1;\n        _4037 = _4025 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4037 = _4028;\n    }\n    if (_4037)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4041 = _4015 > 1;\n        bool _4048;\n        if (_4041)\n        {\n            _4048 = _4025 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4048 = _4041;\n        }\n        if (_4048)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4052 = _4015 > 2;\n        bool _4059;\n        if (_4052)\n        {\n            _4059 = _4025 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4059 = _4052;\n        }\n        if (_4059)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4063 = _4015 > 3;\n        bool _4070;\n        if (_4063)\n        {\n            _4070 = _4025 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4070 = _4063;\n        }\n        if (_4070)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8864 = ivec2(frag) & ivec2(3);\n    int _8867 = _8864.x;\n    int _8870 = _8864.y;\n    int _8871 = _8870 & 1;\n    int _8884 = _8870 >> 1;\n    return (float((4 * ((2 * ((_8867 & 1) ^ _8871)) + _8871)) + ((2 * ((_8867 >> 1) ^ _8884)) + _8884)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8907 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8907)\n    {\n        vec3 param = c;\n        vec3 _8912 = fa_linear_to_srgb(param);\n        c = _8912;\n    }\n    float _8917 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8922;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8932;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8932 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8932 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8932, 0.0);\n        _8922 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8922 = 0.5;\n    }\n    c = floor((c * _8917) + vec3(_8922)) / vec3(_8917);\n    if (_8907)\n    {\n        vec3 param_2 = c;\n        vec3 _8962 = fa_srgb_to_linear(param_2);\n        c = _8962;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11638 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11638 = -_11638;\n    }\n    vec2 param = fa_uv;\n    vec2 _10777 = fa_retro_uv(param);\n    bool _10784 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10792;\n    if (_10784)\n    {\n        _10792 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10792 = _10784;\n    }\n    vec4 _10793;\n    if (_10792)\n    {\n        _10793 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10793 = fa_mesh_fs_params[0];\n    }\n    vec3 _10805 = normalize(_10793.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11638, fa_world_tangent, _10777, fa_vertex_color, _10805, gl_FrontFacing);\n    Surface _10813 = fa_standard_surface(param_2);\n    vec3 _11669 = _10813.albedo;\n    float _11670 = _10813.alpha;\n    vec3 _11671 = _10813.normal;\n    float _11672 = _10813.metallic;\n    float _11673 = _10813.roughness;\n    float _11674 = _10813.occlusion;\n    vec3 _11675 = _10813.emission;\n    float _11676 = _10813.clearcoat;\n    float _11677 = _10813.clearcoat_roughness;\n    vec3 _11678 = _10813.sheen_color;\n    float _11679 = _10813.sheen_roughness;\n    float _11680 = _10813.anisotropy;\n    float _11681 = _10813.anisotropy_rotation;\n    float _11682 = _10813.specular;\n    float _11683 = _10813.ior;\n    vec3 _11684 = _10813.specular_color;\n    float _11685 = _10813.transmission;\n    float _11686 = _10813.thickness;\n    vec3 _11687 = _10813.attenuation_color;\n    float _11688 = _10813.attenuation_distance;\n    float _11689 = _10813.hair;\n    float _11690 = _10813.hair_shift;\n    float _11691 = _10813.hair_secondary_shift;\n    vec3 _11692 = _10813.hair_secondary_color;\n    float _11693 = _10813.hair_wrap;\n    vec2 _11694 = _10813.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11638, fa_world_tangent, _10777, fa_vertex_color, _10805, gl_FrontFacing);\n    Surface param_4 = _10813;\n    surface(param_3, param_4);\n    _11669 = param_4.albedo;\n    _11670 = param_4.alpha;\n    _11671 = param_4.normal;\n    _11672 = param_4.metallic;\n    _11673 = param_4.roughness;\n    _11674 = param_4.occlusion;\n    _11675 = param_4.emission;\n    _11676 = param_4.clearcoat;\n    _11677 = param_4.clearcoat_roughness;\n    _11678 = param_4.sheen_color;\n    _11679 = param_4.sheen_roughness;\n    _11680 = param_4.anisotropy;\n    _11681 = param_4.anisotropy_rotation;\n    _11682 = param_4.specular;\n    _11683 = param_4.ior;\n    _11684 = param_4.specular_color;\n    _11685 = param_4.transmission;\n    _11686 = param_4.thickness;\n    _11687 = param_4.attenuation_color;\n    _11688 = param_4.attenuation_distance;\n    _11689 = param_4.hair;\n    _11690 = param_4.hair_shift;\n    _11691 = param_4.hair_secondary_shift;\n    _11692 = param_4.hair_secondary_color;\n    _11693 = param_4.hair_wrap;\n    _11694 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11638;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11669 = param_7;\n    _11671 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11669, _11670, _11671, _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694);\n        vec3 param_10 = _11638;\n        fa_apply_weather(param_9, param_10);\n        _11669 = param_9.albedo;\n        _11670 = param_9.alpha;\n        _11671 = param_9.normal;\n        _11672 = param_9.metallic;\n        _11673 = param_9.roughness;\n        _11674 = param_9.occlusion;\n        _11675 = param_9.emission;\n        _11676 = param_9.clearcoat;\n        _11677 = param_9.clearcoat_roughness;\n        _11678 = param_9.sheen_color;\n        _11679 = param_9.sheen_roughness;\n        _11680 = param_9.anisotropy;\n        _11681 = param_9.anisotropy_rotation;\n        _11682 = param_9.specular;\n        _11683 = param_9.ior;\n        _11684 = param_9.specular_color;\n        _11685 = param_9.transmission;\n        _11686 = param_9.thickness;\n        _11687 = param_9.attenuation_color;\n        _11688 = param_9.attenuation_distance;\n        _11689 = param_9.hair;\n        _11690 = param_9.hair_shift;\n        _11691 = param_9.hair_secondary_shift;\n        _11692 = param_9.hair_secondary_color;\n        _11693 = param_9.hair_wrap;\n        _11694 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11669;\n    }\n    else\n    {\n        vec3 _10865 = normalize(_11671);\n        float _10872 = clamp(_11672, 0.0, 1.0);\n        float _10876 = clamp(_11673, 0.0500000007450580596923828125, 1.0);\n        float _10880 = _10876 * _10876;\n        float _10884 = _10880 * _10880;\n        float _10889 = max(dot(_10865, _10805), 9.9999997473787516355514526367188e-05);\n        float _10895 = 1.0 - _10872;\n        float _10896 = clamp(_11685, 0.0, 1.0) * _10895;\n        vec3 _10905 = (_11669 * _10895) * (1.0 - _10896);\n        vec3 _10912 = mix(vec3(0.039999999105930328369140625), _11669, vec3(_10872));\n        vec3 f0 = _10912;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11638, fa_world_tangent, _10777, fa_vertex_color, _10805, gl_FrontFacing);\n        Surface param_12 = Surface(_11669, _11670, _11671, _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694);\n        vec3 param_13 = _10865;\n        vec3 param_14 = _10805;\n        float param_15 = _10872;\n        float param_16 = _10876;\n        vec3 param_17 = _10912;\n        FaLayers _10928 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10865;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10905) * _11674;\n        if (_10928.on)\n        {\n            lit *= _10928.base_scale;\n        }\n        int _10950 = fa_cl_ndir + fa_cl_local;\n        float _11038;\n        for (int ln = 0; ln < _10950; ln++)\n        {\n            int param_19 = ln;\n            int _10963 = fa_cl_light(param_19);\n            int param_20 = _10963;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11638;\n            bool _10976 = fa_mesh_fs_params[58].x > 0.0;\n            bool _10983;\n            if (_10976)\n            {\n                int param_21 = _10963;\n                _10983 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _10983 = _10976;\n            }\n            if (_10983)\n            {\n                int param_22 = _10963;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11638;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10963;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11002 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11009 = dot(_10865, _11002.direction);\n            float _11010 = max(_11009, 0.0);\n            float _11016 = _11002.attenuation * _11002.shadow;\n            vec3 _11021 = normalize(_11002.direction + _10805);\n            float _11026 = max(dot(_10865, _11021), 0.0);\n            float _11031 = max(dot(_10805, _11021), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10928.on)\n                {\n                    _11038 = _10928.f90;\n                }\n                else\n                {\n                    _11038 = 1.0;\n                }\n                int param_28 = _10963;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10865;\n                vec3 param_31 = _10805;\n                vec3 param_32 = _10905;\n                vec3 param_33 = f0;\n                float param_34 = _11038;\n                float param_35 = _10876;\n                float param_36 = _10889;\n                float param_37 = _11016;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10928.on)\n                {\n                    FaLayers param_38 = _10928;\n                    vec3 param_39 = area;\n                    int param_40 = _10963;\n                    vec3 param_41 = _10865;\n                    vec3 param_42 = _10805;\n                    vec3 param_43 = _11002.direction;\n                    float param_44 = _10889;\n                    float param_45 = _11016;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10928.on)\n                {\n                    FaLayers param_46 = _10928;\n                    vec3 param_47 = _10905;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10865;\n                    vec3 param_50 = _10805;\n                    vec3 param_51 = _11002.direction;\n                    vec3 param_52 = _11021;\n                    float param_53 = _11010;\n                    float param_54 = _10889;\n                    float param_55 = _11026;\n                    float param_56 = _11031;\n                    float param_57 = _10880;\n                    float param_58 = _10884;\n                    int param_59 = _10963;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11016));\n                }\n                else\n                {\n                    float _11140 = ((_11026 * _11026) * (_10884 - 1.0)) + 1.0;\n                    int param_60 = _10963;\n                    lit += (((_10905 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11031, 5.0))) * (((_10884 / ((3.1415927410125732421875 * _11140) * _11140)) * (0.5 / max(mix((2.0 * _11010) * _10889, _11010 + _10889, _10880), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11010))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11010 * _11016));\n                }\n            }\n            if (_10976 && (!fa_light_is_area))\n            {\n                float _11208 = clamp(-_11009, 0.0, 1.0);\n                if (_11208 > 0.0)\n                {\n                    int param_61 = _10963;\n                    lit += (((_10905 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11016 * _11208) * pow(clamp(dot(_10805, -_11002.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10928;\n        vec3 param_63 = _10865;\n        vec3 param_64 = _10805;\n        vec3 param_65 = f0;\n        float param_66 = _10876;\n        float param_67 = _11674;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10896 > 0.0)\n        {\n            float _11269;\n            if (_10928.on)\n            {\n                _11269 = _10928.f90;\n            }\n            else\n            {\n                _11269 = 1.0;\n            }\n            float _11277;\n            if (_10928.on)\n            {\n                _11277 = _10928.base_scale;\n            }\n            else\n            {\n                _11277 = 1.0;\n            }\n            Surface param_68 = Surface(_11669, _11670, _11671, _11672, _11673, _11674, _11675, _11676, _11677, _11678, _11679, _11680, _11681, _11682, _11683, _11684, _11685, _11686, _11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694);\n            vec3 param_69 = _10865;\n            vec3 param_70 = _10805;\n            float param_71 = _10876;\n            vec3 param_72 = f0;\n            float param_73 = _11269;\n            float param_74 = _11277;\n            float param_75 = _10896;\n            float param_76 = fa_tr_blend;\n            vec3 _11301 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11301;\n        }\n        result = lit;\n    }\n    vec3 _11308 = result;\n    vec3 _11309 = _11308 + _11675;\n    result = _11309;\n    vec3 param_77 = _11309;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11318 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11325;\n    if (!_11318)\n    {\n        _11325 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11325 = _11318;\n    }\n    if (_11325)\n    {\n        bool _11341;\n        if (_10784)\n        {\n            _11341 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11341 = _10784;\n        }\n        vec4 _11342;\n        if (_11341)\n        {\n            _11342 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11342 = fa_mesh_fs_params[0];\n        }\n        vec3 _11352 = fa_world_pos - _11342.xyz;\n        float _11358 = dot(_11352, fa_mesh_fs_params[9].xyz);\n        bool _11362 = fa_mesh_fs_params[9].w > 0.5;\n        float _11363;\n        if (_11362)\n        {\n            _11363 = _11358;\n        }\n        else\n        {\n            _11363 = length(_11352);\n        }\n        float _11375 = _11363 - fa_mesh_fs_params[8].x;\n        if (_11375 > 0.0)\n        {\n            float _11384 = fa_mesh_fs_params[7].w * _11375;\n            float tau = _11384 * _11384;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11400;\n                if (_11362)\n                {\n                    _11400 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11358);\n                }\n                else\n                {\n                    bool _11420;\n                    if (_10784)\n                    {\n                        _11420 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11420 = _10784;\n                    }\n                    vec4 _11421;\n                    if (_11420)\n                    {\n                        _11421 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11421 = fa_mesh_fs_params[0];\n                    }\n                    _11400 = _11421.y;\n                }\n                float _11440 = mix(_11400, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11363, 0.0, 1.0));\n                float _11444 = fa_world_pos.y - _11440;\n                float _11449 = _11440 - fa_mesh_fs_params[8].z;\n                float _11454 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11457 = _11449 <= 0.0;\n                bool _11458 = !_11457;\n                bool _11464;\n                if (_11458)\n                {\n                    _11464 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11464 = _11457;\n                }\n                float _11465;\n                if (_11464)\n                {\n                    _11465 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11465 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11449, 80.0));\n                }\n                bool _11492;\n                if (_11458)\n                {\n                    _11492 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11492 = _11457;\n                }\n                float _11493;\n                if (_11492)\n                {\n                    _11493 = fa_mesh_fs_params[8].y * _11449;\n                }\n                else\n                {\n                    _11493 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11449, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11518 = _11454 <= 0.0;\n                bool _11525;\n                if (!_11518)\n                {\n                    _11525 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11525 = _11518;\n                }\n                float _11526;\n                if (_11525)\n                {\n                    _11526 = fa_mesh_fs_params[8].y * _11454;\n                }\n                else\n                {\n                    _11526 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11454, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11553;\n                if (abs(_11444) < 0.001000000047497451305389404296875)\n                {\n                    _11553 = _11465;\n                }\n                else\n                {\n                    _11553 = (_11526 - _11493) / _11444;\n                }\n                tau += (_11375 * max(_11553, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11363 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11606 = 1.0 - fa_tr_blend;\n        result /= vec3(_11606);\n        _11670 *= _11606;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11623 = fa_retro_depth(param_79);\n        result = _11623;\n    }\n    fa_frag_color = vec4(result, _11670);\n}\n\n",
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
            "inst_name": "_182",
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
            "inst_name": "_736",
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
            "inst_name": "_2433",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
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
      }
    },
    "mesh_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _174 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_174 >> 16) & 255), float((_174 >> 8) & 255), float(_174 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _361 = int(fa_skin[0].y);\n    return (_361 == (-2)) ? fa_anim_header : _361;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _371 = fa_morph_header();\n    if (_371 < 0)\n    {\n        return;\n    }\n    int param = _371;\n    vec4 _380 = fa_pal_texel(param);\n    int _386 = min(int(_380.x), 64);\n    int _390 = int(_380.y);\n    int _395 = max(int(_380.z), 1);\n    int _399 = int(_380.w);\n    int _402 = _399 & 1;\n    int _403 = 1 + _402;\n    int _407 = _403 + ((_399 >> 1) & 1);\n    if (gl_VertexID >= _390)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _447;\n    for (int i = 0; i < _386; i++)\n    {\n        int param_1 = (_371 + 1) + (i >> 1);\n        vec4 _442 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _447 = _442.xy;\n        }\n        else\n        {\n            _447 = _442.zw;\n        }\n        int _465 = ((int(_447.x) * _390) + gl_VertexID) * _407;\n        int param_2 = _465;\n        int param_3 = _395;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _447.y);\n        if (shading)\n        {\n            if (_402 != 0)\n            {\n                int param_4 = _465 + 1;\n                int param_5 = _395;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _447.y);\n            }\n            if ((_399 & 2) != 0)\n            {\n                int param_6 = _465 + _403;\n                int param_7 = _395;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _447.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _524 = tangent;\n    vec3 _526 = _524.xyz + dt;\n    tangent.x = _526.x;\n    tangent.y = _526.y;\n    tangent.z = _526.z;\n    bool _540;\n    if (shading)\n    {\n        _540 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _540 = shading;\n    }\n    if (_540)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_399 & 2) != 0)\n        {\n            vec4 _556 = tangent;\n            vec4 _558 = tangent;\n            vec4 _563 = tangent;\n            vec3 _565 = _563.xyz * inversesqrt(max(dot(_556.xyz, _558.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _565.x;\n            tangent.y = _565.y;\n            tangent.z = _565.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _248 = cross(model[1].xyz, model[2].xyz);\n    float _252 = (dot(model[0].xyz, _248) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_248 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _252, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _252), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _102 = fa_mesh_vs_params[11].x > 0.0;\n    bool _109;\n    if (_102)\n    {\n        _109 = p.w > 0.0;\n    }\n    else\n    {\n        _109 = _102;\n    }\n    if (_109)\n    {\n        vec2 _123 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _124 = p;\n        float _127 = p.w;\n        float _138 = p.w;\n        vec2 _139 = (floor(((_124.xy / vec2(_127)) * _123) + vec2(0.5)) / _123) * _138;\n        p.x = _139.x;\n        p.y = _139.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _151;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _151 = uv * p.w;\n    }\n    else\n    {\n        _151 = uv;\n    }\n    return _151;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _597 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _757 = _597.uv;\n    VertexData param_6 = _597;\n    vertex(param_6);\n    _757 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _628 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _628;\n    vec4 param_7 = _628;\n    vec4 _631 = fa_retro_snap(param_7);\n    clip = _631;\n    vec2 param_8 = _757;\n    vec4 param_9 = _631;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_358",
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
            "inst_name": "_736",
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
            "inst_name": "_2433",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _335 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _335) & 65535u);\n    return float((weights[i >> 1] >> _335) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _382 = int(fa_skin[1].x);\n    if (_382 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _399 = uintBitsToFloat(weights[i]);\n            int _412 = base + ((int(joints[i]) + ((_399 < 0.0) ? 256 : 0)) * 3);\n            float _415 = abs(_399);\n            int param = _412;\n            r0 += (fa_pal_texel(param) * _415);\n            int param_1 = _412 + 1;\n            r1 += (fa_pal_texel(param_1) * _415);\n            int param_2 = _412 + 2;\n            r2 += (fa_pal_texel(param_2) * _415);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _382)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _466 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_466 == 0.0)\n            {\n                break;\n            }\n            int _477 = base + (param_6 * 3);\n            total += _466;\n            int param_7 = _477;\n            r0 += (fa_pal_texel(param_7) * _466);\n            int param_8 = _477 + 1;\n            r1 += (fa_pal_texel(param_8) * _466);\n            int param_9 = _477 + 2;\n            r2 += (fa_pal_texel(param_9) * _466);\n        }\n        if ((_382 < 8) && (total > 0.0))\n        {\n            vec4 _515 = vec4(total);\n            r0 /= _515;\n            r1 /= _515;\n            r2 /= _515;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _589 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _744 = _589.uv;\n    VertexData param_6 = _589;\n    vertex(param_6);\n    _744 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _620 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _620;\n    vec4 param_7 = _620;\n    vec4 _623 = fa_retro_snap(param_7);\n    clip = _623;\n    vec2 param_8 = _744;\n    vec4 param_9 = _623;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _705 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _705;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_201",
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
            "inst_name": "_369",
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
            "inst_name": "_736",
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
            "inst_name": "_2433",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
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
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _189 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_189 >> 16) & 255), float((_189 >> 8) & 255), float(_189 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _620 = int(fa_skin[0].y);\n    return (_620 == (-2)) ? fa_anim_header : _620;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _630 = fa_morph_header();\n    if (_630 < 0)\n    {\n        return;\n    }\n    int param = _630;\n    vec4 _639 = fa_pal_texel(param);\n    int _645 = min(int(_639.x), 64);\n    int _649 = int(_639.y);\n    int _654 = max(int(_639.z), 1);\n    int _658 = int(_639.w);\n    int _661 = _658 & 1;\n    int _662 = 1 + _661;\n    int _666 = _662 + ((_658 >> 1) & 1);\n    if (gl_VertexID >= _649)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _706;\n    for (int i = 0; i < _645; i++)\n    {\n        int param_1 = (_630 + 1) + (i >> 1);\n        vec4 _701 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _706 = _701.xy;\n        }\n        else\n        {\n            _706 = _701.zw;\n        }\n        int _724 = ((int(_706.x) * _649) + gl_VertexID) * _666;\n        int param_2 = _724;\n        int param_3 = _654;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _706.y);\n        if (shading)\n        {\n            if (_661 != 0)\n            {\n                int param_4 = _724 + 1;\n                int param_5 = _654;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _706.y);\n            }\n            if ((_658 & 2) != 0)\n            {\n                int param_6 = _724 + _662;\n                int param_7 = _654;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _706.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _783 = tangent;\n    vec3 _785 = _783.xyz + dt;\n    tangent.x = _785.x;\n    tangent.y = _785.y;\n    tangent.z = _785.z;\n    bool _799;\n    if (shading)\n    {\n        _799 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _799 = shading;\n    }\n    if (_799)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_658 & 2) != 0)\n        {\n            vec4 _815 = tangent;\n            vec4 _817 = tangent;\n            vec4 _822 = tangent;\n            vec3 _824 = _822.xyz * inversesqrt(max(dot(_815.xyz, _817.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _824.x;\n            tangent.y = _824.y;\n            tangent.z = _824.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _361 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _361) & 65535u);\n    return float((weights[i >> 1] >> _361) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _408 = int(fa_skin[1].x);\n    if (_408 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _425 = uintBitsToFloat(weights[i]);\n            int _438 = base + ((int(joints[i]) + ((_425 < 0.0) ? 256 : 0)) * 3);\n            float _441 = abs(_425);\n            int param = _438;\n            r0 += (fa_pal_texel(param) * _441);\n            int param_1 = _438 + 1;\n            r1 += (fa_pal_texel(param_1) * _441);\n            int param_2 = _438 + 2;\n            r2 += (fa_pal_texel(param_2) * _441);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _408)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _492 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_492 == 0.0)\n            {\n                break;\n            }\n            int _503 = base + (param_6 * 3);\n            total += _492;\n            int param_7 = _503;\n            r0 += (fa_pal_texel(param_7) * _492);\n            int param_8 = _503 + 1;\n            r1 += (fa_pal_texel(param_8) * _492);\n            int param_9 = _503 + 2;\n            r2 += (fa_pal_texel(param_9) * _492);\n        }\n        if ((_408 < 8) && (total > 0.0))\n        {\n            vec4 _541 = vec4(total);\n            r0 /= _541;\n            r1 /= _541;\n            r2 /= _541;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _117 = fa_mesh_vs_params[11].x > 0.0;\n    bool _124;\n    if (_117)\n    {\n        _124 = p.w > 0.0;\n    }\n    else\n    {\n        _124 = _117;\n    }\n    if (_124)\n    {\n        vec2 _138 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _139 = p;\n        float _142 = p.w;\n        float _153 = p.w;\n        vec2 _154 = (floor(((_139.xy / vec2(_142)) * _138) + vec2(0.5)) / _138) * _153;\n        p.x = _154.x;\n        p.y = _154.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _166;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _166 = uv * p.w;\n    }\n    else\n    {\n        _166 = uv;\n    }\n    return _166;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _856 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1026 = _856.uv;\n    VertexData param_6 = _856;\n    vertex(param_6);\n    _1026 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _887 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _887;\n    vec4 param_7 = _887;\n    vec4 _890 = fa_retro_snap(param_7);\n    clip = _890;\n    vec2 param_8 = _1026;\n    vec4 param_9 = _890;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _992 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _992;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_227",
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
            "inst_name": "_395",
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
            "inst_name": "_736",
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
            "inst_name": "_2433",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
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
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          },
          {
            "slot": 10,
            "stage": "fragment",
            "name": "fa_decal_tex_fa_env_smp",
            "view_name": "fa_decal_tex",
            "sampler_name": "fa_env_smp",
            "view_slot": 27,
            "sampler_slot": 10,
            "glsl_name": "fa_decal_tex_fa_env_smp"
          },
          {
            "slot": 11,
            "stage": "fragment",
            "name": "fa_lightmap_fa_env_smp",
            "view_name": "fa_lightmap",
            "sampler_name": "fa_env_smp",
            "view_slot": 26,
            "sampler_slot": 10,
            "glsl_name": "fa_lightmap_fa_env_smp"
          },
          {
            "slot": 12,
            "stage": "fragment",
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
          },
          {
            "slot": 13,
            "stage": "fragment",
            "name": "fa_light_atlas_fa_env_smp",
            "view_name": "fa_light_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 25,
            "sampler_slot": 10,
            "glsl_name": "fa_light_atlas_fa_env_smp"
          },
          {
            "slot": 14,
            "stage": "fragment",
            "name": "fa_screen_tex_fa_shadow_smp",
            "view_name": "fa_screen_tex",
            "sampler_name": "fa_shadow_smp",
            "view_slot": 28,
            "sampler_slot": 1,
            "glsl_name": "fa_screen_tex_fa_shadow_smp"
          },
          {
            "slot": 15,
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _240 = cross(model[1].xyz, model[2].xyz);\n    float _244 = (dot(model[0].xyz, _240) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_240 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _244, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _244), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _375;\n    if (has_prev)\n    {\n        _375 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _375 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _390 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _647 = _390.uv;\n    VertexData param_6 = _390;\n    vertex(param_6);\n    _647 = param_6.uv;\n    mat4 _398 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _405 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _424 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _405;\n    vec4 clip = _424;\n    vec4 param_7 = _424;\n    vec4 _430 = fa_retro_snap(param_7);\n    clip = _430;\n    vec2 param_8 = _647;\n    vec4 param_9 = _430;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_398 * _405).z;\n    fa_pre_r0 = vec3(_398[0].x, _398[1].x, _398[2].x);\n    fa_pre_r1 = vec3(_398[0].y, _398[1].y, _398[2].y);\n    fa_pre_r2 = vec3(_398[0].z, _398[1].z, _398[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_375)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _405).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[66];\nlayout(binding = 0) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 1) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D height_height_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _227;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _227 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _227 = uv;\n    }\n    return _227;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _205 = fa_linear_to_srgb(param);\n        c = _205;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _213 = fa_srgb_to_linear(param_1);\n            c = _213;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _67;\n    if (i.front_facing)\n    {\n        _67 = i.world_normal;\n    }\n    else\n    {\n        _67 = -i.world_normal;\n    }\n    vec3 _92 = normalize(i.world_tangent.xyz - (_67 * dot(_67, i.world_tangent.xyz)));\n    vec3 _120 = normalize(((_92 * m.x) + ((cross(_67, _92) * i.world_tangent.w) * m.y)) + (_67 * m.z));\n    vec3 _123;\n    if (i.front_facing)\n    {\n        _123 = _120;\n    }\n    else\n    {\n        _123 = -_120;\n    }\n    return _123;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _273 = fa_tex_fix(param_2, param_3);\n    vec4 _987 = base_t;\n    _987.x = _273.x;\n    _987.y = _273.y;\n    _987.z = _273.z;\n    base_t = _987;\n    vec4 _289 = (_987 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _930 = i.world_normal;\n    vec2 _953 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _327 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_327 * 2.0) - vec3(1.0);\n        bool _335 = fa_mesh_fs_params[57].w > 0.5;\n        bool _342;\n        if (_335)\n        {\n            _342 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _342 = _335;\n        }\n        if (_342)\n        {\n            _953 = m.xy;\n        }\n        else\n        {\n            vec3 _351 = m;\n            vec2 _353 = _351.xy * fa_mesh_fs_params[6].x;\n            vec3 _995 = _351;\n            _995.x = _353.x;\n            _995.y = _353.y;\n            m = _995;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _995;\n            _930 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _384 = fa_tex_fix(param_12, param_13);\n    vec4 _998 = mrt;\n    _998.x = _384.x;\n    _998.y = _384.y;\n    _998.z = _384.z;\n    mrt = _998;\n    vec4 _416 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _416.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _428 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _460 = fa_tex_fix(param_20, param_21);\n    float _935 = fa_mesh_fs_params[20].x;\n    float _936 = fa_mesh_fs_params[20].y;\n    float _939 = fa_mesh_fs_params[20].z;\n    float _938 = fa_mesh_fs_params[21].w;\n    float _941 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _935 *= _428.y;\n            _936 *= _428.z;\n            _938 *= _416.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _939 *= mrt.x;\n            _941 *= mrt.w;\n        }\n    }\n    return Surface(_289.xyz, _289.w, _930, clamp(fa_mesh_fs_params[5].x * _384.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _384.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_428.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _460), _935, _936, fa_mesh_fs_params[21].xyz, _938, _939, fa_mesh_fs_params[20].w, _941, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _953);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.albedo *= mix(0.5, 1.0, texture(height_height_smp, i.uv).x);\n}\n\nvoid main()\n{\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _801 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _801 = -_801;\n    }\n    vec2 param = fa_uv;\n    vec2 _630 = fa_retro_uv(param);\n    bool _638 = fa_mesh_fs_params[65].x > 0.0;\n    bool _646;\n    if (_638)\n    {\n        _646 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _646 = _638;\n    }\n    vec4 _647;\n    if (_646)\n    {\n        _647 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _647 = fa_mesh_fs_params[0];\n    }\n    vec3 _660 = normalize(_647.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _630, fa_vertex_color, _660, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _801, fa_world_tangent, _630, fa_vertex_color, _660, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _675 = normalize(param_3.normal);\n    vec3 _690 = normalize(vec3(dot(fa_pre_r0, _675), dot(fa_pre_r1, _675), dot(fa_pre_r2, _675)));\n    float _702 = _690.z;\n    vec2 e = _690.xy / vec2((abs(_690.x) + abs(_690.y)) + abs(_702));\n    if (_702 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _745 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _752;\n    if (_745)\n    {\n        _752 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _752 = _745;\n    }\n    if (_752)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_204",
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
            "inst_name": "_371",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _196 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_196 >> 16) & 255), float((_196 >> 8) & 255), float(_196 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _387 = int(fa_skin[0].y);\n    return (_387 == (-2)) ? fa_anim_header : _387;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _397 = fa_morph_header();\n    if (_397 < 0)\n    {\n        return;\n    }\n    int param = _397;\n    vec4 _406 = fa_pal_texel(param);\n    int _412 = min(int(_406.x), 64);\n    int _416 = int(_406.y);\n    int _421 = max(int(_406.z), 1);\n    int _425 = int(_406.w);\n    int _428 = _425 & 1;\n    int _429 = 1 + _428;\n    int _433 = _429 + ((_425 >> 1) & 1);\n    if (gl_VertexID >= _416)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _473;\n    for (int i = 0; i < _412; i++)\n    {\n        int param_1 = (_397 + 1) + (i >> 1);\n        vec4 _468 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _473 = _468.xy;\n        }\n        else\n        {\n            _473 = _468.zw;\n        }\n        int _491 = ((int(_473.x) * _416) + gl_VertexID) * _433;\n        int param_2 = _491;\n        int param_3 = _421;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _473.y);\n        if (shading)\n        {\n            if (_428 != 0)\n            {\n                int param_4 = _491 + 1;\n                int param_5 = _421;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _473.y);\n            }\n            if ((_425 & 2) != 0)\n            {\n                int param_6 = _491 + _429;\n                int param_7 = _421;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _473.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _550 = tangent;\n    vec3 _552 = _550.xyz + dt;\n    tangent.x = _552.x;\n    tangent.y = _552.y;\n    tangent.z = _552.z;\n    bool _566;\n    if (shading)\n    {\n        _566 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _566 = shading;\n    }\n    if (_566)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_425 & 2) != 0)\n        {\n            vec4 _582 = tangent;\n            vec4 _584 = tangent;\n            vec4 _589 = tangent;\n            vec3 _591 = _589.xyz * inversesqrt(max(dot(_582.xyz, _584.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _591.x;\n            tangent.y = _591.y;\n            tangent.z = _591.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _275 = cross(model[1].xyz, model[2].xyz);\n    float _279 = (dot(model[0].xyz, _275) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_275 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _279, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _279), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _124 = fa_mesh_vs_params[11].x > 0.0;\n    bool _131;\n    if (_124)\n    {\n        _131 = p.w > 0.0;\n    }\n    else\n    {\n        _131 = _124;\n    }\n    if (_131)\n    {\n        vec2 _145 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _146 = p;\n        float _149 = p.w;\n        float _160 = p.w;\n        vec2 _161 = (floor(((_146.xy / vec2(_149)) * _145) + vec2(0.5)) / _145) * _160;\n        p.x = _161.x;\n        p.y = _161.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _173;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _173 = uv * p.w;\n    }\n    else\n    {\n        _173 = uv;\n    }\n    return _173;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _618 = fa_pal_texel(param);\n    int _623 = min(int(_618.x), 64);\n    int _627 = int(_618.y);\n    int _632 = max(int(_618.z), 1);\n    int _636 = int(_618.w);\n    int _644 = (1 + (_636 & 1)) + ((_636 >> 1) & 1);\n    if (gl_VertexID >= _627)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _675;\n    for (int i = 0; i < _623; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _670 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _675 = _670.xy;\n        }\n        else\n        {\n            _675 = _670.zw;\n        }\n        int param_2 = ((int(_675.x) * _627) + gl_VertexID) * _644;\n        int param_3 = _632;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _675.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _711 = int(fa_skin[0].z);\n    int hp = _711;\n    if (_711 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _824;\n    if (has_prev)\n    {\n        _824 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _824 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _839 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1118 = _839.uv;\n    VertexData param_6 = _839;\n    vertex(param_6);\n    _1118 = param_6.uv;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_7 = _873;\n    vec4 _879 = fa_retro_snap(param_7);\n    clip = _879;\n    vec2 param_8 = _1118;\n    vec4 param_9 = _879;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_824)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_239",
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
            "inst_name": "_384",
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
            "inst_name": "_820",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _364 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _364) & 65535u);\n    return float((weights[i >> 1] >> _364) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _410 = int(fa_skin[1].x);\n    if (_410 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _427 = uintBitsToFloat(weights[i]);\n            int _440 = base + ((int(joints[i]) + ((_427 < 0.0) ? 256 : 0)) * 3);\n            float _443 = abs(_427);\n            int param = _440;\n            r0 += (fa_pal_texel(param) * _443);\n            int param_1 = _440 + 1;\n            r1 += (fa_pal_texel(param_1) * _443);\n            int param_2 = _440 + 2;\n            r2 += (fa_pal_texel(param_2) * _443);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _410)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _494 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_494 == 0.0)\n            {\n                break;\n            }\n            int _505 = base + (param_6 * 3);\n            total += _494;\n            int param_7 = _505;\n            r0 += (fa_pal_texel(param_7) * _494);\n            int param_8 = _505 + 1;\n            r1 += (fa_pal_texel(param_8) * _494);\n            int param_9 = _505 + 2;\n            r2 += (fa_pal_texel(param_9) * _494);\n        }\n        if ((_410 < 8) && (total > 0.0))\n        {\n            vec4 _543 = vec4(total);\n            r0 /= _543;\n            r1 /= _543;\n            r2 /= _543;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _267 = cross(model[1].xyz, model[2].xyz);\n    float _271 = (dot(model[0].xyz, _267) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_267 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _271, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _271), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _628 = int(fa_skin[1].x);\n    if (_628 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _645 = uintBitsToFloat(weights[i]);\n            int _657 = base + ((int(joints[i]) + ((_645 < 0.0) ? 256 : 0)) * 3);\n            float _660 = abs(_645);\n            int param = _657;\n            r0 += (fa_prev_pal_texel(param) * _660);\n            int param_1 = _657 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _660);\n            int param_2 = _657 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _660);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _628)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _711 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_711 == 0.0)\n            {\n                break;\n            }\n            int _722 = base + (param_6 * 3);\n            total += _711;\n            int param_7 = _722;\n            r0 += (fa_prev_pal_texel(param_7) * _711);\n            int param_8 = _722 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _711);\n            int param_9 = _722 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _711);\n        }\n        if ((_628 < 8) && (total > 0.0))\n        {\n            vec4 _760 = vec4(total);\n            r0 /= _760;\n            r1 /= _760;\n            r2 /= _760;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1078 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1078;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _882;\n    if (has_prev)\n    {\n        _882 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _882 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _897 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1180 = _897.uv;\n    VertexData param_6 = _897;\n    vertex(param_6);\n    _1180 = param_6.uv;\n    mat4 _905 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _912 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _931 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _912;\n    vec4 clip = _931;\n    vec4 param_7 = _931;\n    vec4 _937 = fa_retro_snap(param_7);\n    clip = _937;\n    vec2 param_8 = _1180;\n    vec4 param_9 = _937;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_905 * _912).z;\n    fa_pre_r0 = vec3(_905[0].x, _905[1].x, _905[2].x);\n    fa_pre_r1 = vec3(_905[0].y, _905[1].y, _905[2].y);\n    fa_pre_r2 = vec3(_905[0].z, _905[1].z, _905[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_882)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _912).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1138 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1138;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "inst_name": "_231",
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
            "inst_name": "_398",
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
            "inst_name": "_878",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\nlayout(binding = 3) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _219 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_219 >> 16) & 255), float((_219 >> 8) & 255), float(_219 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _870 = int(fa_skin[0].y);\n    return (_870 == (-2)) ? fa_anim_header : _870;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _880 = fa_morph_header();\n    if (_880 < 0)\n    {\n        return;\n    }\n    int param = _880;\n    vec4 _889 = fa_pal_texel(param);\n    int _895 = min(int(_889.x), 64);\n    int _899 = int(_889.y);\n    int _904 = max(int(_889.z), 1);\n    int _908 = int(_889.w);\n    int _911 = _908 & 1;\n    int _912 = 1 + _911;\n    int _916 = _912 + ((_908 >> 1) & 1);\n    if (gl_VertexID >= _899)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _956;\n    for (int i = 0; i < _895; i++)\n    {\n        int param_1 = (_880 + 1) + (i >> 1);\n        vec4 _951 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _956 = _951.xy;\n        }\n        else\n        {\n            _956 = _951.zw;\n        }\n        int _974 = ((int(_956.x) * _899) + gl_VertexID) * _916;\n        int param_2 = _974;\n        int param_3 = _904;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _956.y);\n        if (shading)\n        {\n            if (_911 != 0)\n            {\n                int param_4 = _974 + 1;\n                int param_5 = _904;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _956.y);\n            }\n            if ((_908 & 2) != 0)\n            {\n                int param_6 = _974 + _912;\n                int param_7 = _904;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _956.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1033 = tangent;\n    vec3 _1035 = _1033.xyz + dt;\n    tangent.x = _1035.x;\n    tangent.y = _1035.y;\n    tangent.z = _1035.z;\n    bool _1049;\n    if (shading)\n    {\n        _1049 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1049 = shading;\n    }\n    if (_1049)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_908 & 2) != 0)\n        {\n            vec4 _1065 = tangent;\n            vec4 _1067 = tangent;\n            vec4 _1072 = tangent;\n            vec3 _1074 = _1072.xyz * inversesqrt(max(dot(_1065.xyz, _1067.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1074.x;\n            tangent.y = _1074.y;\n            tangent.z = _1074.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _395 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _395) & 65535u);\n    return float((weights[i >> 1] >> _395) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _441 = int(fa_skin[1].x);\n    if (_441 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _458 = uintBitsToFloat(weights[i]);\n            int _471 = base + ((int(joints[i]) + ((_458 < 0.0) ? 256 : 0)) * 3);\n            float _474 = abs(_458);\n            int param = _471;\n            r0 += (fa_pal_texel(param) * _474);\n            int param_1 = _471 + 1;\n            r1 += (fa_pal_texel(param_1) * _474);\n            int param_2 = _471 + 2;\n            r2 += (fa_pal_texel(param_2) * _474);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _441)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _525 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_525 == 0.0)\n            {\n                break;\n            }\n            int _536 = base + (param_6 * 3);\n            total += _525;\n            int param_7 = _536;\n            r0 += (fa_pal_texel(param_7) * _525);\n            int param_8 = _536 + 1;\n            r1 += (fa_pal_texel(param_8) * _525);\n            int param_9 = _536 + 2;\n            r2 += (fa_pal_texel(param_9) * _525);\n        }\n        if ((_441 < 8) && (total > 0.0))\n        {\n            vec4 _574 = vec4(total);\n            r0 /= _574;\n            r1 /= _574;\n            r2 /= _574;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _298 = cross(model[1].xyz, model[2].xyz);\n    float _302 = (dot(model[0].xyz, _298) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_298 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _302, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _302), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _147 = fa_mesh_vs_params[11].x > 0.0;\n    bool _154;\n    if (_147)\n    {\n        _154 = p.w > 0.0;\n    }\n    else\n    {\n        _154 = _147;\n    }\n    if (_154)\n    {\n        vec2 _168 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _169 = p;\n        float _172 = p.w;\n        float _183 = p.w;\n        vec2 _184 = (floor(((_169.xy / vec2(_172)) * _168) + vec2(0.5)) / _168) * _183;\n        p.x = _184.x;\n        p.y = _184.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _196;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _196 = uv * p.w;\n    }\n    else\n    {\n        _196 = uv;\n    }\n    return _196;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _659 = int(fa_skin[1].x);\n    if (_659 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _676 = uintBitsToFloat(weights[i]);\n            int _688 = base + ((int(joints[i]) + ((_676 < 0.0) ? 256 : 0)) * 3);\n            float _691 = abs(_676);\n            int param = _688;\n            r0 += (fa_prev_pal_texel(param) * _691);\n            int param_1 = _688 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _691);\n            int param_2 = _688 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _691);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _659)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _742 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_742 == 0.0)\n            {\n                break;\n            }\n            int _753 = base + (param_6 * 3);\n            total += _742;\n            int param_7 = _753;\n            r0 += (fa_prev_pal_texel(param_7) * _742);\n            int param_8 = _753 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _742);\n            int param_9 = _753 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _742);\n        }\n        if ((_659 < 8) && (total > 0.0))\n        {\n            vec4 _791 = vec4(total);\n            r0 /= _791;\n            r1 /= _791;\n            r2 /= _791;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1101 = fa_pal_texel(param);\n    int _1106 = min(int(_1101.x), 64);\n    int _1110 = int(_1101.y);\n    int _1115 = max(int(_1101.z), 1);\n    int _1119 = int(_1101.w);\n    int _1127 = (1 + (_1119 & 1)) + ((_1119 >> 1) & 1);\n    if (gl_VertexID >= _1110)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1158;\n    for (int i = 0; i < _1106; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1153 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1158 = _1153.xy;\n        }\n        else\n        {\n            _1158 = _1153.zw;\n        }\n        int param_2 = ((int(_1158.x) * _1110) + gl_VertexID) * _1127;\n        int param_3 = _1115;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1158.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1194 = int(fa_skin[0].z);\n    int hp = _1194;\n    if (_1194 == (-2))\n    {\n        hp = fa_anim_prev;\n    }\n    if (hp < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param = hp;\n    int param_1 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param) - fa_morph_offset(param_1), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1497 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1497) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1302;\n    if (has_prev)\n    {\n        _1302 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1302 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1317 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1617 = _1317.uv;\n    VertexData param_6 = _1317;\n    vertex(param_6);\n    _1617 = param_6.uv;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_7 = _1351;\n    vec4 _1357 = fa_retro_snap(param_7);\n    clip = _1357;\n    vec2 param_8 = _1617;\n    vec4 param_9 = _1357;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1302)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m0.w);\n    mat4 _1579 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1579;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_262",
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
            "inst_name": "_429",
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
            "inst_name": "_1298",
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
            "inst_name": "_221",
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
              "slot": 6,
              "stage": "fragment",
              "name": "height",
              "multisampled": false,
              "type": "2d",
              "sample_type": "float"
            }
          },
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
          {
            "slot": 11,
            "stage": "vertex",
            "name": "fa_pal_smp",
            "sampler_type": "nonfiltering"
          },
          {
            "slot": 2,
            "stage": "fragment",
            "name": "height_smp",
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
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
          },
          {
            "slot": 9,
            "stage": "fragment",
            "name": "height_height_smp",
            "view_name": "height",
            "sampler_name": "height_smp",
            "view_slot": 6,
            "sampler_slot": 2,
            "glsl_name": "height_height_smp"
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nlayout(binding = 0) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _139 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _139, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _139), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_97",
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
            "inst_name": "_191",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 21,
                "offset": 0,
                "glsl_name": "fa_mesh_vs_params"
              }
            ]
          }
        ],
        "views": [
          {
            "texture": {
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          }
        ],
        "texture_sampler_pairs": [
          {
            "slot": 0,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _86 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_86 >> 16) & 255), float((_86 >> 8) & 255), float(_86 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _284 = int(fa_skin[0].y);\n    return (_284 == (-2)) ? fa_anim_header : _284;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _294 = fa_morph_header();\n    if (_294 < 0)\n    {\n        return;\n    }\n    int param = _294;\n    vec4 _303 = fa_pal_texel(param);\n    int _309 = min(int(_303.x), 64);\n    int _313 = int(_303.y);\n    int _318 = max(int(_303.z), 1);\n    int _322 = int(_303.w);\n    int _325 = _322 & 1;\n    int _326 = 1 + _325;\n    int _330 = _326 + ((_322 >> 1) & 1);\n    if (gl_VertexID >= _313)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _370;\n    for (int i = 0; i < _309; i++)\n    {\n        int param_1 = (_294 + 1) + (i >> 1);\n        vec4 _365 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _370 = _365.xy;\n        }\n        else\n        {\n            _370 = _365.zw;\n        }\n        int _388 = ((int(_370.x) * _313) + gl_VertexID) * _330;\n        int param_2 = _388;\n        int param_3 = _318;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _370.y);\n        if (shading)\n        {\n            if (_325 != 0)\n            {\n                int param_4 = _388 + 1;\n                int param_5 = _318;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _370.y);\n            }\n            if ((_322 & 2) != 0)\n            {\n                int param_6 = _388 + _326;\n                int param_7 = _318;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _370.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _447 = tangent;\n    vec3 _449 = _447.xyz + dt;\n    tangent.x = _449.x;\n    tangent.y = _449.y;\n    tangent.z = _449.z;\n    bool _463;\n    if (shading)\n    {\n        _463 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _463 = shading;\n    }\n    if (_463)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_322 & 2) != 0)\n        {\n            vec4 _479 = tangent;\n            vec4 _481 = tangent;\n            vec4 _486 = tangent;\n            vec3 _488 = _486.xyz * inversesqrt(max(dot(_479.xyz, _481.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _488.x;\n            tangent.y = _488.y;\n            tangent.z = _488.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _169 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _169, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _169), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_127",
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
            "inst_name": "_281",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _258 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _258) & 65535u);\n    return float((weights[i >> 1] >> _258) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _305 = int(fa_skin[1].x);\n    if (_305 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _322 = uintBitsToFloat(weights[i]);\n            int _335 = base + ((int(joints[i]) + ((_322 < 0.0) ? 256 : 0)) * 3);\n            float _338 = abs(_322);\n            int param = _335;\n            r0 += (fa_pal_texel(param) * _338);\n            int param_1 = _335 + 1;\n            r1 += (fa_pal_texel(param_1) * _338);\n            int param_2 = _335 + 2;\n            r2 += (fa_pal_texel(param_2) * _338);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _305)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _389 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_389 == 0.0)\n            {\n                break;\n            }\n            int _400 = base + (param_6 * 3);\n            total += _389;\n            int param_7 = _400;\n            r0 += (fa_pal_texel(param_7) * _389);\n            int param_8 = _400 + 1;\n            r1 += (fa_pal_texel(param_8) * _389);\n            int param_9 = _400 + 2;\n            r2 += (fa_pal_texel(param_9) * _389);\n        }\n        if ((_305 < 8) && (total > 0.0))\n        {\n            vec4 _438 = vec4(total);\n            r0 /= _438;\n            r1 /= _438;\n            r2 /= _438;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _154 = cross(model[1].xyz, model[2].xyz);\n    float _158 = (dot(model[0].xyz, _154) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_154 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _158, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _158), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _566 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _566;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_116",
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
            "inst_name": "_210",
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
            "inst_name": "_292",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "slot": 6,
            "stage": "vertex",
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_material_vs[1];\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_vs_height_fa_vs_height_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _284 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _284) & 65535u);\n    return float((weights[i >> 1] >> _284) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _331 = int(fa_skin[1].x);\n    if (_331 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _348 = uintBitsToFloat(weights[i]);\n            int _361 = base + ((int(joints[i]) + ((_348 < 0.0) ? 256 : 0)) * 3);\n            float _364 = abs(_348);\n            int param = _361;\n            r0 += (fa_pal_texel(param) * _364);\n            int param_1 = _361 + 1;\n            r1 += (fa_pal_texel(param_1) * _364);\n            int param_2 = _361 + 2;\n            r2 += (fa_pal_texel(param_2) * _364);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _331)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _415 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_415 == 0.0)\n            {\n                break;\n            }\n            int _426 = base + (param_6 * 3);\n            total += _415;\n            int param_7 = _426;\n            r0 += (fa_pal_texel(param_7) * _415);\n            int param_8 = _426 + 1;\n            r1 += (fa_pal_texel(param_8) * _415);\n            int param_9 = _426 + 2;\n            r2 += (fa_pal_texel(param_9) * _415);\n        }\n        if ((_331 < 8) && (total > 0.0))\n        {\n            vec4 _464 = vec4(total);\n            r0 /= _464;\n            r1 /= _464;\n            r2 /= _464;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _102 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_102 >> 16) & 255), float((_102 >> 8) & 255), float(_102 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _543 = int(fa_skin[0].y);\n    return (_543 == (-2)) ? fa_anim_header : _543;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _553 = fa_morph_header();\n    if (_553 < 0)\n    {\n        return;\n    }\n    int param = _553;\n    vec4 _562 = fa_pal_texel(param);\n    int _568 = min(int(_562.x), 64);\n    int _572 = int(_562.y);\n    int _577 = max(int(_562.z), 1);\n    int _581 = int(_562.w);\n    int _584 = _581 & 1;\n    int _585 = 1 + _584;\n    int _589 = _585 + ((_581 >> 1) & 1);\n    if (gl_VertexID >= _572)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _629;\n    for (int i = 0; i < _568; i++)\n    {\n        int param_1 = (_553 + 1) + (i >> 1);\n        vec4 _624 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _629 = _624.xy;\n        }\n        else\n        {\n            _629 = _624.zw;\n        }\n        int _647 = ((int(_629.x) * _572) + gl_VertexID) * _589;\n        int param_2 = _647;\n        int param_3 = _577;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _629.y);\n        if (shading)\n        {\n            if (_584 != 0)\n            {\n                int param_4 = _647 + 1;\n                int param_5 = _577;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _629.y);\n            }\n            if ((_581 & 2) != 0)\n            {\n                int param_6 = _647 + _585;\n                int param_7 = _577;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _629.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _706 = tangent;\n    vec3 _708 = _706.xyz + dt;\n    tangent.x = _708.x;\n    tangent.y = _708.y;\n    tangent.z = _708.z;\n    bool _722;\n    if (shading)\n    {\n        _722 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _722 = shading;\n    }\n    if (_722)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_581 & 2) != 0)\n        {\n            vec4 _738 = tangent;\n            vec4 _740 = tangent;\n            vec4 _745 = tangent;\n            vec3 _747 = _745.xyz * inversesqrt(max(dot(_738.xyz, _740.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _747.x;\n            tangent.y = _747.y;\n            tangent.z = _747.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _180 = cross(model[1].xyz, model[2].xyz);\n    float _184 = (dot(model[0].xyz, _180) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_180 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _184, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _184), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.world_pos.y += (textureLod(fa_vs_height_fa_vs_height_smp, v.uv, 0.0).x * fa_material_vs[0].x);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _833 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _833;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "inst_name": "_142",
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
            "inst_name": "_236",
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
            "inst_name": "_318",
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
              "slot": 10,
              "stage": "vertex",
              "name": "fa_vs_height",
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
            "name": "fa_vs_height_smp",
            "sampler_type": "filtering"
          },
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
          },
          {
            "slot": 2,
            "stage": "vertex",
            "name": "fa_vs_height_fa_vs_height_smp",
            "view_name": "fa_vs_height",
            "sampler_name": "fa_vs_height_smp",
            "view_slot": 10,
            "sampler_slot": 6,
            "glsl_name": "fa_vs_height_fa_vs_height_smp"
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
