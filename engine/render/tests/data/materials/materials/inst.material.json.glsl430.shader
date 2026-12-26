{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "fff3c1a404939e4bd2f8a7eb979b0b865a7db7fc20790ec4b25e88771ec9579e",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5820[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _9032;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _9032 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _9032 = uv;\n    }\n    return _9032;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1719 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1726;\n    if (!_1719)\n    {\n        _1726 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1726 = _1719;\n    }\n    bool _1734;\n    if (!_1726)\n    {\n        _1734 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1734 = _1726;\n    }\n    bool _1741;\n    if (!_1734)\n    {\n        _1741 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1741 = _1734;\n    }\n    bool _1748;\n    if (!_1741)\n    {\n        _1748 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1748 = _1741;\n    }\n    if (_1748)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1758 = vec4(world_pos, 1.0);\n    float _1764 = dot(fa_mesh_fs_params[16], _1758);\n    if (!(_1764 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1786 = vec2(dot(fa_mesh_fs_params[14], _1758), dot(fa_mesh_fs_params[15], _1758)) / vec2(_1764);\n    int _1790 = int(fa_mesh_fs_params[18].x);\n    int _1794 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1794) + clamp(int(floor(((_1786.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1794 - 1)) * _1790)) + clamp(int(floor(((_1786.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1790 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1870 = fa_cluster_texel(param);\n    return ivec2(int(_1870.x), int(_1870.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7763 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7766 = fwidth(_7763);\n    bool _7769 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7776;\n    if (!_7769)\n    {\n        _7776 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7776 = _7769;\n    }\n    if (_7776)\n    {\n        fa_rt_slope = min(1.5 * _7766, 0.100000001490116119384765625 * _7763);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7791 = fa_cluster_lookup(param);\n    fa_cl_slot = _7791.x;\n    fa_cl_local = _7791.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _9016 = fa_linear_to_srgb(param);\n        c = _9016;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _9024 = fa_srgb_to_linear(param_1);\n            c = _9024;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _641;\n    if (i.front_facing)\n    {\n        _641 = i.world_normal;\n    }\n    else\n    {\n        _641 = -i.world_normal;\n    }\n    vec3 _665 = normalize(i.world_tangent.xyz - (_641 * dot(_641, i.world_tangent.xyz)));\n    vec3 _692 = normalize(((_665 * m.x) + ((cross(_641, _665) * i.world_tangent.w) * m.y)) + (_641 * m.z));\n    vec3 _695;\n    if (i.front_facing)\n    {\n        _695 = _692;\n    }\n    else\n    {\n        _695 = -_692;\n    }\n    return _695;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9178 = fa_tex_fix(param_2, param_3);\n    vec4 _12609 = base_t;\n    _12609.x = _9178.x;\n    _12609.y = _9178.y;\n    _12609.z = _9178.z;\n    base_t = _12609;\n    vec4 _9192 = (_12609 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12318 = i.world_normal;\n    vec2 _12341 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9227 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9227 * 2.0) - vec3(1.0);\n        bool _9234 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9241;\n        if (_9234)\n        {\n            _9241 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9241 = _9234;\n        }\n        if (_9241)\n        {\n            _12341 = m.xy;\n        }\n        else\n        {\n            vec3 _9250 = m;\n            vec2 _9252 = _9250.xy * fa_mesh_fs_params[6].x;\n            vec3 _12617 = _9250;\n            _12617.x = _9252.x;\n            _12617.y = _9252.y;\n            m = _12617;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12617;\n            _12318 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9282 = fa_tex_fix(param_12, param_13);\n    vec4 _12620 = mrt;\n    _12620.x = _9282.x;\n    _12620.y = _9282.y;\n    _12620.z = _9282.z;\n    mrt = _12620;\n    vec4 _9312 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9312.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9323 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9355 = fa_tex_fix(param_20, param_21);\n    float _12323 = fa_mesh_fs_params[20].x;\n    float _12324 = fa_mesh_fs_params[20].y;\n    float _12327 = fa_mesh_fs_params[20].z;\n    float _12326 = fa_mesh_fs_params[21].w;\n    float _12329 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12323 *= _9323.y;\n            _12324 *= _9323.z;\n            _12326 *= _9312.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12327 *= mrt.x;\n            _12329 *= mrt.w;\n        }\n    }\n    return Surface(_9192.xyz, _9192.w, _12318, clamp(fa_mesh_fs_params[5].x * _9282.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9282.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9323.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9355), _12323, _12324, fa_mesh_fs_params[21].xyz, _12326, _12327, fa_mesh_fs_params[20].w, _12329, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12341);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1950 = rect.zw - rect.xy;\n    vec2 _1954 = _1950 * atlas;\n    vec2 _1958 = ddx * _1954;\n    vec2 _1962 = ddy * _1954;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1950), clamp(0.5 * log2(max(max(dot(_1958, _1958), dot(_1962, _1962)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1995 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2002;\n    if (!_1995)\n    {\n        _2002 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2002 = _1995;\n    }\n    if (_2002)\n    {\n        return;\n    }\n    vec3 _2008 = dFdx(world_pos);\n    vec3 _2011 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2015 = fa_cluster_texel(param);\n    int _2019 = int(_2015.w);\n    if (_2019 < 1)\n    {\n        return;\n    }\n    int _2029 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2029;\n    vec4 _2033 = fa_light_texel(param_1);\n    vec2 _2036 = _2033.yz;\n    int _2040 = int(_2033.w);\n    int param_2 = _2029 + 1;\n    vec4 _2045 = fa_light_texel(param_2);\n    float _2046 = _2045.x;\n    int _2052 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2056 = int(_2015.z);\n    vec3 _2321;\n    for (int k = 0; k < _2019; k++)\n    {\n        int _2069 = _2056 + k;\n        int param_3 = _2040 + (_2069 >> 2);\n        int _2086 = (_2029 + 2) + (int(fa_light_texel(param_3)[_2069 & 3]) * 7);\n        int param_4 = _2086 + 6;\n        vec4 _2091 = fa_light_texel(param_4);\n        if (((int(_2091.w + 0.5) >> _2052) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2086;\n        vec4 _2106 = fa_light_texel(param_5);\n        int param_6 = _2086 + 1;\n        vec4 _2111 = fa_light_texel(param_6);\n        int param_7 = _2086 + 2;\n        vec4 _2116 = fa_light_texel(param_7);\n        vec3 _2119 = _2106.xyz;\n        float _2124 = dot(_2119, world_pos) + _2106.w;\n        vec3 _2126 = _2111.xyz;\n        float _2131 = dot(_2126, world_pos) + _2111.w;\n        vec3 _2133 = _2116.xyz;\n        float _2138 = dot(_2133, world_pos) + _2116.w;\n        bool _2143 = abs(_2124) > 0.5;\n        bool _2151;\n        if (!_2143)\n        {\n            _2151 = abs(_2131) > 0.5;\n        }\n        else\n        {\n            _2151 = _2143;\n        }\n        bool _2159;\n        if (!_2151)\n        {\n            _2159 = abs(_2138) > 0.5;\n        }\n        else\n        {\n            _2159 = _2151;\n        }\n        if (_2159)\n        {\n            continue;\n        }\n        float _2174 = clamp(dot(geo_normal, normalize(_2133)) * _2091.z, 0.0, 1.0);\n        if (_2174 <= 0.0)\n        {\n            continue;\n        }\n        float _2194 = (clamp((0.5 - abs(_2138)) * 10.0, 0.0, 1.0) * _2174) * _2091.x;\n        vec2 _2202 = vec2(_2124 + 0.5, 0.5 - _2131);\n        vec2 _2212 = vec2(dot(_2119, _2008), dot(_2126, _2008));\n        vec2 _2222 = vec2(dot(_2119, _2011), dot(_2126, _2011));\n        int param_8 = _2086 + 5;\n        vec4 _2227 = fa_light_texel(param_8);\n        int param_9 = _2086 + 3;\n        vec4 _2232 = fa_light_texel(param_9);\n        int param_10 = _2086 + 4;\n        vec4 _2237 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2227.xyz;\n        bool _2247 = _2232.z > _2232.x;\n        if (_2247)\n        {\n            vec4 param_11 = _2232;\n            vec2 param_12 = _2202;\n            vec2 param_13 = _2036;\n            vec2 param_14 = _2212;\n            vec2 param_15 = _2222;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2046 > 0.5) && (_2046 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2273 = fa_dc_to_linear(param_16);\n                vec4 _12419 = tx;\n                _12419.x = _2273.x;\n                _12419.y = _2273.y;\n                _12419.z = _2273.z;\n                tx = _12419;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2194 * tex_a) * _2227.w, 0.0, 1.0)));\n        if (_2237.z > _2237.x)\n        {\n            vec4 param_17 = _2237;\n            vec2 param_18 = _2202;\n            vec2 param_19 = _2036;\n            vec2 param_20 = _2212;\n            vec2 param_21 = _2222;\n            vec4 _2317 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2046 > 1.5)\n            {\n                vec3 param_22 = _2317.xyz;\n                vec3 _2327 = fa_dc_to_srgb(param_22);\n                _2321 = _2327;\n            }\n            else\n            {\n                _2321 = _2317.xyz;\n            }\n            vec3 _2336 = (_2321 * 2.0) - vec3(1.0);\n            vec2 _2341 = _2336.xy * _2091.y;\n            vec3 _2363 = (normalize(_2119) * _2341.x) + (normalize(_2126) * _2341.y);\n            vec3 _2366 = normalize(normal);\n            normal = normalize(mix(_2366, normalize((_2366 * max(_2336.z, 0.0500000007450580596923828125)) + (_2363 - (_2366 * dot(_2366, _2363)))), vec3(clamp(_2194 * (_2247 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9684 = ix < org.x;\n    bool _9693;\n    if (!_9684)\n    {\n        _9693 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9693 = _9684;\n    }\n    bool _9701;\n    if (!_9693)\n    {\n        _9701 = iz < org.y;\n    }\n    else\n    {\n        _9701 = _9693;\n    }\n    bool _9710;\n    if (!_9701)\n    {\n        _9710 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9710 = _9701;\n    }\n    if (_9710)\n    {\n        return 0.0;\n    }\n    int _9720 = ((ix & 31) * 32) + (iz & 31);\n    int _9725 = base + (_9720 >> 2);\n    vec4 _9736 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9725 & 1023, _9725 >> 10), 0);\n    int _9739 = _9720 & 3;\n    float _9743;\n    if (_9739 == 0)\n    {\n        _9743 = _9736.x;\n    }\n    else\n    {\n        float _9751;\n        if (_9739 == 1)\n        {\n            _9751 = _9736.y;\n        }\n        else\n        {\n            float _9759;\n            if (_9739 == 2)\n            {\n                _9759 = _9736.z;\n            }\n            else\n            {\n                _9759 = _9736.w;\n            }\n            _9751 = _9759;\n        }\n        _9743 = _9751;\n    }\n    return float(y < (_9743 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9789 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9794 = _9789.xz - vec2(0.5);\n    vec2 _9797 = floor(_9794);\n    vec2 _9801 = _9794 - _9797;\n    int _9805 = int(_9797.x);\n    int _9809 = int(_9797.y);\n    int _9813 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9821 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9805;\n    int param_1 = _9809;\n    float _9829 = _9789.y;\n    float param_2 = _9829;\n    int param_3 = _9813;\n    ivec2 param_4 = _9821;\n    int _9837 = _9805 + 1;\n    int param_5 = _9837;\n    int param_6 = _9809;\n    float param_7 = _9829;\n    int param_8 = _9813;\n    ivec2 param_9 = _9821;\n    int _9851 = _9809 + 1;\n    int param_10 = _9805;\n    int param_11 = _9851;\n    float param_12 = _9829;\n    int param_13 = _9813;\n    ivec2 param_14 = _9821;\n    int param_15 = _9837;\n    int param_16 = _9851;\n    float param_17 = _9829;\n    int param_18 = _9813;\n    ivec2 param_19 = _9821;\n    float _9881 = _9801.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9881), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9881), _9801.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9471 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9481 = _9471 + vec3(dot(_9471, _9471.yzx + vec3(33.3300018310546875)));\n    return fract((_9481.x + _9481.y) * _9481.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9495 = floor(p);\n    vec2 _9498 = fract(p);\n    vec2 _9506 = (_9498 * _9498) * (vec2(3.0) - (_9498 * 2.0));\n    vec2 _9511 = mod(_9495, vec2(period));\n    vec2 _9518 = mod(_9495 + vec2(1.0), vec2(period));\n    vec2 param = _9511;\n    vec2 param_1 = vec2(_9518.x, _9511.y);\n    float _9530 = _9506.x;\n    vec2 param_2 = vec2(_9511.x, _9518.y);\n    vec2 param_3 = _9518;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9530), mix(fa_hash21(param_2), fa_hash21(param_3), _9530), _9506.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9573 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9573 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9581 = xz * 3.0;\n    vec2 _9587 = mod(floor(_9581), vec2(3840.0));\n    vec2 param = _9587 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9605 = fract(_9581) - vec2(0.5);\n    vec2 param_1 = _9587 + vec2(3.0);\n    vec2 param_2 = _9587 + vec2(29.0);\n    vec2 _9623 = _9605 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9587 + vec2(17.0);\n    float _9635 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9638 = length(_9623);\n    float _9643 = _9638 - (_9635 * 0.3499999940395355224609375);\n    return (_9623 / vec2(max(_9638, 9.9999997473787516355514526367188e-05))) * ((sin(_9643 * 70.0) * (((1.0 - _9635) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9643)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9605.x), abs(_9605.y))))) * _9573);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9897 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9897;\n    float _9901 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9901;\n    float _9905 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9905;\n    if (((_9897 <= 0.0) && (_9901 <= 0.0)) && (_9905 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9923 = 1.0 - fa_shelter(param);\n    float _9925 = wet;\n    float _9926 = _9925 * _9923;\n    wet = _9926;\n    float _9928 = snow;\n    float _9929 = _9928 * _9923;\n    snow = _9929;\n    float _9931 = pud;\n    float _9932 = _9931 * _9923;\n    pud = _9932;\n    if (((_9926 <= 0.0) && (_9929 <= 0.0)) && (_9932 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9947 = s.normal;\n    float _9951 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9947).y);\n    float _9954 = s.metallic;\n    float _9956 = 1.0 - clamp(_9954, 0.0, 1.0);\n    float _9960 = 1.0 - _9951;\n    float _9961 = wet * _9960;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9961) * _9956));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9961);\n    float _9984 = (0.300000011920928955078125 * _9961) * _9956;\n    if (_9984 > s.clearcoat)\n    {\n        s.clearcoat = _9984;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9997;\n    if (pud > 0.0)\n    {\n        _9997 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9997 = 0.0;\n    }\n    if (_9997 > 0.0)\n    {\n        vec2 _10015 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _10015 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_10015 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _10048 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9997) * _9960;\n        if (_10048 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_10048));\n            float _10063 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_10063 > 0.0)\n            {\n                vec2 param_5 = _10015;\n                float param_6 = _10063;\n                float param_7 = fa_footprint;\n                vec2 _10075 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_10075.x, 0.0, _10075.y) * _10048);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _10048));\n            s.metallic *= (1.0 - _10048);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _10048);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _10048);\n            s.clearcoat = max(s.clearcoat, _10048);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9951 * 0.949999988079071044921875));\n    s.metallic *= _9960;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9951);\n    s.clearcoat *= _9960;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5745 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5753 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5756 = int(_5745);\n    int _5759 = int(_5753);\n    float _5769 = _5753 - float(_5759);\n    int _5824 = (_5756 * 9) + _5759;\n    int _5844 = ((_5756 + 1) * 9) + _5759;\n    return mix(mix(_5820[_5824], _5820[_5824 + 1], _5769), mix(_5820[_5844], _5820[_5844 + 1], _5769), _5745 - float(_5756));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12227 = false;\n    float _12228 = 1.0;\n    float _12229 = 1.0;\n    float _12230 = 1.0;\n    float _12231 = 0.0;\n    float _12232 = 0.0;\n    float _12233 = 0.0;\n    float _12234 = 0.0;\n    float _12236 = 1.0;\n    bool _12237 = false;\n    vec3 _12238 = vec3(0.0);\n    float _12239 = 1.0;\n    float _12240 = 1.0;\n    float _12241 = 1.0;\n    float _12242 = 0.0;\n    float _12243 = 0.0;\n    vec3 _12244 = vec3(1.0, 0.0, 0.0);\n    vec3 _12245 = vec3(0.0, 0.0, 1.0);\n    float _12246 = 1.0;\n    float _12247 = 1.0;\n    bool _12248 = false;\n    float _12249 = 0.0;\n    vec3 _12250 = vec3(1.0, 0.0, 0.0);\n    float _12251 = 0.0;\n    float _12252 = 0.0;\n    vec3 _12253 = vec3(1.0);\n    float _12254 = 0.0;\n    float _5903 = clamp(s.specular, 0.0, 1.0);\n    float _5907 = clamp(s.ior, 1.0, 3.0);\n    bool _5912 = (_5903 != 1.0) || (_5907 != 1.5);\n    bool _5920;\n    if (!_5912)\n    {\n        _5920 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5920 = _5912;\n    }\n    if (_5920)\n    {\n        float _5928 = (_5907 - 1.0) / (_5907 + 1.0);\n        f0 = mix(min(vec3(_5928 * _5928) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5903, s.albedo, vec3(metallic));\n        _12228 = mix(_5903, 1.0, metallic);\n        _12227 = true;\n    }\n    float _5955 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5955 > 0.0)\n    {\n        float _5963 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12231 = _5955;\n        _12232 = _5963;\n        float _5970 = _5963 * _5963;\n        _12233 = _5970;\n        _12234 = _5970 * _5970;\n        float _5982 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12236 = _5982;\n        _12229 = 1.0 - (_5955 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5982, 0.0, 1.0), 5.0))));\n        _12227 = true;\n    }\n    vec3 _6001 = max(s.sheen_color, vec3(0.0));\n    float _6010 = max(_6001.x, max(_6001.y, _6001.z));\n    if (_6010 > 0.0)\n    {\n        float _6018 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12237 = true;\n        _12238 = _6001;\n        _12239 = _6018;\n        _12240 = _6018 * _6018;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _6018;\n        float _6035 = fa_sheen_albedo(param, param_1);\n        _12242 = _6035;\n        _12241 = 1.0 - min(_6010 * _6035, 1.0);\n        _12227 = true;\n    }\n    _12230 = _12229 * _12241;\n    float _6054 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_6054 != 0.0)\n    {\n        vec3 _6069 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _6069;\n        if (dot(_6069, _6069) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6081 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_6081.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6081.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6081.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6085 = t;\n        vec3 _6086 = normalize(_6085);\n        t = _6086;\n        vec3 _6111 = normalize((_6086 * cos(s.anisotropy_rotation)) + ((cross(n, _6086) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12244 = _6111;\n        _12245 = cross(n, _6111);\n        float _6121 = roughness * roughness;\n        float _6127 = mix(_6121, 1.0, _6054 * _6054);\n        bool _6129 = _6054 > 0.0;\n        _12246 = _6129 ? _6127 : _6121;\n        _12247 = _6129 ? _6121 : _6127;\n        _12243 = _6054;\n        _12227 = true;\n    }\n    float _6146 = clamp(s.hair, 0.0, 1.0);\n    if (_6146 > 0.0)\n    {\n        vec3 _6161 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _6161;\n        if (dot(_6161, _6161) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6172 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6172.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6172.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6172.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6176 = t_1;\n        vec3 _6177 = normalize(_6176);\n        t_1 = _6177;\n        vec3 _6186 = cross(n, _6177) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12250 = normalize((t_1 * s.hair_flow.x) + (_6186 * s.hair_flow.y));\n        }\n        else\n        {\n            _12250 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6186 * sin(s.anisotropy_rotation)));\n        }\n        _12248 = true;\n        _12249 = _6146;\n        _12251 = clamp(s.hair_shift, -1.0, 1.0);\n        _12252 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12253 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12254 = clamp(s.hair_wrap, 0.0, 1.0) * _6146;\n        _12227 = true;\n    }\n    return FaLayers(_12227, _12228, _12229, _12230, _12231, _12232, _12233, _12234, i.world_normal, _12236, _12237, _12238, _12239, _12240, _12241, _12242, _12243, _12244, _12245, _12246, _12247, _12248, _12249, _12250, _12251, _12252, _12253, _12254);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4905 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4905;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5557 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5562 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5557 > 0.0005000000237487256526947021484375)\n    {\n        if (_5562)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5557;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5557;\n        }\n    }\n    bool _5612 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5612)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5643 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5643)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5562 || _5612) || _5643)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4925 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4928 = _4925.x;\n    float _4930 = _4925.z;\n    vec2 e = vec2(_4928, _4930);\n    if (_4925.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4930)) * ((_4928 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4928)) * ((_4930 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10163 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10168 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10173 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10178 = fa_light_texel(param_3);\n    bool _10181 = _10178.z < 0.5;\n    bool _10189;\n    if (!_10181)\n    {\n        _10189 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10189 = _10181;\n    }\n    if (_10189)\n    {\n        return vec3(0.0);\n    }\n    float _10196 = max(_10163.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10199 = _10168.xyz;\n    vec3 _10203 = _10163.xyz;\n    vec3 _10207 = (fa_world_pos - _10203) / vec3(_10196);\n    vec3 _10216 = min(_10207 + vec3(0.5), (_10199 - vec3(0.5)) - _10207);\n    float _10225 = min(_10216.x, min(_10216.y, _10216.z));\n    if (!(_10225 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10240 = _10199 - vec3(1.0);\n    vec3 _10241 = clamp(_10207, vec3(0.0), _10240);\n    vec3 _10249 = min(floor(_10241), max(_10199 - vec3(2.0), vec3(0.0)));\n    vec3 _10253 = _10241 - _10249;\n    vec3 _10264 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10196));\n    int _10269 = int(_10173.y + 0.5);\n    float _10274 = 0.3257350027561187744140625 * n.y;\n    float _10278 = 0.3257350027561187744140625 * n.z;\n    float _10282 = 0.3257350027561187744140625 * n.x;\n    float _10289 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10296 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10305 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10312 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10325 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10332 = 8 + int(_10178.w);\n    float _10359;\n    float _10372;\n    float _10386;\n    for (int k = 0; k < _10332; k++)\n    {\n        float _10345 = float(k & 1);\n        float _10349 = float((k >> 1) & 1);\n        float _10353 = float((k >> 2) & 1);\n        if (_10345 > 0.5)\n        {\n            _10359 = _10253.x;\n        }\n        else\n        {\n            _10359 = 1.0 - _10253.x;\n        }\n        if (_10349 > 0.5)\n        {\n            _10372 = _10253.y;\n        }\n        else\n        {\n            _10372 = 1.0 - _10253.y;\n        }\n        if (_10353 > 0.5)\n        {\n            _10386 = _10253.z;\n        }\n        else\n        {\n            _10386 = 1.0 - _10253.z;\n        }\n        float _10396 = (_10359 * _10372) * _10386;\n        if (!(_10396 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10409 = min(_10249 + vec3(_10345, _10349, _10353), _10240);\n        int _10429 = int(((_10173.x + _10409.x) + (_10168.x * (_10409.y + (_10168.y * _10409.z)))) + 0.5);\n        vec2 _10443 = vec2(float(_10429 % _10269) * 10.0, 1024.0 + (float(_10429 / _10269) * 11.0));\n        vec2 param_4 = _10443 + vec2(9.5, 10.5);\n        vec4 _10451 = fa_gi_fetch(param_4);\n        bool _10454 = _10451.y < 0.5;\n        bool _10463;\n        if (!_10454)\n        {\n            _10463 = _10451.x > _10178.y;\n        }\n        else\n        {\n            _10463 = _10454;\n        }\n        if (_10463)\n        {\n            continue;\n        }\n        vec3 _10475 = _10264 - (_10203 + (_10409 * _10196));\n        float _10478 = length(_10475);\n        vec3 _10484 = _10475 / vec3(max(_10478, 9.9999997473787516355514526367188e-05));\n        float _10494 = max(9.9999997473787516355514526367188e-05, (dot(-_10484, n) + 1.0) * 0.5);\n        float w = _10396 * (_10494 * _10494);\n        vec3 param_5 = _10484;\n        vec2 param_6 = (_10443 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10513 = fa_gi_fetch(param_6);\n        float _10520 = _10478 / max(_10173.z, 9.9999997473787516355514526367188e-05);\n        float _10523 = _10513.x;\n        if (_10520 > _10523)\n        {\n            float _10536 = max(_10513.y - (_10523 * _10523), 0.0);\n            float _10541 = _10520 - _10523;\n            float _10550 = _10536 / max(_10536 + (_10541 * _10541), 9.9999999600419720025001879548654e-13);\n            w *= ((_10550 * _10550) * _10550);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10443 + vec2(0.5, 10.5);\n        vec2 param_8 = _10443 + vec2(1.5, 10.5);\n        vec2 param_9 = _10443 + vec2(2.5, 10.5);\n        vec2 param_10 = _10443 + vec2(3.5, 10.5);\n        vec2 param_11 = _10443 + vec2(4.5, 10.5);\n        vec2 param_12 = _10443 + vec2(5.5, 10.5);\n        vec2 param_13 = _10443 + vec2(6.5, 10.5);\n        vec2 param_14 = _10443 + vec2(7.5, 10.5);\n        vec2 param_15 = _10443 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10274)) + (fa_gi_fetch(param_9).xyz * _10278)) + (fa_gi_fetch(param_10).xyz * _10282)) + (fa_gi_fetch(param_11).xyz * _10289)) + (fa_gi_fetch(param_12).xyz * _10296)) + (fa_gi_fetch(param_13).xyz * _10305)) + (fa_gi_fetch(param_14).xyz * _10312)) + (fa_gi_fetch(param_15).xyz * _10325)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10225 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10674;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10674 = _10178.x;\n    }\n    else\n    {\n        _10674 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10173.w * _10674);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10695 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10703;\n    if (_10695)\n    {\n        _10703 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10703 = _10695;\n    }\n    vec4 _10704;\n    if (_10703)\n    {\n        _10704 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10704 = fa_mesh_fs_params[0];\n    }\n    vec3 _10716 = normalize(_10704.xyz - fa_world_pos);\n    int _10721 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10726 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10726) && (k < 8); k++)\n    {\n        int param = _10721 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10716;\n        vec3 _10751 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10756 = param_3 * left;\n        acc += (_10751 * _10756);\n        left -= _10756;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10785 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10785;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10827 = vec4(fa_world_pos, 1.0);\n        vec2 _10846 = vec2(dot(fa_mesh_fs_params[26], _10827), dot(fa_mesh_fs_params[27], _10827)) / vec2(max(dot(fa_mesh_fs_params[28], _10827), 9.9999997473787516355514526367188e-05));\n        float _10855;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10855 = (_10846.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10855 = 0.5 - (_10846.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10846.x * 0.5) + 0.5, _10855) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7733;\n    if (fa_lm.z > 0.5)\n    {\n        _7733 = 0.0;\n    }\n    else\n    {\n        _7733 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7744 = _7733 < 1.0;\n    bool _7750;\n    if (_7744)\n    {\n        int param = li;\n        _7750 = fa_light_baked(param);\n    }\n    else\n    {\n        _7750 = _7744;\n    }\n    return _7750 ? _7733 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7964 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7970;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7970 = normalize(_7964);\n    }\n    else\n    {\n        _7970 = normalize(_7964 - world_pos);\n    }\n    vec3 _7985;\n    if (dot(gn, _7970) < 0.0)\n    {\n        _7985 = -gn;\n    }\n    else\n    {\n        _7985 = gn;\n    }\n    return _7985;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _945 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _958 = (c - (ru * hx)) - p;\n        vec3 _964 = ru * (2.0 * hx);\n        float _970 = max(dot(_964, _964), 9.9999999392252902907785028219223e-09);\n        float _974 = dot(_958, _964);\n        float t = clamp((-_974) / _970, 0.0, 1.0);\n        if (_945)\n        {\n            float _989 = dot(r, _964);\n            float _995 = _970 - (_989 * _989);\n            if (abs(_995) > (9.9999997473787516355514526367188e-06 * _970))\n            {\n                t = clamp(((dot(r, _958) * _989) - _974) / _995, 0.0, 1.0);\n            }\n        }\n        return (p + _958) + (_964 * t);\n    }\n    vec3 q = p;\n    float _1027 = dot(r, axis);\n    bool _1035;\n    if (_945)\n    {\n        _1035 = abs(_1027) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1035 = _945;\n    }\n    if (_1035)\n    {\n        float _1045 = dot(c - p, axis) / _1027;\n        if (_1045 > 0.0)\n        {\n            q = p + (r * _1045);\n        }\n    }\n    vec3 _1058 = q - c;\n    vec2 xy = vec2(dot(_1058, ru), dot(_1058, uu));\n    if (shape > 0.5)\n    {\n        float _1073 = length(xy);\n        if (_1073 > hx)\n        {\n            xy *= (hx / _1073);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _707 = abs(d);\n    float _709 = _707.x;\n    float _711 = _707.y;\n    bool _712 = _709 >= _711;\n    bool _720;\n    if (_712)\n    {\n        _720 = _709 >= _707.z;\n    }\n    else\n    {\n        _720 = _712;\n    }\n    int _721;\n    if (_720)\n    {\n        _721 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _735;\n        if (_711 >= _707.z)\n        {\n            _735 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _735 = (d.z > 0.0) ? 4 : 5;\n        }\n        _721 = _735;\n    }\n    return _721;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _865 = dot(d, right);\n    float _869 = dot(d, up);\n    float _880;\n    if (((_865 * _865) + (_869 * _869)) > 1.0000000133514319600180897396058e-10)\n    {\n        _880 = atan(_869, _865) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _880 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_880 - floor(_880)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1111 = fa_light_base(param);\n    bool _1115 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1111;\n    vec4 _1119 = fa_light_texel(param_1);\n    int param_2 = _1111 + 1;\n    vec4 _1124 = fa_light_texel(param_2);\n    float _1127 = _1124.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1139 = _1115 && (_1127 > 2.5);\n    fa_light_is_area = _1139;\n    bool _1141 = _1127 < 0.5;\n    vec3 l;\n    if (_1141)\n    {\n        l = normalize(_1119.xyz);\n        if (_1115)\n        {\n            int param_3 = _1111 + 6;\n            vec4 _1155 = fa_light_texel(param_3);\n            if (_1155.z > 0.5)\n            {\n                int param_4 = _1111 + 4;\n                vec4 _1165 = fa_light_texel(param_4);\n                int param_5 = _1111 + 5;\n                vec4 _1170 = fa_light_texel(param_5);\n                vec2 param_6 = _1155.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1165.xyz) * _1165.w, (-dot(world_pos, _1170.xyz)) * _1170.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1200 = _1119.xyz;\n        vec3 _1202 = _1200 - world_pos;\n        vec3 to_light = _1202;\n        float _1205 = length(_1202);\n        float reach = _1205;\n        bool front = true;\n        if (_1139)\n        {\n            int param_8 = _1111 + 7;\n            reach = max(_1205 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1111 + 4;\n            vec4 _1229 = fa_light_texel(param_9);\n            int param_10 = _1111 + 5;\n            vec4 _1234 = fa_light_texel(param_10);\n            int param_11 = _1111 + 6;\n            vec4 _1239 = fa_light_texel(param_11);\n            float _1240 = _1239.w;\n            int param_12 = _1111 + 2;\n            vec3 _1247 = normalize(fa_light_texel(param_12).xyz);\n            bool _1249 = _1240 > 1.5;\n            bool _1257;\n            if (!_1249)\n            {\n                _1257 = dot(_1247, to_light) < 0.0;\n            }\n            else\n            {\n                _1257 = _1249;\n            }\n            front = _1257;\n            vec3 r = vec3(0.0);\n            bool _1264 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1275;\n            if (_1264)\n            {\n                _1275 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1275 = _1264;\n            }\n            vec4 _1276;\n            if (_1275)\n            {\n                _1276 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1276 = fa_mesh_fs_params[0];\n            }\n            vec3 _1289 = _1276.xyz - world_pos;\n            bool _1293 = dot(n, n) > 0.5;\n            bool _1301;\n            if (_1293)\n            {\n                _1301 = dot(_1289, _1289) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1301 = _1293;\n            }\n            if (_1301)\n            {\n                r = reflect(-normalize(_1289), normalize(n));\n            }\n            vec3 param_13 = _1200;\n            vec3 param_14 = _1247;\n            vec3 param_15 = _1229.xyz;\n            vec3 param_16 = _1234.xyz;\n            float param_17 = _1229.w;\n            float param_18 = _1234.w;\n            float param_19 = _1240;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1337 = length(to_light);\n        dist = _1337;\n        l = to_light / vec3(max(_1337, 9.9999997473787516355514526367188e-05));\n        float _1351 = reach / max(_1119.w, 0.001000000047497451305389404296875);\n        float _1357 = clamp(1.0 - (_1351 * _1351), 0.0, 1.0);\n        float _1359;\n        if (front)\n        {\n            _1359 = _1357 * _1357;\n        }\n        else\n        {\n            _1359 = 0.0;\n        }\n        atten = _1359;\n        bool _1370 = _1127 < 2.5;\n        if ((_1127 > 1.5) && _1370)\n        {\n            int param_22 = _1111 + 2;\n            vec4 _1378 = fa_light_texel(param_22);\n            float _1388 = _1378.w;\n            int param_23 = _1111 + 3;\n            vec4 _1393 = fa_light_texel(param_23);\n            float _1394 = _1393.x;\n            float cos_inner = _1394;\n            if (_1394 > 1.5)\n            {\n                cos_inner = mix(_1388, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1388, cos_inner, dot(-l, normalize(_1378.xyz)));\n        }\n        if (_1115 && (_1127 < 1.5))\n        {\n            int param_24 = _1111 + 6;\n            vec4 _1418 = fa_light_texel(param_24);\n            if (_1418.z > 0.5)\n            {\n                vec3 _1426 = -to_light;\n                int param_25 = _1111 + 4;\n                int param_26 = _1111 + 5;\n                vec3 _1440 = fa_light_texel(param_25).xyz;\n                vec3 _1444 = fa_light_texel(param_26).xyz;\n                vec3 _1453 = vec3(dot(_1426, _1440), dot(_1426, _1444), dot(_1426, cross(_1440, _1444)));\n                vec3 param_27 = _1453;\n                int _1457 = fa_cube_face(param_27);\n                int param_28 = _1457;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1484 = vec2(dot(_1453, cross(param_29, param_30)), dot(_1453, param_30)) / vec2(max(dot(_1453, param_29), 9.9999997473787516355514526367188e-05));\n                int _1488 = _1457 / 3;\n                vec2 param_31 = _1418.xy + (vec2(float(_1457 - (_1488 * 3)), float(_1488)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1484.x), 0.5 - (0.5 * _1484.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1111 + 7;\n            vec4 _1518 = fa_light_texel(param_33);\n            if (_1518.z > 0.5)\n            {\n                int param_34 = _1111 + 2;\n                int param_35 = _1111 + 4;\n                int param_36 = _1111 + 5;\n                vec2 param_37 = _1518.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1115 && _1370)\n            {\n                int param_42 = _1111 + 6;\n                vec4 _1565 = fa_light_texel(param_42);\n                int param_43 = _1111 + 7;\n                vec4 _1570 = fa_light_texel(param_43);\n                bool _1573 = _1565.z > 0.5;\n                bool _1580;\n                if (!_1573)\n                {\n                    _1580 = _1570.z > 0.5;\n                }\n                else\n                {\n                    _1580 = _1573;\n                }\n                if (_1580)\n                {\n                    int param_44 = _1111 + 2;\n                    vec4 _1587 = fa_light_texel(param_44);\n                    vec3 _1591 = normalize(_1587.xyz);\n                    int param_45 = _1111 + 4;\n                    vec4 _1596 = fa_light_texel(param_45);\n                    int param_46 = _1111 + 5;\n                    vec4 _1601 = fa_light_texel(param_46);\n                    if (_1573)\n                    {\n                        vec3 _1609 = -to_light;\n                        float _1616 = _1587.w;\n                        float _1632 = 0.5 / max(dot(_1609, _1591) * (sqrt(max(1.0 - (_1616 * _1616), 0.0)) / max(_1616, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1565.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1609, _1596.xyz) * _1632), 0.5 - (dot(_1609, _1601.xyz) * _1632));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1570.z > 0.5)\n                    {\n                        vec2 param_49 = _1570.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1591;\n                        vec3 param_52 = _1596.xyz;\n                        vec3 param_53 = _1601.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12215 = _1124.xyz * atten;\n    if (_1115)\n    {\n        _12215 *= fa_light_tint;\n    }\n    int _1701;\n    if (_1141)\n    {\n        _1701 = 0;\n    }\n    else\n    {\n        _1701 = ((_1127 > 1.5) && (_1127 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12215, atten, 1.0, dist, _1701);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2445;\n    if (i == 0)\n    {\n        _2445 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2463;\n        if (i == 1)\n        {\n            _2463 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2471;\n            if (i == 2)\n            {\n                _2471 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2471 = fa_shadows[24].w;\n            }\n            _2463 = _2471;\n        }\n        _2445 = _2463;\n    }\n    return _2445;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _2908 = fa_vsm_texel(param);\n    int _2911 = entry & 3;\n    float _2914;\n    if (_2911 == 0)\n    {\n        _2914 = _2908.x;\n    }\n    else\n    {\n        float _2922;\n        if (_2911 == 1)\n        {\n            _2922 = _2908.y;\n        }\n        else\n        {\n            float _2930;\n            if (_2911 == 2)\n            {\n                _2930 = _2908.z;\n            }\n            else\n            {\n                _2930 = _2908.w;\n            }\n            _2922 = _2930;\n        }\n        _2914 = _2922;\n    }\n    return _2914;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _2957 = 0.125 * exp2(float(level));\n    float _2963 = exp2(float(got - level));\n    float _2986 = _2957 * _2963;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_2957)) + vec2(0.5))) / vec2(_2963)) * _2986), _2986, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3005 = 0.125 * exp2(float(level));\n    vec2 _3014 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3005));\n    float _3016 = _3014.x;\n    bool _3017 = _3016 < 0.0;\n    bool _3024;\n    if (!_3017)\n    {\n        _3024 = _3014.y < 0.0;\n    }\n    else\n    {\n        _3024 = _3017;\n    }\n    bool _3031;\n    if (!_3024)\n    {\n        _3031 = _3016 >= 64.0;\n    }\n    else\n    {\n        _3031 = _3024;\n    }\n    bool _3038;\n    if (!_3031)\n    {\n        _3038 = _3014.y >= 64.0;\n    }\n    else\n    {\n        _3038 = _3031;\n    }\n    if (_3038)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3054 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3014)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3054.y * 64) + _3054.x;\n    float _3066 = fa_vsm_entry(param, param_1);\n    if (_3066 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3078 = (int(_3066 + 0.5) >> 14) & 15;\n    if (_3078 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3078;\n        vec2 param_4 = _3014;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3066);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3014 * _3005), _3005, _3066);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3115 = int(found.w + 0.5);\n    int _3123 = (_3115 & 16383) - 1;\n    int _3129 = int(fa_shadows[44].w + 0.5);\n    float _3133 = found.z * 0.0078125;\n    float _3138;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3138 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3138 = found.z * 0.01171875;\n    }\n    float _3151 = _3138 * b.z;\n    int _3177 = _3123 / _3129;\n    vec2 _3193 = (vec2(float(_3123 - (_3177 * _3129)), float(_3177)) * 136.0) + vec2(4.0, 4.0 + fa_shadows[46].w);\n    uv = (_3193 + clamp((((a.xy + (a.zw * _3151)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3193 - vec2(3.5)) / fa_shadows[46].xy, (_3193 + vec2(131.5)) / fa_shadows[46].xy);\n    float _3225 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3230;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3230 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3230 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3151)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3230 * (1.0 + (0.5 * b.w))) / _3225), _3133, _3225, ((_3133 * min(b.w, 3.0)) * 0.5) / _3225);\n    fa_vsm_fresh = float(_3115 >> 18);\n    return (_3115 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2755 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2760 = clamp(dot(n, l), 0.0, 1.0);\n    float _2766 = sqrt(1.0 - (_2760 * _2760));\n    float _2774 = min(_2766 / max(_2760, 0.20000000298023223876953125), 4.0);\n    float _2779;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2779 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2779 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2804 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2779 * _2766)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2804.xy;\n    z = vec4(0.0);\n    float _2812 = _2804.x;\n    bool _2815 = _2812 < rect.x;\n    bool _2824;\n    if (!_2815)\n    {\n        _2824 = _2812 > rect.z;\n    }\n    else\n    {\n        _2824 = _2815;\n    }\n    bool _2833;\n    if (!_2824)\n    {\n        _2833 = _2804.y < rect.y;\n    }\n    else\n    {\n        _2833 = _2824;\n    }\n    bool _2842;\n    if (!_2833)\n    {\n        _2842 = _2804.y > rect.w;\n    }\n    else\n    {\n        _2842 = _2833;\n    }\n    bool _2849;\n    if (!_2842)\n    {\n        _2849 = _2804.z > 1.0;\n    }\n    else\n    {\n        _2849 = _2842;\n    }\n    if (_2849)\n    {\n        return false;\n    }\n    float _2858;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2858 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2858 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2804.z - ((_2858 * (1.0 + (0.5 * _2774))) / _2755), fa_shadows[ci * 1 + 20].x, _2755, ((fa_shadows[ci * 1 + 20].x * min(_2774, 3.0)) * 0.5) / _2755);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2504 = fa_shadow_depth(param, param_1);\n    float _2508;\n    if (conv.x < 0.5)\n    {\n        _2508 = _2504;\n    }\n    else\n    {\n        _2508 = (conv.y * conv.z) / (conv.z - (_2504 * (conv.z - conv.y)));\n    }\n    return _2508;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2406;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2406 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2406 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2406, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2554 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2560 = vec2(cos(_2554), sin(_2554));\n    vec2 dir = _2560;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2569;\n        if (k < 0.0)\n        {\n            _2569 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2569 = k;\n        }\n        float _2592 = clamp((_2569 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2610 = sqrt((float(i) + 0.5) * 0.0625) * _2592;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2610));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2624 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2624 < (zr - (_2610 * plane)))\n            {\n                sum += _2624;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2652 = sum / cnt;\n        float _2662;\n        if (k < 0.0)\n        {\n            _2662 = (-k) / max(_2652, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2662 = k;\n        }\n        fa_shadow_want = ((max(zr - _2652, 0.0) * unit) * _2662) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2560;\n    }\n    float lit = 0.0;\n    int _2690 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2690; i_1++)\n    {\n        float _2709 = sqrt((float(i_1) + 0.5) / float(_2690)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2709));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2709 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2690);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3606 = int(fa_shadows[25].x + 0.5);\n    if (_3606 < 1)\n    {\n        return 1.0;\n    }\n    bool _3615 = fa_shadows[29].y > 0.5;\n    float _3625 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3628;\n    if (_3615)\n    {\n        _3628 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3606 - 1;\n        _3628 = fa_shadow_split_at(param);\n    }\n    if (_3625 > _3628)\n    {\n        return 1.0;\n    }\n    int _3650 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3615)\n    {\n        int _3668 = int(fa_shadows[45].w + 0.5);\n        float _3683 = log2(max(((fa_shadows[45].x * _3625) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _3688 = clamp(int(floor(_3683)), 0, _3668);\n        own = _3688;\n        if (((fa_shadows[25].y > 0.0) && (_3683 > 0.0)) && (_3688 < _3668))\n        {\n            t = clamp((fract(_3683) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3713 = (_3650 == 2) && (own < _3668);\n        wide = _3713;\n        int _3715;\n        if (_3713)\n        {\n            _3715 = min((own + 2), _3668);\n        }\n        else\n        {\n            _3715 = own;\n        }\n        m = _3715;\n        end = _3668 + 1;\n        tries = _3668 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3731 = _3606 > 1;\n        bool _3738;\n        if (_3731)\n        {\n            _3738 = _3625 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3738 = _3731;\n        }\n        if (_3738)\n        {\n            m = 1;\n        }\n        bool _3742 = _3606 > 2;\n        bool _3749;\n        if (_3742)\n        {\n            _3749 = _3625 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3749 = _3742;\n        }\n        if (_3749)\n        {\n            m = 2;\n        }\n        bool _3753 = _3606 > 3;\n        bool _3760;\n        if (_3753)\n        {\n            _3760 = _3625 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3760 = _3753;\n        }\n        if (_3760)\n        {\n            m = 3;\n        }\n        int _3764 = min(_3606, 4);\n        end = _3764;\n        tries = _3764;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_3615)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _3800 = clamp(dot(n, l), 0.0, 1.0);\n        float _3806 = sqrt(1.0 - (_3800 * _3800));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _3806, min(_3806 / max(_3800, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    int _3969;\n    float _3997;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_3615)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _3854 = fa_vsm_page_at(param_1, param_2);\n            float _3856 = _3854.w;\n            bool _3857 = _3856 >= 0.0;\n            has = _3857;\n            none = (_3856 > (-1.5)) && (!_3857);\n            if (_3857)\n            {\n                vec4 param_3 = _3854;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _3877 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _3877;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3893 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3893;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3650;\n            float param_25 = fa_shadows[25].w;\n            float _3927 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3927;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3936 = (v >= 0.0) && (v < 1.0);\n            bool _3947;\n            if (_3936)\n            {\n                _3947 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3947 = _3936;\n            }\n            if (!_3947)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _3969 = end;\n            }\n            else\n            {\n                _3969 = m + 1;\n            }\n            m = _3969;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3615)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3997 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3997 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _4016 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3997, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3625 - (fa_shadow_split_at(param_28) - _4016)) / _4016, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3615)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3615)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4065 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3625 - (fa_shadows[24].x - _4065)) / _4065, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4086;\n        if ((found + 1) < _3606)\n        {\n            _4086 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4086 = 1.0;\n        }\n        s = mix(s, _4086, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4255 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4261;\n    if (_4255)\n    {\n        _4261 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4261 = _4255;\n    }\n    if (_4261)\n    {\n        float _4275 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4283 = vec4(fa_world_pos, 1.0);\n        float _4289 = dot(fa_mesh_fs_params[28], _4283);\n        if (_4289 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4308 = vec2(dot(fa_mesh_fs_params[26], _4283), dot(fa_mesh_fs_params[27], _4283)) / vec2(_4289);\n            float _4313 = (_4308.x * 0.5) + 0.5;\n            float _4317;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4317 = (_4308.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4317 = 0.5 - (_4308.y * 0.5);\n            }\n            bool _4333 = _4313 >= 0.0;\n            bool _4339;\n            if (_4333)\n            {\n                _4339 = _4313 < 1.0;\n            }\n            else\n            {\n                _4339 = _4333;\n            }\n            bool _4345;\n            if (_4339)\n            {\n                _4345 = _4317 >= 0.0;\n            }\n            else\n            {\n                _4345 = _4339;\n            }\n            bool _4351;\n            if (_4345)\n            {\n                _4351 = _4317 < 1.0;\n            }\n            else\n            {\n                _4351 = _4345;\n            }\n            if (_4351)\n            {\n                vec4 _4376 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4313, _4317) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4379 = _4376.w > 0.5;\n                bool _4395;\n                if (_4379)\n                {\n                    _4395 = abs(_4275 - _4376.x) <= (((0.00200000009499490261077880859375 * _4275) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4395 = _4379;\n                }\n                if (_4395)\n                {\n                    rt_hit = true;\n                    rt_vis = _4376.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4402 = !rt_hit;\n    bool _4409;\n    if (!_4402)\n    {\n        _4409 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4409 = _4402;\n    }\n    if (_4409)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4418 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4418;\n    }\n    if (rt_hit)\n    {\n        float _4425;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4425 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4425 = rt_vis;\n        }\n        return _4425;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4448 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4451 = _4448.w > 0.5;\n    bool _4461;\n    if (_4451)\n    {\n        _4461 = abs(d - _4448.x) <= tol;\n    }\n    else\n    {\n        _4461 = _4451;\n    }\n    if (_4461)\n    {\n        best = min(best, mod(floor(_4448.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3286 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3293;\n    if (!_3286)\n    {\n        _3293 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3293 = _3286;\n    }\n    if (_3293)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3306 = fa_light_texel(param);\n    float _3307 = _3306.x;\n    if (_3307 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3316 = int(_3307 + 0.5);\n    int param_1 = _3316;\n    vec4 _3320 = fa_light_texel(param_1);\n    int param_2 = _3316 + 1;\n    vec4 _3325 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3328 = _3320.y;\n    if (_3328 > 0.0)\n    {\n        float _3345 = 1.0 - smoothstep(0.75 * _3328, _3328, length(world - fa_shadows[27].xyz));\n        fade = _3345;\n        if (_3345 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3320.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3369 = (_3316 + 2) + (face * 6);\n    int param_4 = _3369;\n    int param_5 = _3369 + 1;\n    int param_6 = _3369 + 3;\n    vec4 _3383 = fa_light_texel(param_6);\n    int param_7 = _3369 + 4;\n    vec4 _3388 = fa_light_texel(param_7);\n    int param_8 = _3369 + 5;\n    vec4 _3393 = fa_light_texel(param_8);\n    float _3405 = _3393.x * max(dot(_3383, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3410 = clamp(dot(n, l), 0.0, 1.0);\n    float _3433 = clamp(dot(n, _3383.xyz), -1.0, 1.0);\n    float _3452 = min(sqrt(1.0 - (_3433 * _3433)) / max(abs(dot(n, world - lpos)) / max(dot(_3383, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3455 = _3325.y;\n    float _3457;\n    if (_3455 > 0.0)\n    {\n        _3457 = _3455;\n    }\n    else\n    {\n        _3457 = 1.5 * _3405;\n    }\n    vec4 _3477 = vec4(world + (n * (_3457 * sqrt(1.0 - (_3410 * _3410)))), 1.0);\n    float _3481 = dot(_3383, _3477);\n    float _3484 = _3393.y;\n    if (_3481 < _3484)\n    {\n        return 1.0;\n    }\n    vec2 _3499 = vec2(dot(fa_light_texel(param_4), _3477), dot(fa_light_texel(param_5), _3477)) / vec2(_3481);\n    float _3501 = _3499.x;\n    bool _3504 = _3501 < _3388.x;\n    bool _3513;\n    if (!_3504)\n    {\n        _3513 = _3501 > _3388.z;\n    }\n    else\n    {\n        _3513 = _3504;\n    }\n    bool _3522;\n    if (!_3513)\n    {\n        _3522 = _3499.y < _3388.y;\n    }\n    else\n    {\n        _3522 = _3513;\n    }\n    bool _3531;\n    if (!_3522)\n    {\n        _3531 = _3499.y > _3388.w;\n    }\n    else\n    {\n        _3531 = _3522;\n    }\n    if (_3531)\n    {\n        return 1.0;\n    }\n    float _3537 = _3325.x;\n    float _3539;\n    if (_3537 > 0.0)\n    {\n        _3539 = _3537;\n    }\n    else\n    {\n        _3539 = 1.5 * _3405;\n    }\n    vec2 param_9 = _3499;\n    vec4 param_10 = _3388;\n    float param_11 = _3481 - (_3539 * (1.0 + (0.5 * _3452)));\n    float param_12 = _3405;\n    float param_13 = 1.0;\n    float param_14 = _3393.z * 0.25;\n    float param_15 = (_3405 * min(_3452, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3484, _3393.z);\n    int param_17 = int(_3320.z + 0.5);\n    float param_18 = _3320.w;\n    float _3590 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3590, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4481 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4487;\n    if (_4481)\n    {\n        _4487 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4487 = _4481;\n    }\n    bool _4493;\n    if (_4487)\n    {\n        _4493 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4493 = _4487;\n    }\n    if (_4493)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4505 = fa_light_texel(param);\n        float _4506 = _4505.z;\n        if (_4506 > 0.5)\n        {\n            traced = true;\n            float _4519 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4525 = ((0.00200000009499490261077880859375 * _4519) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4531 = vec4(world, 1.0);\n            float _4536 = dot(fa_mesh_fs_params[28], _4531);\n            if (_4536 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4553 = vec2(dot(fa_mesh_fs_params[26], _4531), dot(fa_mesh_fs_params[27], _4531)) / vec2(_4536);\n                float _4558 = (_4553.x * 0.5) + 0.5;\n                float _4562;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4562 = (_4553.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4562 = 0.5 - (_4553.y * 0.5);\n                }\n                bool _4578 = _4558 >= 0.0;\n                bool _4584;\n                if (_4578)\n                {\n                    _4584 = _4558 < 1.0;\n                }\n                else\n                {\n                    _4584 = _4578;\n                }\n                bool _4590;\n                if (_4584)\n                {\n                    _4590 = _4562 >= 0.0;\n                }\n                else\n                {\n                    _4590 = _4584;\n                }\n                bool _4596;\n                if (_4590)\n                {\n                    _4596 = _4562 < 1.0;\n                }\n                else\n                {\n                    _4596 = _4590;\n                }\n                if (_4596)\n                {\n                    ivec2 _4603 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4614 = clamp(ivec2(vec2(_4558, _4562) * fa_mesh_fs_params[24].zw), ivec2(0), _4603 - ivec2(1));\n                    float _4618;\n                    if (_4506 < 1.5)\n                    {\n                        _4618 = 1.0;\n                    }\n                    else\n                    {\n                        _4618 = (_4506 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4633 = texelFetch(fa_screen_tex_fa_shadow_smp, _4614, 0);\n                    bool _4636 = _4633.w > 0.5;\n                    bool _4646;\n                    if (_4636)\n                    {\n                        _4646 = abs(_4519 - _4633.x) <= _4525;\n                    }\n                    else\n                    {\n                        _4646 = _4636;\n                    }\n                    if (_4646)\n                    {\n                        best = mod(floor(_4633.z / _4618), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4614 + ivec2(-1);\n                        ivec2 param_2 = _4603;\n                        float param_3 = _4519;\n                        float param_4 = _4525;\n                        float param_5 = _4618;\n                        float param_6 = best;\n                        float _4671 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4671;\n                        ivec2 param_7 = _4614 + ivec2(0, -1);\n                        ivec2 param_8 = _4603;\n                        float param_9 = _4519;\n                        float param_10 = _4525;\n                        float param_11 = _4618;\n                        float param_12 = _4671;\n                        float _4686 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4686;\n                        ivec2 param_13 = _4614 + ivec2(1, -1);\n                        ivec2 param_14 = _4603;\n                        float param_15 = _4519;\n                        float param_16 = _4525;\n                        float param_17 = _4618;\n                        float param_18 = _4686;\n                        float _4701 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4701;\n                        ivec2 param_19 = _4614 + ivec2(-1, 0);\n                        ivec2 param_20 = _4603;\n                        float param_21 = _4519;\n                        float param_22 = _4525;\n                        float param_23 = _4618;\n                        float param_24 = _4701;\n                        float _4716 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4716;\n                        ivec2 param_25 = _4614 + ivec2(1, 0);\n                        ivec2 param_26 = _4603;\n                        float param_27 = _4519;\n                        float param_28 = _4525;\n                        float param_29 = _4618;\n                        float param_30 = _4716;\n                        float _4731 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4731;\n                        ivec2 param_31 = _4614 + ivec2(-1, 1);\n                        ivec2 param_32 = _4603;\n                        float param_33 = _4519;\n                        float param_34 = _4525;\n                        float param_35 = _4618;\n                        float param_36 = _4731;\n                        float _4746 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4746;\n                        ivec2 param_37 = _4614 + ivec2(0, 1);\n                        ivec2 param_38 = _4603;\n                        float param_39 = _4519;\n                        float param_40 = _4525;\n                        float param_41 = _4618;\n                        float param_42 = _4746;\n                        float _4761 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4761;\n                        ivec2 param_43 = _4614 + ivec2(1);\n                        ivec2 param_44 = _4603;\n                        float param_45 = _4519;\n                        float param_46 = _4525;\n                        float param_47 = _4618;\n                        float param_48 = _4761;\n                        float _4776 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4776;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4779 = !traced;\n    bool _4786;\n    if (!_4779)\n    {\n        _4786 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4786 = _4779;\n    }\n    if (_4786)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4799 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4799;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6931 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6938;\n    if (!_6931)\n    {\n        _6938 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6938 = _6931;\n    }\n    if (_6938)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6951 = fa_light_texel(param);\n    float _6952 = _6951.y;\n    float len = _6952;\n    if (_6952 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6962 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6970;\n    if (_6962)\n    {\n        _6970 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6970 = _6962;\n    }\n    vec4 _6971;\n    if (_6970)\n    {\n        _6971 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6971 = fa_mesh_fs_params[0];\n    }\n    float _6982 = length(world - _6971.xyz);\n    float _6991 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6982);\n    if (_6991 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6997 = len;\n    float _7000 = min(_6997, 0.89999997615814208984375 * dist);\n    len = _7000;\n    float _7005 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6982);\n    float _7010 = _7005 + (0.5 * _7000);\n    vec3 _7016 = world + (gn * _7005);\n    float _7018 = fa_shadow_noise();\n    float occ = 0.0;\n    float _7079;\n    for (int k = 0; k < 12; k++)\n    {\n        float _7033 = (float(k) + _7018) * 0.083333335816860198974609375;\n        vec3 _7041 = _7016 + (l * (_7033 * len));\n        vec4 _7047 = vec4(_7041, 1.0);\n        float _7052 = dot(fa_mesh_fs_params[28], _7047);\n        if (_7052 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _7070 = vec2(dot(fa_mesh_fs_params[26], _7047), dot(fa_mesh_fs_params[27], _7047)) / vec2(_7052);\n        float _7074 = _7070.x * 0.5;\n        float _7075 = _7074 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7079 = (_7070.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7079 = 0.5 - (_7070.y * 0.5);\n        }\n        bool _7095 = _7075 < 0.0;\n        bool _7102;\n        if (!_7095)\n        {\n            _7102 = _7075 >= 1.0;\n        }\n        else\n        {\n            _7102 = _7095;\n        }\n        bool _7109;\n        if (!_7102)\n        {\n            _7109 = _7079 < 0.0;\n        }\n        else\n        {\n            _7109 = _7102;\n        }\n        bool _7116;\n        if (!_7109)\n        {\n            _7116 = _7079 >= 1.0;\n        }\n        else\n        {\n            _7116 = _7109;\n        }\n        if (_7116)\n        {\n            break;\n        }\n        vec4 _7140 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_7075, _7079) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_7140.w < 0.5)\n        {\n            continue;\n        }\n        float _7158 = (dot(fa_mesh_fs_params[29].xyz, _7041) + fa_mesh_fs_params[29].w) - _7140.x;\n        if ((_7158 > _7005) && (_7158 < _7010))\n        {\n            occ = max(occ, (1.0 - (_7033 * _7033)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_7075, 0.5 - _7074), min(_7079, 1.0 - _7079))));\n        }\n    }\n    return 1.0 - (occ * _6991);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7817 = fa_baked_keep(param);\n    if (_7817 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7843 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12298 = _7843.color;\n    float _12299 = _7843.attenuation;\n    float _12300 = _7843.shadow;\n    bool _7846 = _7843.type == 0;\n    if (_7846 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7843.direction;\n        float _7857 = fa_shadow_factor(param_5, param_6);\n        _12300 = _7857;\n        _12298 *= _7857;\n    }\n    else\n    {\n        bool _7868 = _7843.type != 0;\n        bool _7874;\n        if (_7868)\n        {\n            _7874 = _12299 > 0.0;\n        }\n        else\n        {\n            _7874 = _7868;\n        }\n        if (_7874)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7843.direction;\n            float _7893 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12300 = _7893;\n            _12298 *= _7893;\n        }\n    }\n    bool _7903 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7909;\n    if (_7903)\n    {\n        _7909 = _12299 > 0.0;\n    }\n    else\n    {\n        _7909 = _7903;\n    }\n    if (_7909)\n    {\n        float _7916;\n        if (_7846)\n        {\n            _7916 = 1000000000.0;\n        }\n        else\n        {\n            _7916 = _7843._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7843.direction;\n        float param_18 = _7916;\n        float _7934 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12300 *= _7934;\n        _12298 *= _7934;\n    }\n    float _7947 = _12299;\n    float _7948 = _7947 * _7817;\n    _12299 = _7948;\n    vec3 _7952 = _12298;\n    vec3 _7953 = _7952 * _7817;\n    _12298 = _7953;\n    return LightSample(_7843.direction, _7953, _7948, _12300, _7843._distance, _7843.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _8024 = v - (n * dot(v, n));\n    vec3 t = _8024;\n    float _8028 = dot(_8024, _8024);\n    float l2 = _8028;\n    if (_8028 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _8038;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _8038 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _8038 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _8038;\n        l2 = dot(_8038, _8038);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8425;\n    if ((j == 0) || (j == 7))\n    {\n        _8425 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8435;\n        if ((j == 3) || (j == 4))\n        {\n            _8435 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8435 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8425 = _8435;\n    }\n    float _8456;\n    if ((j == 1) || (j == 2))\n    {\n        _8456 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8465;\n        if ((j == 5) || (j == 6))\n        {\n            _8465 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8465 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8456 = _8465;\n    }\n    return (pc + (ex * _8425)) + (ey * _8456);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _8073 = dot(a, a);\n    float _8077 = dot(b, b);\n    if ((_8073 < 1.0000000195414813782625560981111e-24) || (_8077 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _8091 = a * inversesqrt(_8073);\n    vec3 _8096 = b * inversesqrt(_8077);\n    float _8100 = dot(_8091, _8096);\n    float _8103 = abs(_8100);\n    float g = (((((((((((0.0416471660137176513671875 * _8103) - 0.1924748718738555908203125) * _8103) + 0.4179156124591827392578125) * _8103) - 0.616057217121124267578125) * _8103) + 0.777722418308258056640625) * _8103) - 0.999542415142059326171875) * _8103) + 1.570791721343994140625;\n    if (_8100 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_8100 * _8100), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_8091, _8096) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _8160 = a.z > 0.0;\n    bool _8164 = b.z > 0.0;\n    if (_8160 && _8164)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_8160 != _8164)\n        {\n            vec3 _8199 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8199.z = 0.0;\n            if (_8160)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8199;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8199;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8199;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8199;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8248 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8274 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8300 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8326 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8248;\n    vec3 param_1 = _8274;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8274;\n    vec3 param_7 = _8300;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8300;\n    vec3 param_13 = _8326;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8326;\n    vec3 param_19 = _8248;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8494 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8512;\n    for (int k = 0; k < (2 * _8494); k++)\n    {\n        bool _8509 = k >= _8494;\n        if (_8509)\n        {\n            _8512 = k - _8494;\n        }\n        else\n        {\n            _8512 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8494 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8558 = 2 * _8512;\n            int param_4 = _8558 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8558 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8558 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8595 = bvec4(_8509);\n        vec4 param_16 = vec4(_8595.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8595.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8595.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8595.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8606 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8509)\n        {\n            vec2 _12586 = sum;\n            _12586.y = _12586.y + _8606;\n            sum = _12586;\n        }\n        else\n        {\n            vec2 _12589 = sum;\n            _12589.x = _12589.x + _8606;\n            sum = _12589;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8630 = fa_light_base(param);\n    int param_1 = _8630;\n    int param_2 = _8630 + 1;\n    int param_3 = _8630 + 2;\n    int param_4 = _8630 + 4;\n    vec4 _8652 = fa_light_texel(param_4);\n    int param_5 = _8630 + 5;\n    vec4 _8657 = fa_light_texel(param_5);\n    int param_6 = _8630 + 6;\n    vec4 _8662 = fa_light_texel(param_6);\n    float _8663 = _8662.w;\n    vec3 _8668 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8670 = _8663 < 1.5;\n    bool _8677;\n    if (_8670)\n    {\n        _8677 = dot(normalize(fa_light_texel(param_3).xyz), _8668) >= 0.0;\n    }\n    else\n    {\n        _8677 = _8670;\n    }\n    if (_8677)\n    {\n        return vec3(0.0);\n    }\n    bool _8686 = (_8663 > 0.5) && _8670;\n    float _8690 = _8686 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8693 = _8652.xyz;\n    float _8695 = _8652.w;\n    vec3 _8701 = _8657.xyz;\n    float _8703 = _8657.w;\n    vec3 up = _8701 * (_8703 * _8690);\n    float _8709;\n    if (_8686)\n    {\n        _8709 = (3.1415927410125732421875 * _8695) * _8695;\n    }\n    else\n    {\n        _8709 = (4.0 * _8695) * _8703;\n    }\n    if (_8663 > 1.5)\n    {\n        vec3 _8735 = cross(_8693, -_8668);\n        vec3 perp = _8735;\n        float _8739 = dot(_8735, _8735);\n        vec3 _8742;\n        if (_8739 > 1.0000000133514319600180897396058e-10)\n        {\n            _8742 = perp * inversesqrt(_8739);\n        }\n        else\n        {\n            _8742 = _8701;\n        }\n        perp = _8742;\n        up = _8742 * _8703;\n    }\n    float _8763 = max(_8709, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8773 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8773;\n    vec3 param_10 = n;\n    vec3 param_11 = _8668;\n    vec3 param_12 = _8773;\n    vec3 param_13 = n;\n    vec3 param_14 = _8693 * (_8695 * _8690);\n    vec3 param_15 = _8773;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8804 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8804;\n    vec2 param_21 = _8804 + vec2(64.0, 0.0);\n    vec4 _8814 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8663;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8826 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8826.x) + (((f0 * _8814.x) + ((vec3(f90) - f0) * _8814.y)) * _8826.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8668, _8668)) + _8763) / _8763) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6542 = 1.0 / alpha;\n    return ((2.0 + _6542) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6542)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6577 = max(dot(L.nc, l), 0.0);\n    float _6583 = max(dot(L.nc, h), 0.0);\n    float _6592 = ((_6583 * _6583) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6592) * _6592)) * (0.5 / max(mix((2.0 * _6577) * L.coat_ndv, _6577 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6577)) * _6577;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8863;\n    if (L.sheen_on)\n    {\n        _8863 = L.sheen_scale;\n    }\n    else\n    {\n        _8863 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8863);\n    vec3 _8876 = normalize(l + v);\n    int param = li;\n    vec3 _8887 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8896 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8876), 0.0);\n        float param_3 = _8896;\n        float param_4 = ndv;\n        result += ((L.sheen * _8887) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8896)) * _8896) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8876;\n        float param_8 = max(dot(v, _8876), 0.0);\n        result += (_8887 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6445 = tdh / at;\n    float _6449 = bdh / ab;\n    float _6461 = ((_6445 * _6445) + (_6449 * _6449)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6461) * _6461);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6645 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6649 = max(_6645 * 0.25, 1.0);\n    float _6671 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6675 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6671) * pow(sqrt(max(1.0 - (_6671 * _6671), 0.0)), _6645)) * (_6645 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6675) * pow(sqrt(max(1.0 - (_6675 * _6675), 0.0)), _6649)) * (_6649 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6722 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6735 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6801 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6801) * _6801);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6735 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6722);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6735;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6735 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6722, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6722));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5709 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5712 = _5709.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5712 * _5712, exp2((-9.27999973297119140625) * ndv)) * _5712) + _5709.y)) + _5709.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _5144 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _5151 = dot(by.xyz, fa_world_pos) + by.w;\n    float _5158 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _5164 = dot(bx.xyz, d);\n    float _5168 = dot(by.xyz, d);\n    float _5172 = dot(bz.xyz, d);\n    float _5178;\n    if (_5164 > 9.9999999747524270787835121154785e-07)\n    {\n        _5178 = (1.0 - _5144) / _5164;\n    }\n    else\n    {\n        float _5192;\n        if (_5164 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5192 = ((-1.0) - _5144) / _5164;\n        }\n        else\n        {\n            _5192 = 1000000015047466219876688855040.0;\n        }\n        _5178 = _5192;\n    }\n    float tx = _5178;\n    float _5209;\n    if (_5168 > 9.9999999747524270787835121154785e-07)\n    {\n        _5209 = (1.0 - _5151) / _5168;\n    }\n    else\n    {\n        float _5222;\n        if (_5168 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5222 = ((-1.0) - _5151) / _5168;\n        }\n        else\n        {\n            _5222 = 1000000015047466219876688855040.0;\n        }\n        _5209 = _5222;\n    }\n    float ty = _5209;\n    float _5238;\n    if (_5172 > 9.9999999747524270787835121154785e-07)\n    {\n        _5238 = (1.0 - _5158) / _5172;\n    }\n    else\n    {\n        float _5251;\n        if (_5172 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5251 = ((-1.0) - _5158) / _5172;\n        }\n        else\n        {\n            _5251 = 1000000015047466219876688855040.0;\n        }\n        _5238 = _5251;\n    }\n    float _5263 = tx;\n    float _5266 = (_5263 > 0.0) ? _5263 : 1000000015047466219876688855040.0;\n    tx = _5266;\n    float _5267 = ty;\n    float _5270 = (_5267 > 0.0) ? _5267 : 1000000015047466219876688855040.0;\n    ty = _5270;\n    float _5280 = min(_5266, min(_5270, (_5238 > 0.0) ? _5238 : 1000000015047466219876688855040.0));\n    if (_5280 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5296 = (fa_world_pos + (d * _5280)) - posw.xyz;\n    vec3 _5301;\n    if (dot(_5296, _5296) > 1.0000000133514319600180897396058e-10)\n    {\n        _5301 = normalize(_5296);\n    }\n    else\n    {\n        _5301 = d;\n    }\n    return _5301;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4977;\n    if (lv == 0)\n    {\n        _4977 = 0.0;\n    }\n    else\n    {\n        _4977 = res + 2.0;\n    }\n    float _4987;\n    if (lv == 0)\n    {\n        _4987 = 0.0;\n    }\n    else\n    {\n        _4987 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4977, _4987)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _5033;\n    if (res > 64.5)\n    {\n        _5033 = 5.0;\n    }\n    else\n    {\n        _5033 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _5048 = clamp(rough, 0.0, 1.0) * (_5033 - 1.0);\n    int _5055 = int(min(floor(_5048), _5033 - 2.0));\n    float _5060 = _5048 - float(_5055);\n    vec3 param = d;\n    vec2 _5064 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _5055;\n    vec2 param_4 = _5064;\n    vec3 _5074 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_5060 < 0.00200000009499490261077880859375)\n    {\n        return _5074;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _5055 + 1;\n    vec2 param_8 = _5064;\n    return mix(_5074, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_5060));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5327 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5331 = _5327 > 0.0005000000237487256526947021484375;\n    bool _5337;\n    if (_5331)\n    {\n        _5337 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5337 = _5331;\n    }\n    if (_5337)\n    {\n        float _5343 = rough * rough;\n        float _5372 = 0.60000002384185791015625 * _5343;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5343)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5372, 0.0500000007450580596923828125 + _5372, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5343 * 0.60000002384185791015625)) * _5327;\n    }\n    vec4 _5436;\n    vec4 _5457;\n    vec4 _5471;\n    vec4 _5485;\n    vec4 _5499;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5327;\n        bool _5426;\n        if (_5331)\n        {\n            _5426 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5426 = _5331;\n        }\n        bool run = _5426;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5436 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5436 = fa_mesh_fs_params[47];\n            }\n            origin = _5436.xy;\n            res = _5436.z;\n            wgt = _5436.w;\n            run = _5436.w > 0.0;\n            if (t == 1)\n            {\n                _5457 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5457 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5471 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5471 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5485 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5485 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5499 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5499 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5457;\n                vec4 param_2 = _5471;\n                vec4 param_3 = _5485;\n                vec4 param_4 = _5499;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6265 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6265, _6265) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6265), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6293;\n            if (L.aniso >= 0.0)\n            {\n                _6293 = L.b;\n            }\n            else\n            {\n                _6293 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6293, v), _6293), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6324 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6324.x) + (vec3(L.f90) * _6324.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6394 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6394.x) + _6394.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7261 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7265 = fa_xm_origin(param_1);\n    vec2 _7271 = (uv * _7261) - vec2(0.5);\n    vec2 _7274 = fract(_7271);\n    vec2 _7277 = floor(_7271);\n    vec2 param_2 = _7261;\n    vec2 param_3 = _7265;\n    vec2 param_4 = _7277;\n    vec2 param_5 = _7261;\n    vec2 param_6 = _7265;\n    vec2 param_7 = _7277 + vec2(1.0, 0.0);\n    vec2 param_8 = _7261;\n    vec2 param_9 = _7265;\n    vec2 param_10 = _7277 + vec2(0.0, 1.0);\n    vec2 param_11 = _7261;\n    vec2 param_12 = _7265;\n    vec2 param_13 = _7277 + vec2(1.0);\n    vec3 _7319 = vec3(_7274.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7319), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7319), vec3(_7274.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7338 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7342 = clamp(lod, 0.0, _7338);\n    int _7346 = int(floor(_7342));\n    int param = _7346;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7356 = float(_7346);\n    float _7357 = _7342 - _7356;\n    bool _7359 = _7357 > 0.001000000047497451305389404296875;\n    bool _7366;\n    if (_7359)\n    {\n        _7366 = _7356 < _7338;\n    }\n    else\n    {\n        _7366 = _7359;\n    }\n    if (_7366)\n    {\n        int param_2 = _7346 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7357));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7392 = fa_env_brdf(param, param_1);\n    vec3 _7416 = ((vec3(1.0) - clamp((f0 * _7392.x) + (vec3(f90) * _7392.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7416;\n    float _7422 = max(s.thickness, 0.0);\n    bool _7427 = _7422 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7427)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7422);\n    }\n    bool _7452 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7458;\n    if (_7452)\n    {\n        _7458 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7458 = _7452;\n    }\n    bool _7465;\n    if (!_7458)\n    {\n        _7465 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7465 = _7458;\n    }\n    if (_7465)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7480 = vec4(fa_world_pos, 1.0);\n    float _7485 = dot(fa_mesh_fs_params[28], _7480);\n    vec2 uv0 = vec2(0.5);\n    if (_7485 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7503 = vec2(dot(fa_mesh_fs_params[26], _7480), dot(fa_mesh_fs_params[27], _7480)) / vec2(_7485);\n        float _7511;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7511 = (_7503.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7511 = 0.5 - (_7503.y * 0.5);\n        }\n        uv0 = vec2((_7503.x * 0.5) + 0.5, _7511);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7532 = fa_xm_size(param_2);\n        vec2 _7540 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7532);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7540), 0).w > 0.5)\n        {\n            int _7560 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7583 = abs(dx) > _7560;\n                    bool _7591;\n                    if (!_7583)\n                    {\n                        _7591 = abs(dy) > _7560;\n                    }\n                    else\n                    {\n                        _7591 = _7583;\n                    }\n                    if (_7591)\n                    {\n                        continue;\n                    }\n                    vec4 _7612 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7540 + vec2(float(dx), float(dy)), vec2(0.0), _7532 - vec2(1.0))), 0);\n                    if (_7612.w > 0.5)\n                    {\n                        acc += _7612.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7416 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7427)\n    {\n        vec4 _7660 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7422), 1.0);\n        float _7665 = dot(fa_mesh_fs_params[28], _7660);\n        uv = vec2(0.5);\n        if (_7665 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7682 = vec2(dot(fa_mesh_fs_params[26], _7660), dot(fa_mesh_fs_params[27], _7660)) / vec2(_7665);\n            float _7690;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7690 = (_7682.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7690 = 0.5 - (_7682.y * 0.5);\n            }\n            uv = vec2((_7682.x * 0.5) + 0.5, _7690);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4127 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4130;\n            if (_4127 == 0)\n            {\n                _4130 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _4138;\n                if (_4127 == 1)\n                {\n                    _4138 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _4146;\n                    if (_4127 == 2)\n                    {\n                        _4146 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _4154;\n                        if (_4127 == 3)\n                        {\n                            _4154 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _4164 = bvec3(_4127 == 4);\n                            _4154 = vec3(_4164.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _4164.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _4164.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _4146 = _4154;\n                    }\n                    _4138 = _4146;\n                }\n                _4130 = _4138;\n            }\n            paint = mix(_4130, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4186 = int(fa_shadows[25].x + 0.5);\n    float _4196 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4199 = _4186 > 0;\n    bool _4208;\n    if (_4199)\n    {\n        int param = _4186 - 1;\n        _4208 = _4196 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4208 = _4199;\n    }\n    if (_4208)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4212 = _4186 > 1;\n        bool _4219;\n        if (_4212)\n        {\n            _4219 = _4196 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4219 = _4212;\n        }\n        if (_4219)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4223 = _4186 > 2;\n        bool _4230;\n        if (_4223)\n        {\n            _4230 = _4196 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4230 = _4223;\n        }\n        if (_4230)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4234 = _4186 > 3;\n        bool _4241;\n        if (_4234)\n        {\n            _4241 = _4196 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4241 = _4234;\n        }\n        if (_4241)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _9048 = ivec2(frag) & ivec2(3);\n    int _9051 = _9048.x;\n    int _9054 = _9048.y;\n    int _9055 = _9054 & 1;\n    int _9068 = _9054 >> 1;\n    return (float((4 * ((2 * ((_9051 & 1) ^ _9055)) + _9055)) + ((2 * ((_9051 >> 1) ^ _9068)) + _9068)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _9091 = fa_mesh_fs_params[54].z > 0.5;\n    if (_9091)\n    {\n        vec3 param = c;\n        vec3 _9096 = fa_linear_to_srgb(param);\n        c = _9096;\n    }\n    float _9101 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _9106;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _9116;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _9116 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _9116 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_9116, 0.0);\n        _9106 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _9106 = 0.5;\n    }\n    c = floor((c * _9101) + vec3(_9106)) / vec3(_9101);\n    if (_9091)\n    {\n        vec3 param_2 = c;\n        vec3 _9146 = fa_srgb_to_linear(param_2);\n        c = _9146;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11819 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11819 = -_11819;\n    }\n    vec2 param = fa_uv;\n    vec2 _10961 = fa_retro_uv(param);\n    bool _10968 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10976;\n    if (_10968)\n    {\n        _10976 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10976 = _10968;\n    }\n    vec4 _10977;\n    if (_10976)\n    {\n        _10977 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10977 = fa_mesh_fs_params[0];\n    }\n    vec3 _10989 = normalize(_10977.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11819, fa_world_tangent, _10961, fa_vertex_color, _10989, gl_FrontFacing);\n    Surface _10997 = fa_standard_surface(param_2);\n    vec3 _11850 = _10997.albedo;\n    float _11851 = _10997.alpha;\n    vec3 _11852 = _10997.normal;\n    float _11853 = _10997.metallic;\n    float _11854 = _10997.roughness;\n    float _11855 = _10997.occlusion;\n    vec3 _11856 = _10997.emission;\n    float _11857 = _10997.clearcoat;\n    float _11858 = _10997.clearcoat_roughness;\n    vec3 _11859 = _10997.sheen_color;\n    float _11860 = _10997.sheen_roughness;\n    float _11861 = _10997.anisotropy;\n    float _11862 = _10997.anisotropy_rotation;\n    float _11863 = _10997.specular;\n    float _11864 = _10997.ior;\n    vec3 _11865 = _10997.specular_color;\n    float _11866 = _10997.transmission;\n    float _11867 = _10997.thickness;\n    vec3 _11868 = _10997.attenuation_color;\n    float _11869 = _10997.attenuation_distance;\n    float _11870 = _10997.hair;\n    float _11871 = _10997.hair_shift;\n    float _11872 = _10997.hair_secondary_shift;\n    vec3 _11873 = _10997.hair_secondary_color;\n    float _11874 = _10997.hair_wrap;\n    vec2 _11875 = _10997.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11819, fa_world_tangent, _10961, fa_vertex_color, _10989, gl_FrontFacing);\n    Surface param_4 = _10997;\n    surface(param_3, param_4);\n    _11850 = param_4.albedo;\n    _11851 = param_4.alpha;\n    _11852 = param_4.normal;\n    _11853 = param_4.metallic;\n    _11854 = param_4.roughness;\n    _11855 = param_4.occlusion;\n    _11856 = param_4.emission;\n    _11857 = param_4.clearcoat;\n    _11858 = param_4.clearcoat_roughness;\n    _11859 = param_4.sheen_color;\n    _11860 = param_4.sheen_roughness;\n    _11861 = param_4.anisotropy;\n    _11862 = param_4.anisotropy_rotation;\n    _11863 = param_4.specular;\n    _11864 = param_4.ior;\n    _11865 = param_4.specular_color;\n    _11866 = param_4.transmission;\n    _11867 = param_4.thickness;\n    _11868 = param_4.attenuation_color;\n    _11869 = param_4.attenuation_distance;\n    _11870 = param_4.hair;\n    _11871 = param_4.hair_shift;\n    _11872 = param_4.hair_secondary_shift;\n    _11873 = param_4.hair_secondary_color;\n    _11874 = param_4.hair_wrap;\n    _11875 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11819;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11850 = param_7;\n    _11852 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11850, _11851, _11852, _11853, _11854, _11855, _11856, _11857, _11858, _11859, _11860, _11861, _11862, _11863, _11864, _11865, _11866, _11867, _11868, _11869, _11870, _11871, _11872, _11873, _11874, _11875);\n        vec3 param_10 = _11819;\n        fa_apply_weather(param_9, param_10);\n        _11850 = param_9.albedo;\n        _11851 = param_9.alpha;\n        _11852 = param_9.normal;\n        _11853 = param_9.metallic;\n        _11854 = param_9.roughness;\n        _11855 = param_9.occlusion;\n        _11856 = param_9.emission;\n        _11857 = param_9.clearcoat;\n        _11858 = param_9.clearcoat_roughness;\n        _11859 = param_9.sheen_color;\n        _11860 = param_9.sheen_roughness;\n        _11861 = param_9.anisotropy;\n        _11862 = param_9.anisotropy_rotation;\n        _11863 = param_9.specular;\n        _11864 = param_9.ior;\n        _11865 = param_9.specular_color;\n        _11866 = param_9.transmission;\n        _11867 = param_9.thickness;\n        _11868 = param_9.attenuation_color;\n        _11869 = param_9.attenuation_distance;\n        _11870 = param_9.hair;\n        _11871 = param_9.hair_shift;\n        _11872 = param_9.hair_secondary_shift;\n        _11873 = param_9.hair_secondary_color;\n        _11874 = param_9.hair_wrap;\n        _11875 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11850;\n    }\n    else\n    {\n        vec3 _11049 = normalize(_11852);\n        float _11056 = clamp(_11853, 0.0, 1.0);\n        float _11060 = clamp(_11854, 0.0500000007450580596923828125, 1.0);\n        float _11064 = _11060 * _11060;\n        float _11068 = _11064 * _11064;\n        float _11073 = max(dot(_11049, _10989), 9.9999997473787516355514526367188e-05);\n        float _11079 = 1.0 - _11056;\n        float _11080 = clamp(_11866, 0.0, 1.0) * _11079;\n        vec3 _11089 = (_11850 * _11079) * (1.0 - _11080);\n        vec3 _11096 = mix(vec3(0.039999999105930328369140625), _11850, vec3(_11056));\n        vec3 f0 = _11096;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11819, fa_world_tangent, _10961, fa_vertex_color, _10989, gl_FrontFacing);\n        Surface param_12 = Surface(_11850, _11851, _11852, _11853, _11854, _11855, _11856, _11857, _11858, _11859, _11860, _11861, _11862, _11863, _11864, _11865, _11866, _11867, _11868, _11869, _11870, _11871, _11872, _11873, _11874, _11875);\n        vec3 param_13 = _11049;\n        vec3 param_14 = _10989;\n        float param_15 = _11056;\n        float param_16 = _11060;\n        vec3 param_17 = _11096;\n        FaLayers _11112 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _11049;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _11089) * _11855;\n        if (_11112.on)\n        {\n            lit *= _11112.base_scale;\n        }\n        int _11134 = fa_cl_ndir + fa_cl_local;\n        float _11222;\n        for (int ln = 0; ln < _11134; ln++)\n        {\n            int param_19 = ln;\n            int _11147 = fa_cl_light(param_19);\n            int param_20 = _11147;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11819;\n            bool _11160 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11167;\n            if (_11160)\n            {\n                int param_21 = _11147;\n                _11167 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11167 = _11160;\n            }\n            if (_11167)\n            {\n                int param_22 = _11147;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11819;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _11147;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11186 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11193 = dot(_11049, _11186.direction);\n            float _11194 = max(_11193, 0.0);\n            float _11200 = _11186.attenuation * _11186.shadow;\n            vec3 _11205 = normalize(_11186.direction + _10989);\n            float _11210 = max(dot(_11049, _11205), 0.0);\n            float _11215 = max(dot(_10989, _11205), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_11112.on)\n                {\n                    _11222 = _11112.f90;\n                }\n                else\n                {\n                    _11222 = 1.0;\n                }\n                int param_28 = _11147;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _11049;\n                vec3 param_31 = _10989;\n                vec3 param_32 = _11089;\n                vec3 param_33 = f0;\n                float param_34 = _11222;\n                float param_35 = _11060;\n                float param_36 = _11073;\n                float param_37 = _11200;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_11112.on)\n                {\n                    FaLayers param_38 = _11112;\n                    vec3 param_39 = area;\n                    int param_40 = _11147;\n                    vec3 param_41 = _11049;\n                    vec3 param_42 = _10989;\n                    vec3 param_43 = _11186.direction;\n                    float param_44 = _11073;\n                    float param_45 = _11200;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_11112.on)\n                {\n                    FaLayers param_46 = _11112;\n                    vec3 param_47 = _11089;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _11049;\n                    vec3 param_50 = _10989;\n                    vec3 param_51 = _11186.direction;\n                    vec3 param_52 = _11205;\n                    float param_53 = _11194;\n                    float param_54 = _11073;\n                    float param_55 = _11210;\n                    float param_56 = _11215;\n                    float param_57 = _11064;\n                    float param_58 = _11068;\n                    int param_59 = _11147;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11200));\n                }\n                else\n                {\n                    float _11324 = ((_11210 * _11210) * (_11068 - 1.0)) + 1.0;\n                    int param_60 = _11147;\n                    lit += (((_11089 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11215, 5.0))) * (((_11068 / ((3.1415927410125732421875 * _11324) * _11324)) * (0.5 / max(mix((2.0 * _11194) * _11073, _11194 + _11073, _11064), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11194))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11194 * _11200));\n                }\n            }\n            if (_11160 && (!fa_light_is_area))\n            {\n                float _11392 = clamp(-_11193, 0.0, 1.0);\n                if (_11392 > 0.0)\n                {\n                    int param_61 = _11147;\n                    lit += (((_11089 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11200 * _11392) * pow(clamp(dot(_10989, -_11186.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _11112;\n        vec3 param_63 = _11049;\n        vec3 param_64 = _10989;\n        vec3 param_65 = f0;\n        float param_66 = _11060;\n        float param_67 = _11855;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_11080 > 0.0)\n        {\n            float _11453;\n            if (_11112.on)\n            {\n                _11453 = _11112.f90;\n            }\n            else\n            {\n                _11453 = 1.0;\n            }\n            float _11461;\n            if (_11112.on)\n            {\n                _11461 = _11112.base_scale;\n            }\n            else\n            {\n                _11461 = 1.0;\n            }\n            Surface param_68 = Surface(_11850, _11851, _11852, _11853, _11854, _11855, _11856, _11857, _11858, _11859, _11860, _11861, _11862, _11863, _11864, _11865, _11866, _11867, _11868, _11869, _11870, _11871, _11872, _11873, _11874, _11875);\n            vec3 param_69 = _11049;\n            vec3 param_70 = _10989;\n            float param_71 = _11060;\n            vec3 param_72 = f0;\n            float param_73 = _11453;\n            float param_74 = _11461;\n            float param_75 = _11080;\n            float param_76 = fa_tr_blend;\n            vec3 _11485 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11485;\n        }\n        result = lit;\n    }\n    vec3 _11492 = result;\n    vec3 _11493 = _11492 + _11856;\n    result = _11493;\n    vec3 param_77 = _11493;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11502 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11509;\n    if (!_11502)\n    {\n        _11509 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11509 = _11502;\n    }\n    if (_11509)\n    {\n        bool _11525;\n        if (_10968)\n        {\n            _11525 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11525 = _10968;\n        }\n        vec4 _11526;\n        if (_11525)\n        {\n            _11526 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11526 = fa_mesh_fs_params[0];\n        }\n        vec3 _11536 = fa_world_pos - _11526.xyz;\n        float _11542 = dot(_11536, fa_mesh_fs_params[9].xyz);\n        bool _11546 = fa_mesh_fs_params[9].w > 0.5;\n        float _11547;\n        if (_11546)\n        {\n            _11547 = _11542;\n        }\n        else\n        {\n            _11547 = length(_11536);\n        }\n        float _11559 = _11547 - fa_mesh_fs_params[8].x;\n        if (_11559 > 0.0)\n        {\n            float _11568 = fa_mesh_fs_params[7].w * _11559;\n            float tau = _11568 * _11568;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11584;\n                if (_11546)\n                {\n                    _11584 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11542);\n                }\n                else\n                {\n                    bool _11604;\n                    if (_10968)\n                    {\n                        _11604 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11604 = _10968;\n                    }\n                    vec4 _11605;\n                    if (_11604)\n                    {\n                        _11605 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11605 = fa_mesh_fs_params[0];\n                    }\n                    _11584 = _11605.y;\n                }\n                float _11624 = mix(_11584, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11547, 0.0, 1.0));\n                float _11628 = fa_world_pos.y - _11624;\n                float _11633 = _11624 - fa_mesh_fs_params[8].z;\n                float _11638 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11641 = _11633 <= 0.0;\n                bool _11642 = !_11641;\n                bool _11648;\n                if (_11642)\n                {\n                    _11648 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11648 = _11641;\n                }\n                float _11649;\n                if (_11648)\n                {\n                    _11649 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11649 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11633, 80.0));\n                }\n                bool _11676;\n                if (_11642)\n                {\n                    _11676 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11676 = _11641;\n                }\n                float _11677;\n                if (_11676)\n                {\n                    _11677 = fa_mesh_fs_params[8].y * _11633;\n                }\n                else\n                {\n                    _11677 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11633, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11702 = _11638 <= 0.0;\n                bool _11709;\n                if (!_11702)\n                {\n                    _11709 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11709 = _11702;\n                }\n                float _11710;\n                if (_11709)\n                {\n                    _11710 = fa_mesh_fs_params[8].y * _11638;\n                }\n                else\n                {\n                    _11710 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11638, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11737;\n                if (abs(_11628) < 0.001000000047497451305389404296875)\n                {\n                    _11737 = _11649;\n                }\n                else\n                {\n                    _11737 = (_11710 - _11677) / _11628;\n                }\n                tau += (_11559 * max(_11737, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11547 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11790 = 1.0 - fa_tr_blend;\n        result /= vec3(_11790);\n        _11851 *= _11790;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11807 = fa_retro_depth(param_79);\n        result = _11807;\n    }\n    fa_frag_color = vec4(result, _11851);\n}\n\n",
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
            "inst_name": "_758",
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
            "inst_name": "_2457",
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
            "inst_name": "_8964",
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
            "inst_name": "_758",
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
            "inst_name": "_2457",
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
            "inst_name": "_8964",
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
            "inst_name": "_758",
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
            "inst_name": "_2457",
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
            "inst_name": "_8964",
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
            "inst_name": "_758",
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
            "inst_name": "_2457",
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
            "inst_name": "_8964",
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
