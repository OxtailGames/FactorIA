{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "f34d71c9181911d648c8f4f7689e7e0fdce023e29320ba1ee45bcffa334dab13",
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
      "fs": "#version 430\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _5657[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[66];\nuniform vec4 fa_shadows[30];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 2) in vec3 fa_world_pos;\nlayout(location = 7) in vec3 fa_lm;\nlayout(location = 0) flat in vec4 fa_inst_v0;\nlayout(location = 1) flat in vec4 fa_inst_v1;\nlayout(location = 3) in vec3 fa_world_normal;\nlayout(location = 4) in vec4 fa_world_tangent;\nlayout(location = 5) in vec2 fa_uv;\nlayout(location = 6) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\nfloat raise;\nvec4 tint;\n\nvoid fa_instance_unpack(vec4 fa_d0, vec4 fa_d1, vec4 fa_d2)\n{\n    raise = fa_d0.x;\n    tint = fa_d1;\n}\n\nvoid fa_inst_load()\n{\n    vec4 param = fa_inst_v0;\n    vec4 param_1 = fa_inst_v1;\n    vec4 param_2 = vec4(0.0);\n    fa_instance_unpack(param, param_1, param_2);\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _8869;\n    if (fa_mesh_fs_params[55].z > 0.5)\n    {\n        _8869 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _8869 = uv;\n    }\n    return _8869;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1703 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1710;\n    if (!_1703)\n    {\n        _1710 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1710 = _1703;\n    }\n    bool _1718;\n    if (!_1710)\n    {\n        _1718 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1718 = _1710;\n    }\n    bool _1725;\n    if (!_1718)\n    {\n        _1725 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1725 = _1718;\n    }\n    bool _1732;\n    if (!_1725)\n    {\n        _1732 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _1732 = _1725;\n    }\n    if (_1732)\n    {\n        return vec4(0.0);\n    }\n    vec4 _1742 = vec4(world_pos, 1.0);\n    float _1748 = dot(fa_mesh_fs_params[16], _1742);\n    if (!(_1748 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _1770 = vec2(dot(fa_mesh_fs_params[14], _1742), dot(fa_mesh_fs_params[15], _1742)) / vec2(_1748);\n    int _1774 = int(fa_mesh_fs_params[18].x);\n    int _1778 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _1778) + clamp(int(floor(((_1770.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _1778 - 1)) * _1774)) + clamp(int(floor(((_1770.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _1774 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _1854 = fa_cluster_texel(param);\n    return ivec2(int(_1854.x), int(_1854.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _7600 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _7603 = fwidth(_7600);\n    bool _7606 = fa_mesh_fs_params[25].y > 0.5;\n    bool _7613;\n    if (!_7606)\n    {\n        _7613 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _7613 = _7606;\n    }\n    if (_7613)\n    {\n        fa_rt_slope = min(1.5 * _7603, 0.100000001490116119384765625 * _7600);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _7628 = fa_cluster_lookup(param);\n    fa_cl_slot = _7628.x;\n    fa_cl_local = _7628.y;\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _8853 = fa_linear_to_srgb(param);\n        c = _8853;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _8861 = fa_srgb_to_linear(param_1);\n            c = _8861;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _625;\n    if (i.front_facing)\n    {\n        _625 = i.world_normal;\n    }\n    else\n    {\n        _625 = -i.world_normal;\n    }\n    vec3 _649 = normalize(i.world_tangent.xyz - (_625 * dot(_625, i.world_tangent.xyz)));\n    vec3 _676 = normalize(((_649 * m.x) + ((cross(_625, _649) * i.world_tangent.w) * m.y)) + (_625 * m.z));\n    vec3 _679;\n    if (i.front_facing)\n    {\n        _679 = _676;\n    }\n    else\n    {\n        _679 = -_676;\n    }\n    return _679;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec4 base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param = fa_mesh_fs_params[6].w;\n    float param_1 = 1.0;\n    vec3 param_2 = base_t.xyz;\n    float param_3 = fa_fix_of(param, param_1);\n    vec3 _9015 = fa_tex_fix(param_2, param_3);\n    vec4 _12449 = base_t;\n    _12449.x = _9015.x;\n    _12449.y = _9015.y;\n    _12449.z = _9015.z;\n    base_t = _12449;\n    vec4 _9029 = (_12449 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _12155 = i.world_normal;\n    vec2 _12178 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        float param_4 = fa_mesh_fs_params[6].w;\n        float param_5 = 16.0;\n        vec3 param_6 = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n        float param_7 = fa_fix_of(param_4, param_5);\n        vec3 _9064 = fa_tex_fix(param_6, param_7);\n        vec3 m = (_9064 * 2.0) - vec3(1.0);\n        bool _9071 = fa_mesh_fs_params[57].w > 0.5;\n        bool _9078;\n        if (_9071)\n        {\n            _9078 = fa_mesh_fs_params[56].x > 0.0;\n        }\n        else\n        {\n            _9078 = _9071;\n        }\n        if (_9078)\n        {\n            _12178 = m.xy;\n        }\n        else\n        {\n            vec3 _9087 = m;\n            vec2 _9089 = _9087.xy * fa_mesh_fs_params[6].x;\n            vec3 _12457 = _9087;\n            _12457.x = _9089.x;\n            _12457.y = _9089.y;\n            m = _12457;\n            SurfaceInput param_8 = i;\n            vec3 param_9 = _12457;\n            _12155 = fa_tangent_normal(param_8, param_9);\n        }\n    }\n    vec4 mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_10 = fa_mesh_fs_params[6].w;\n    float param_11 = 64.0;\n    vec3 param_12 = mrt.xyz;\n    float param_13 = fa_fix_of(param_10, param_11);\n    vec3 _9119 = fa_tex_fix(param_12, param_13);\n    vec4 _12460 = mrt;\n    _12460.x = _9119.x;\n    _12460.y = _9119.y;\n    _12460.z = _9119.z;\n    mrt = _12460;\n    vec4 _9149 = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    float param_14 = fa_mesh_fs_params[6].w;\n    float param_15 = 256.0;\n    vec3 param_16 = _9149.xyz;\n    float param_17 = fa_fix_of(param_14, param_15);\n    vec3 _9160 = fa_tex_fix(param_16, param_17);\n    float param_18 = fa_mesh_fs_params[6].w;\n    float param_19 = 4.0;\n    vec3 param_20 = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w).xyz;\n    float param_21 = fa_fix_of(param_18, param_19);\n    vec3 _9192 = fa_tex_fix(param_20, param_21);\n    float _12160 = fa_mesh_fs_params[20].x;\n    float _12161 = fa_mesh_fs_params[20].y;\n    float _12164 = fa_mesh_fs_params[20].z;\n    float _12163 = fa_mesh_fs_params[21].w;\n    float _12166 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _12160 *= _9160.y;\n            _12161 *= _9160.z;\n            _12163 *= _9149.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _12164 *= mrt.x;\n            _12166 *= mrt.w;\n        }\n    }\n    return Surface(_9029.xyz, _9029.w, _12155, clamp(fa_mesh_fs_params[5].x * _9119.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _9119.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_9160.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _9192), _12160, _12161, fa_mesh_fs_params[21].xyz, _12163, _12164, fa_mesh_fs_params[20].w, _12166, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[56].x, fa_mesh_fs_params[56].y, fa_mesh_fs_params[56].z, fa_mesh_fs_params[57].xyz, fa_mesh_fs_params[56].w, _12178);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += ((tint.xyz * tint.w) * fa_material[0].x);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _1934 = rect.zw - rect.xy;\n    vec2 _1938 = _1934 * atlas;\n    vec2 _1942 = ddx * _1938;\n    vec2 _1946 = ddy * _1938;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _1934), clamp(0.5 * log2(max(max(dot(_1942, _1942), dot(_1946, _1946)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _1979 = fa_mesh_fs_params[10].y < 0.5;\n    bool _1986;\n    if (!_1979)\n    {\n        _1986 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _1986 = _1979;\n    }\n    if (_1986)\n    {\n        return;\n    }\n    vec3 _1992 = dFdx(world_pos);\n    vec3 _1995 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _1999 = fa_cluster_texel(param);\n    int _2003 = int(_1999.w);\n    if (_2003 < 1)\n    {\n        return;\n    }\n    int _2013 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2013;\n    vec4 _2017 = fa_light_texel(param_1);\n    vec2 _2020 = _2017.yz;\n    int _2024 = int(_2017.w);\n    int param_2 = _2013 + 1;\n    vec4 _2029 = fa_light_texel(param_2);\n    float _2030 = _2029.x;\n    int _2036 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2040 = int(_1999.z);\n    vec3 _2305;\n    for (int k = 0; k < _2003; k++)\n    {\n        int _2053 = _2040 + k;\n        int param_3 = _2024 + (_2053 >> 2);\n        int _2070 = (_2013 + 2) + (int(fa_light_texel(param_3)[_2053 & 3]) * 7);\n        int param_4 = _2070 + 6;\n        vec4 _2075 = fa_light_texel(param_4);\n        if (((int(_2075.w + 0.5) >> _2036) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2070;\n        vec4 _2090 = fa_light_texel(param_5);\n        int param_6 = _2070 + 1;\n        vec4 _2095 = fa_light_texel(param_6);\n        int param_7 = _2070 + 2;\n        vec4 _2100 = fa_light_texel(param_7);\n        vec3 _2103 = _2090.xyz;\n        float _2108 = dot(_2103, world_pos) + _2090.w;\n        vec3 _2110 = _2095.xyz;\n        float _2115 = dot(_2110, world_pos) + _2095.w;\n        vec3 _2117 = _2100.xyz;\n        float _2122 = dot(_2117, world_pos) + _2100.w;\n        bool _2127 = abs(_2108) > 0.5;\n        bool _2135;\n        if (!_2127)\n        {\n            _2135 = abs(_2115) > 0.5;\n        }\n        else\n        {\n            _2135 = _2127;\n        }\n        bool _2143;\n        if (!_2135)\n        {\n            _2143 = abs(_2122) > 0.5;\n        }\n        else\n        {\n            _2143 = _2135;\n        }\n        if (_2143)\n        {\n            continue;\n        }\n        float _2158 = clamp(dot(geo_normal, normalize(_2117)) * _2075.z, 0.0, 1.0);\n        if (_2158 <= 0.0)\n        {\n            continue;\n        }\n        float _2178 = (clamp((0.5 - abs(_2122)) * 10.0, 0.0, 1.0) * _2158) * _2075.x;\n        vec2 _2186 = vec2(_2108 + 0.5, 0.5 - _2115);\n        vec2 _2196 = vec2(dot(_2103, _1992), dot(_2110, _1992));\n        vec2 _2206 = vec2(dot(_2103, _1995), dot(_2110, _1995));\n        int param_8 = _2070 + 5;\n        vec4 _2211 = fa_light_texel(param_8);\n        int param_9 = _2070 + 3;\n        vec4 _2216 = fa_light_texel(param_9);\n        int param_10 = _2070 + 4;\n        vec4 _2221 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2211.xyz;\n        bool _2231 = _2216.z > _2216.x;\n        if (_2231)\n        {\n            vec4 param_11 = _2216;\n            vec2 param_12 = _2186;\n            vec2 param_13 = _2020;\n            vec2 param_14 = _2196;\n            vec2 param_15 = _2206;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2030 > 0.5) && (_2030 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2257 = fa_dc_to_linear(param_16);\n                vec4 _12256 = tx;\n                _12256.x = _2257.x;\n                _12256.y = _2257.y;\n                _12256.z = _2257.z;\n                tx = _12256;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2178 * tex_a) * _2211.w, 0.0, 1.0)));\n        if (_2221.z > _2221.x)\n        {\n            vec4 param_17 = _2221;\n            vec2 param_18 = _2186;\n            vec2 param_19 = _2020;\n            vec2 param_20 = _2196;\n            vec2 param_21 = _2206;\n            vec4 _2301 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2030 > 1.5)\n            {\n                vec3 param_22 = _2301.xyz;\n                vec3 _2311 = fa_dc_to_srgb(param_22);\n                _2305 = _2311;\n            }\n            else\n            {\n                _2305 = _2301.xyz;\n            }\n            vec3 _2320 = (_2305 * 2.0) - vec3(1.0);\n            vec2 _2325 = _2320.xy * _2075.y;\n            vec3 _2347 = (normalize(_2103) * _2325.x) + (normalize(_2110) * _2325.y);\n            vec3 _2350 = normalize(normal);\n            normal = normalize(mix(_2350, normalize((_2350 * max(_2320.z, 0.0500000007450580596923828125)) + (_2347 - (_2350 * dot(_2350, _2347)))), vec3(clamp(_2178 * (_2231 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _9521 = ix < org.x;\n    bool _9530;\n    if (!_9521)\n    {\n        _9530 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _9530 = _9521;\n    }\n    bool _9538;\n    if (!_9530)\n    {\n        _9538 = iz < org.y;\n    }\n    else\n    {\n        _9538 = _9530;\n    }\n    bool _9547;\n    if (!_9538)\n    {\n        _9547 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _9547 = _9538;\n    }\n    if (_9547)\n    {\n        return 0.0;\n    }\n    int _9557 = ((ix & 31) * 32) + (iz & 31);\n    int _9562 = base + (_9557 >> 2);\n    vec4 _9573 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_9562 & 1023, _9562 >> 10), 0);\n    int _9576 = _9557 & 3;\n    float _9580;\n    if (_9576 == 0)\n    {\n        _9580 = _9573.x;\n    }\n    else\n    {\n        float _9588;\n        if (_9576 == 1)\n        {\n            _9588 = _9573.y;\n        }\n        else\n        {\n            float _9596;\n            if (_9576 == 2)\n            {\n                _9596 = _9573.z;\n            }\n            else\n            {\n                _9596 = _9573.w;\n            }\n            _9588 = _9596;\n        }\n        _9580 = _9588;\n    }\n    return float(y < (_9580 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[62].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _9626 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _9631 = _9626.xz - vec2(0.5);\n    vec2 _9634 = floor(_9631);\n    vec2 _9638 = _9631 - _9634;\n    int _9642 = int(_9634.x);\n    int _9646 = int(_9634.y);\n    int _9650 = int(fa_mesh_fs_params[62].x);\n    ivec2 _9658 = ivec2(int(fa_mesh_fs_params[62].y), int(fa_mesh_fs_params[62].z));\n    int param = _9642;\n    int param_1 = _9646;\n    float _9666 = _9626.y;\n    float param_2 = _9666;\n    int param_3 = _9650;\n    ivec2 param_4 = _9658;\n    int _9674 = _9642 + 1;\n    int param_5 = _9674;\n    int param_6 = _9646;\n    float param_7 = _9666;\n    int param_8 = _9650;\n    ivec2 param_9 = _9658;\n    int _9688 = _9646 + 1;\n    int param_10 = _9642;\n    int param_11 = _9688;\n    float param_12 = _9666;\n    int param_13 = _9650;\n    ivec2 param_14 = _9658;\n    int param_15 = _9674;\n    int param_16 = _9688;\n    float param_17 = _9666;\n    int param_18 = _9650;\n    ivec2 param_19 = _9658;\n    float _9718 = _9638.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _9718), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _9718), _9638.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[63].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _9308 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _9318 = _9308 + vec3(dot(_9308, _9308.yzx + vec3(33.3300018310546875)));\n    return fract((_9318.x + _9318.y) * _9318.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _9332 = floor(p);\n    vec2 _9335 = fract(p);\n    vec2 _9343 = (_9335 * _9335) * (vec2(3.0) - (_9335 * 2.0));\n    vec2 _9348 = mod(_9332, vec2(period));\n    vec2 _9355 = mod(_9332 + vec2(1.0), vec2(period));\n    vec2 param = _9348;\n    vec2 param_1 = vec2(_9355.x, _9348.y);\n    float _9367 = _9343.x;\n    vec2 param_2 = vec2(_9348.x, _9355.y);\n    vec2 param_3 = _9355;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _9367), mix(fa_hash21(param_2), fa_hash21(param_3), _9367), _9343.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _9410 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_9410 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _9418 = xz * 3.0;\n    vec2 _9424 = mod(floor(_9418), vec2(3840.0));\n    vec2 param = _9424 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _9442 = fract(_9418) - vec2(0.5);\n    vec2 param_1 = _9424 + vec2(3.0);\n    vec2 param_2 = _9424 + vec2(29.0);\n    vec2 _9460 = _9442 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _9424 + vec2(17.0);\n    float _9472 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _9475 = length(_9460);\n    float _9480 = _9475 - (_9472 * 0.3499999940395355224609375);\n    return (_9460 / vec2(max(_9475, 9.9999997473787516355514526367188e-05))) * ((sin(_9480 * 70.0) * (((1.0 - _9472) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_9480)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_9442.x), abs(_9442.y))))) * _9410);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _9734 = clamp(fa_mesh_fs_params[60].x, 0.0, 1.0);\n    float wet = _9734;\n    float _9738 = clamp(fa_mesh_fs_params[60].y, 0.0, 1.0);\n    float snow = _9738;\n    float _9742 = clamp(fa_mesh_fs_params[60].w, 0.0, 1.0);\n    float pud = _9742;\n    if (((_9734 <= 0.0) && (_9738 <= 0.0)) && (_9742 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _9760 = 1.0 - fa_shelter(param);\n    float _9762 = wet;\n    float _9763 = _9762 * _9760;\n    wet = _9763;\n    float _9765 = snow;\n    float _9766 = _9765 * _9760;\n    snow = _9766;\n    float _9768 = pud;\n    float _9769 = _9768 * _9760;\n    pud = _9769;\n    if (((_9763 <= 0.0) && (_9766 <= 0.0)) && (_9769 <= 0.0))\n    {\n        return;\n    }\n    vec3 _9784 = s.normal;\n    float _9788 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_9784).y);\n    float _9791 = s.metallic;\n    float _9793 = 1.0 - clamp(_9791, 0.0, 1.0);\n    float _9797 = 1.0 - _9788;\n    float _9798 = wet * _9797;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _9798) * _9793));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _9798);\n    float _9821 = (0.300000011920928955078125 * _9798) * _9793;\n    if (_9821 > s.clearcoat)\n    {\n        s.clearcoat = _9821;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _9834;\n    if (pud > 0.0)\n    {\n        _9834 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _9834 = 0.0;\n    }\n    if (_9834 > 0.0)\n    {\n        vec2 _9852 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _9852 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_9852 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _9885 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _9834) * _9797;\n        if (_9885 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_9885));\n            float _9900 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n            if (_9900 > 0.0)\n            {\n                vec2 param_5 = _9852;\n                float param_6 = _9900;\n                float param_7 = fa_footprint;\n                vec2 _9912 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_9912.x, 0.0, _9912.y) * _9885);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _9885));\n            s.metallic *= (1.0 - _9885);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _9885);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _9885);\n            s.clearcoat = max(s.clearcoat, _9885);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[54].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_9788 * 0.949999988079071044921875));\n    s.metallic *= _9797;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _9788);\n    s.clearcoat *= _9797;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _5582 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _5590 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _5593 = int(_5582);\n    int _5596 = int(_5590);\n    float _5606 = _5590 - float(_5596);\n    int _5661 = (_5593 * 9) + _5596;\n    int _5681 = ((_5593 + 1) * 9) + _5596;\n    return mix(mix(_5657[_5661], _5657[_5661 + 1], _5606), mix(_5657[_5681], _5657[_5681 + 1], _5606), _5582 - float(_5593));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _12064 = false;\n    float _12065 = 1.0;\n    float _12066 = 1.0;\n    float _12067 = 1.0;\n    float _12068 = 0.0;\n    float _12069 = 0.0;\n    float _12070 = 0.0;\n    float _12071 = 0.0;\n    float _12073 = 1.0;\n    bool _12074 = false;\n    vec3 _12075 = vec3(0.0);\n    float _12076 = 1.0;\n    float _12077 = 1.0;\n    float _12078 = 1.0;\n    float _12079 = 0.0;\n    float _12080 = 0.0;\n    vec3 _12081 = vec3(1.0, 0.0, 0.0);\n    vec3 _12082 = vec3(0.0, 0.0, 1.0);\n    float _12083 = 1.0;\n    float _12084 = 1.0;\n    bool _12085 = false;\n    float _12086 = 0.0;\n    vec3 _12087 = vec3(1.0, 0.0, 0.0);\n    float _12088 = 0.0;\n    float _12089 = 0.0;\n    vec3 _12090 = vec3(1.0);\n    float _12091 = 0.0;\n    float _5740 = clamp(s.specular, 0.0, 1.0);\n    float _5744 = clamp(s.ior, 1.0, 3.0);\n    bool _5749 = (_5740 != 1.0) || (_5744 != 1.5);\n    bool _5757;\n    if (!_5749)\n    {\n        _5757 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _5757 = _5749;\n    }\n    if (_5757)\n    {\n        float _5765 = (_5744 - 1.0) / (_5744 + 1.0);\n        f0 = mix(min(vec3(_5765 * _5765) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _5740, s.albedo, vec3(metallic));\n        _12065 = mix(_5740, 1.0, metallic);\n        _12064 = true;\n    }\n    float _5792 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_5792 > 0.0)\n    {\n        float _5800 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _12068 = _5792;\n        _12069 = _5800;\n        float _5807 = _5800 * _5800;\n        _12070 = _5807;\n        _12071 = _5807 * _5807;\n        float _5819 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _12073 = _5819;\n        _12066 = 1.0 - (_5792 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _5819, 0.0, 1.0), 5.0))));\n        _12064 = true;\n    }\n    vec3 _5838 = max(s.sheen_color, vec3(0.0));\n    float _5847 = max(_5838.x, max(_5838.y, _5838.z));\n    if (_5847 > 0.0)\n    {\n        float _5855 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _12074 = true;\n        _12075 = _5838;\n        _12076 = _5855;\n        _12077 = _5855 * _5855;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _5855;\n        float _5872 = fa_sheen_albedo(param, param_1);\n        _12079 = _5872;\n        _12078 = 1.0 - min(_5847 * _5872, 1.0);\n        _12064 = true;\n    }\n    _12067 = _12066 * _12078;\n    float _5891 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_5891 != 0.0)\n    {\n        vec3 _5906 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _5906;\n        if (dot(_5906, _5906) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _5918 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_5918.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _5918.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _5918.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _5922 = t;\n        vec3 _5923 = normalize(_5922);\n        t = _5923;\n        vec3 _5948 = normalize((_5923 * cos(s.anisotropy_rotation)) + ((cross(n, _5923) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _12081 = _5948;\n        _12082 = cross(n, _5948);\n        float _5958 = roughness * roughness;\n        float _5964 = mix(_5958, 1.0, _5891 * _5891);\n        bool _5966 = _5891 > 0.0;\n        _12083 = _5966 ? _5964 : _5958;\n        _12084 = _5966 ? _5958 : _5964;\n        _12080 = _5891;\n        _12064 = true;\n    }\n    float _5983 = clamp(s.hair, 0.0, 1.0);\n    if (_5983 > 0.0)\n    {\n        vec3 _5998 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _5998;\n        if (dot(_5998, _5998) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _6009 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_6009.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _6009.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _6009.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _6013 = t_1;\n        vec3 _6014 = normalize(_6013);\n        t_1 = _6014;\n        vec3 _6023 = cross(n, _6014) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _12087 = normalize((t_1 * s.hair_flow.x) + (_6023 * s.hair_flow.y));\n        }\n        else\n        {\n            _12087 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_6023 * sin(s.anisotropy_rotation)));\n        }\n        _12085 = true;\n        _12086 = _5983;\n        _12088 = clamp(s.hair_shift, -1.0, 1.0);\n        _12089 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _12090 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _12091 = clamp(s.hair_wrap, 0.0, 1.0) * _5983;\n        _12064 = true;\n    }\n    return FaLayers(_12064, _12065, _12066, _12067, _12068, _12069, _12070, _12071, i.world_normal, _12073, _12074, _12075, _12076, _12077, _12078, _12079, _12080, _12081, _12082, _12083, _12084, _12085, _12086, _12087, _12088, _12089, _12090, _12091);\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _4740 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _4740;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[60].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _5393 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _5398 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_5393 > 0.0005000000237487256526947021484375)\n    {\n        if (_5398)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _5393;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _5393;\n        }\n    }\n    bool _5449 = fa_mesh_fs_params[42].w > 0.0;\n    if (_5449)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _5480 = fa_mesh_fs_params[47].w > 0.0;\n    if (_5480)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_5398 || _5449) || _5480)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _4760 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _4763 = _4760.x;\n    float _4765 = _4760.z;\n    vec2 e = vec2(_4763, _4765);\n    if (_4760.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_4765)) * ((_4763 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_4763)) * ((_4765 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _10000 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _10005 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _10010 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _10015 = fa_light_texel(param_3);\n    bool _10018 = _10015.z < 0.5;\n    bool _10026;\n    if (!_10018)\n    {\n        _10026 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _10026 = _10018;\n    }\n    if (_10026)\n    {\n        return vec3(0.0);\n    }\n    float _10033 = max(_10000.w, 9.9999997473787516355514526367188e-05);\n    vec3 _10036 = _10005.xyz;\n    vec3 _10040 = _10000.xyz;\n    vec3 _10044 = (fa_world_pos - _10040) / vec3(_10033);\n    vec3 _10053 = min(_10044 + vec3(0.5), (_10036 - vec3(0.5)) - _10044);\n    float _10062 = min(_10053.x, min(_10053.y, _10053.z));\n    if (!(_10062 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _10077 = _10036 - vec3(1.0);\n    vec3 _10078 = clamp(_10044, vec3(0.0), _10077);\n    vec3 _10086 = min(floor(_10078), max(_10036 - vec3(2.0), vec3(0.0)));\n    vec3 _10090 = _10078 - _10086;\n    vec3 _10101 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _10033));\n    int _10106 = int(_10010.y + 0.5);\n    float _10111 = 0.3257350027561187744140625 * n.y;\n    float _10115 = 0.3257350027561187744140625 * n.z;\n    float _10119 = 0.3257350027561187744140625 * n.x;\n    float _10126 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _10133 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _10142 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _10149 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _10162 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _10169 = 8 + int(_10015.w);\n    float _10196;\n    float _10209;\n    float _10223;\n    for (int k = 0; k < _10169; k++)\n    {\n        float _10182 = float(k & 1);\n        float _10186 = float((k >> 1) & 1);\n        float _10190 = float((k >> 2) & 1);\n        if (_10182 > 0.5)\n        {\n            _10196 = _10090.x;\n        }\n        else\n        {\n            _10196 = 1.0 - _10090.x;\n        }\n        if (_10186 > 0.5)\n        {\n            _10209 = _10090.y;\n        }\n        else\n        {\n            _10209 = 1.0 - _10090.y;\n        }\n        if (_10190 > 0.5)\n        {\n            _10223 = _10090.z;\n        }\n        else\n        {\n            _10223 = 1.0 - _10090.z;\n        }\n        float _10233 = (_10196 * _10209) * _10223;\n        if (!(_10233 > 0.0))\n        {\n            continue;\n        }\n        vec3 _10246 = min(_10086 + vec3(_10182, _10186, _10190), _10077);\n        int _10266 = int(((_10010.x + _10246.x) + (_10005.x * (_10246.y + (_10005.y * _10246.z)))) + 0.5);\n        vec2 _10280 = vec2(float(_10266 % _10106) * 10.0, 1024.0 + (float(_10266 / _10106) * 11.0));\n        vec2 param_4 = _10280 + vec2(9.5, 10.5);\n        vec4 _10288 = fa_gi_fetch(param_4);\n        bool _10291 = _10288.y < 0.5;\n        bool _10300;\n        if (!_10291)\n        {\n            _10300 = _10288.x > _10015.y;\n        }\n        else\n        {\n            _10300 = _10291;\n        }\n        if (_10300)\n        {\n            continue;\n        }\n        vec3 _10312 = _10101 - (_10040 + (_10246 * _10033));\n        float _10315 = length(_10312);\n        vec3 _10321 = _10312 / vec3(max(_10315, 9.9999997473787516355514526367188e-05));\n        float _10331 = max(9.9999997473787516355514526367188e-05, (dot(-_10321, n) + 1.0) * 0.5);\n        float w = _10233 * (_10331 * _10331);\n        vec3 param_5 = _10321;\n        vec2 param_6 = (_10280 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _10350 = fa_gi_fetch(param_6);\n        float _10357 = _10315 / max(_10010.z, 9.9999997473787516355514526367188e-05);\n        float _10360 = _10350.x;\n        if (_10357 > _10360)\n        {\n            float _10373 = max(_10350.y - (_10360 * _10360), 0.0);\n            float _10378 = _10357 - _10360;\n            float _10387 = _10373 / max(_10373 + (_10378 * _10378), 9.9999999600419720025001879548654e-13);\n            w *= ((_10387 * _10387) * _10387);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _10280 + vec2(0.5, 10.5);\n        vec2 param_8 = _10280 + vec2(1.5, 10.5);\n        vec2 param_9 = _10280 + vec2(2.5, 10.5);\n        vec2 param_10 = _10280 + vec2(3.5, 10.5);\n        vec2 param_11 = _10280 + vec2(4.5, 10.5);\n        vec2 param_12 = _10280 + vec2(5.5, 10.5);\n        vec2 param_13 = _10280 + vec2(6.5, 10.5);\n        vec2 param_14 = _10280 + vec2(7.5, 10.5);\n        vec2 param_15 = _10280 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _10111)) + (fa_gi_fetch(param_9).xyz * _10115)) + (fa_gi_fetch(param_10).xyz * _10119)) + (fa_gi_fetch(param_11).xyz * _10126)) + (fa_gi_fetch(param_12).xyz * _10133)) + (fa_gi_fetch(param_13).xyz * _10142)) + (fa_gi_fetch(param_14).xyz * _10149)) + (fa_gi_fetch(param_15).xyz * _10162)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_10062 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _10511;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _10511 = _10015.x;\n    }\n    else\n    {\n        _10511 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_10010.w * _10511);\n}\n\nvec3 fa_gi_light(vec3 n, inout float left)\n{\n    left = 1.0;\n    vec3 acc = vec3(0.0);\n    bool _10532 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10540;\n    if (_10532)\n    {\n        _10540 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10540 = _10532;\n    }\n    vec4 _10541;\n    if (_10540)\n    {\n        _10541 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10541 = fa_mesh_fs_params[0];\n    }\n    vec3 _10553 = normalize(_10541.xyz - fa_world_pos);\n    int _10558 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _10563 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _10563) && (k < 8); k++)\n    {\n        int param = _10558 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _10553;\n        vec3 _10588 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _10593 = param_3 * left;\n        acc += (_10588 * _10593);\n        left -= _10593;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = vec3(0.0);\n    float left = 1.0;\n    if (fa_mesh_fs_params[52].y > 0.5)\n    {\n        vec3 param = n;\n        float param_1;\n        vec3 _10622 = fa_gi_light(param, param_1);\n        left = param_1;\n        gi = _10622;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_2 = n;\n    return gi + (fa_ambient_light(param_2) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _10664 = vec4(fa_world_pos, 1.0);\n        vec2 _10683 = vec2(dot(fa_mesh_fs_params[26], _10664), dot(fa_mesh_fs_params[27], _10664)) / vec2(max(dot(fa_mesh_fs_params[28], _10664), 9.9999997473787516355514526367188e-05));\n        float _10692;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _10692 = (_10683.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _10692 = 0.5 - (_10683.y * 0.5);\n        }\n        return texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_10683.x * 0.5) + 0.5, _10692) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz;\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nbool fa_light_baked(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.5;\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _7570;\n    if (fa_lm.z > 0.5)\n    {\n        _7570 = 0.0;\n    }\n    else\n    {\n        _7570 = 1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0);\n    }\n    bool _7581 = _7570 < 1.0;\n    bool _7587;\n    if (_7581)\n    {\n        int param = li;\n        _7587 = fa_light_baked(param);\n    }\n    else\n    {\n        _7587 = _7581;\n    }\n    return _7587 ? _7570 : 1.0;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _7801 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _7807;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _7807 = normalize(_7801);\n    }\n    else\n    {\n        _7807 = normalize(_7801 - world_pos);\n    }\n    vec3 _7822;\n    if (dot(gn, _7807) < 0.0)\n    {\n        _7822 = -gn;\n    }\n    else\n    {\n        _7822 = gn;\n    }\n    return _7822;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _929 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _942 = (c - (ru * hx)) - p;\n        vec3 _948 = ru * (2.0 * hx);\n        float _954 = max(dot(_948, _948), 9.9999999392252902907785028219223e-09);\n        float _958 = dot(_942, _948);\n        float t = clamp((-_958) / _954, 0.0, 1.0);\n        if (_929)\n        {\n            float _973 = dot(r, _948);\n            float _979 = _954 - (_973 * _973);\n            if (abs(_979) > (9.9999997473787516355514526367188e-06 * _954))\n            {\n                t = clamp(((dot(r, _942) * _973) - _958) / _979, 0.0, 1.0);\n            }\n        }\n        return (p + _942) + (_948 * t);\n    }\n    vec3 q = p;\n    float _1011 = dot(r, axis);\n    bool _1019;\n    if (_929)\n    {\n        _1019 = abs(_1011) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1019 = _929;\n    }\n    if (_1019)\n    {\n        float _1029 = dot(c - p, axis) / _1011;\n        if (_1029 > 0.0)\n        {\n            q = p + (r * _1029);\n        }\n    }\n    vec3 _1042 = q - c;\n    vec2 xy = vec2(dot(_1042, ru), dot(_1042, uu));\n    if (shape > 0.5)\n    {\n        float _1057 = length(xy);\n        if (_1057 > hx)\n        {\n            xy *= (hx / _1057);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _691 = abs(d);\n    float _693 = _691.x;\n    float _695 = _691.y;\n    bool _696 = _693 >= _695;\n    bool _704;\n    if (_696)\n    {\n        _704 = _693 >= _691.z;\n    }\n    else\n    {\n        _704 = _696;\n    }\n    int _705;\n    if (_704)\n    {\n        _705 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _719;\n        if (_695 >= _691.z)\n        {\n            _719 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _719 = (d.z > 0.0) ? 4 : 5;\n        }\n        _705 = _719;\n    }\n    return _705;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _849 = dot(d, right);\n    float _853 = dot(d, up);\n    float _864;\n    if (((_849 * _849) + (_853 * _853)) > 1.0000000133514319600180897396058e-10)\n    {\n        _864 = atan(_853, _849) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _864 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_864 - floor(_864)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1095 = fa_light_base(param);\n    bool _1099 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1095;\n    vec4 _1103 = fa_light_texel(param_1);\n    int param_2 = _1095 + 1;\n    vec4 _1108 = fa_light_texel(param_2);\n    float _1111 = _1108.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1123 = _1099 && (_1111 > 2.5);\n    fa_light_is_area = _1123;\n    bool _1125 = _1111 < 0.5;\n    vec3 l;\n    if (_1125)\n    {\n        l = normalize(_1103.xyz);\n        if (_1099)\n        {\n            int param_3 = _1095 + 6;\n            vec4 _1139 = fa_light_texel(param_3);\n            if (_1139.z > 0.5)\n            {\n                int param_4 = _1095 + 4;\n                vec4 _1149 = fa_light_texel(param_4);\n                int param_5 = _1095 + 5;\n                vec4 _1154 = fa_light_texel(param_5);\n                vec2 param_6 = _1139.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1149.xyz) * _1149.w, (-dot(world_pos, _1154.xyz)) * _1154.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1184 = _1103.xyz;\n        vec3 _1186 = _1184 - world_pos;\n        vec3 to_light = _1186;\n        float _1189 = length(_1186);\n        float reach = _1189;\n        bool front = true;\n        if (_1123)\n        {\n            int param_8 = _1095 + 7;\n            reach = max(_1189 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1095 + 4;\n            vec4 _1213 = fa_light_texel(param_9);\n            int param_10 = _1095 + 5;\n            vec4 _1218 = fa_light_texel(param_10);\n            int param_11 = _1095 + 6;\n            vec4 _1223 = fa_light_texel(param_11);\n            float _1224 = _1223.w;\n            int param_12 = _1095 + 2;\n            vec3 _1231 = normalize(fa_light_texel(param_12).xyz);\n            bool _1233 = _1224 > 1.5;\n            bool _1241;\n            if (!_1233)\n            {\n                _1241 = dot(_1231, to_light) < 0.0;\n            }\n            else\n            {\n                _1241 = _1233;\n            }\n            front = _1241;\n            vec3 r = vec3(0.0);\n            bool _1248 = fa_mesh_fs_params[65].x > 0.0;\n            bool _1259;\n            if (_1248)\n            {\n                _1259 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n            }\n            else\n            {\n                _1259 = _1248;\n            }\n            vec4 _1260;\n            if (_1259)\n            {\n                _1260 = fa_mesh_fs_params[64];\n            }\n            else\n            {\n                _1260 = fa_mesh_fs_params[0];\n            }\n            vec3 _1273 = _1260.xyz - world_pos;\n            bool _1277 = dot(n, n) > 0.5;\n            bool _1285;\n            if (_1277)\n            {\n                _1285 = dot(_1273, _1273) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1285 = _1277;\n            }\n            if (_1285)\n            {\n                r = reflect(-normalize(_1273), normalize(n));\n            }\n            vec3 param_13 = _1184;\n            vec3 param_14 = _1231;\n            vec3 param_15 = _1213.xyz;\n            vec3 param_16 = _1218.xyz;\n            float param_17 = _1213.w;\n            float param_18 = _1218.w;\n            float param_19 = _1224;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1321 = length(to_light);\n        dist = _1321;\n        l = to_light / vec3(max(_1321, 9.9999997473787516355514526367188e-05));\n        float _1335 = reach / max(_1103.w, 0.001000000047497451305389404296875);\n        float _1341 = clamp(1.0 - (_1335 * _1335), 0.0, 1.0);\n        float _1343;\n        if (front)\n        {\n            _1343 = _1341 * _1341;\n        }\n        else\n        {\n            _1343 = 0.0;\n        }\n        atten = _1343;\n        bool _1354 = _1111 < 2.5;\n        if ((_1111 > 1.5) && _1354)\n        {\n            int param_22 = _1095 + 2;\n            vec4 _1362 = fa_light_texel(param_22);\n            float _1372 = _1362.w;\n            int param_23 = _1095 + 3;\n            vec4 _1377 = fa_light_texel(param_23);\n            float _1378 = _1377.x;\n            float cos_inner = _1378;\n            if (_1378 > 1.5)\n            {\n                cos_inner = mix(_1372, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1372, cos_inner, dot(-l, normalize(_1362.xyz)));\n        }\n        if (_1099 && (_1111 < 1.5))\n        {\n            int param_24 = _1095 + 6;\n            vec4 _1402 = fa_light_texel(param_24);\n            if (_1402.z > 0.5)\n            {\n                vec3 _1410 = -to_light;\n                int param_25 = _1095 + 4;\n                int param_26 = _1095 + 5;\n                vec3 _1424 = fa_light_texel(param_25).xyz;\n                vec3 _1428 = fa_light_texel(param_26).xyz;\n                vec3 _1437 = vec3(dot(_1410, _1424), dot(_1410, _1428), dot(_1410, cross(_1424, _1428)));\n                vec3 param_27 = _1437;\n                int _1441 = fa_cube_face(param_27);\n                int param_28 = _1441;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1468 = vec2(dot(_1437, cross(param_29, param_30)), dot(_1437, param_30)) / vec2(max(dot(_1437, param_29), 9.9999997473787516355514526367188e-05));\n                int _1472 = _1441 / 3;\n                vec2 param_31 = _1402.xy + (vec2(float(_1441 - (_1472 * 3)), float(_1472)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1468.x), 0.5 - (0.5 * _1468.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1095 + 7;\n            vec4 _1502 = fa_light_texel(param_33);\n            if (_1502.z > 0.5)\n            {\n                int param_34 = _1095 + 2;\n                int param_35 = _1095 + 4;\n                int param_36 = _1095 + 5;\n                vec2 param_37 = _1502.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1099 && _1354)\n            {\n                int param_42 = _1095 + 6;\n                vec4 _1549 = fa_light_texel(param_42);\n                int param_43 = _1095 + 7;\n                vec4 _1554 = fa_light_texel(param_43);\n                bool _1557 = _1549.z > 0.5;\n                bool _1564;\n                if (!_1557)\n                {\n                    _1564 = _1554.z > 0.5;\n                }\n                else\n                {\n                    _1564 = _1557;\n                }\n                if (_1564)\n                {\n                    int param_44 = _1095 + 2;\n                    vec4 _1571 = fa_light_texel(param_44);\n                    vec3 _1575 = normalize(_1571.xyz);\n                    int param_45 = _1095 + 4;\n                    vec4 _1580 = fa_light_texel(param_45);\n                    int param_46 = _1095 + 5;\n                    vec4 _1585 = fa_light_texel(param_46);\n                    if (_1557)\n                    {\n                        vec3 _1593 = -to_light;\n                        float _1600 = _1571.w;\n                        float _1616 = 0.5 / max(dot(_1593, _1575) * (sqrt(max(1.0 - (_1600 * _1600), 0.0)) / max(_1600, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1549.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1593, _1580.xyz) * _1616), 0.5 - (dot(_1593, _1585.xyz) * _1616));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1554.z > 0.5)\n                    {\n                        vec2 param_49 = _1554.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1575;\n                        vec3 param_52 = _1580.xyz;\n                        vec3 param_53 = _1585.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _12052 = _1108.xyz * atten;\n    if (_1099)\n    {\n        _12052 *= fa_light_tint;\n    }\n    int _1685;\n    if (_1125)\n    {\n        _1685 = 0;\n    }\n    else\n    {\n        _1685 = ((_1111 > 1.5) && (_1111 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _12052, atten, 1.0, dist, _1685);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2429;\n    if (i == 0)\n    {\n        _2429 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2445;\n        if (i == 1)\n        {\n            _2445 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2453;\n            if (i == 2)\n            {\n                _2453 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2453 = fa_shadows[24].w;\n            }\n            _2445 = _2453;\n        }\n        _2429 = _2445;\n    }\n    return _2429;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nbool fa_vsm_page_at(int level, vec3 world, vec3 n, vec3 l, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int param = level;\n    vec4 _2886 = fa_vsm_texel(param);\n    int param_1 = 12;\n    vec4 _2890 = fa_vsm_texel(param_1);\n    int param_2 = 13;\n    vec4 _2894 = fa_vsm_texel(param_2);\n    int param_3 = 14;\n    vec4 _2897 = fa_vsm_texel(param_3);\n    float _2902 = exp2(float(level));\n    vec3 _2907 = _2890.xyz;\n    vec3 _2911 = _2894.xyz;\n    vec2 _2915 = _2886.xy;\n    vec2 _2918 = vec2(0.125 * _2902);\n    vec2 _2920 = floor((vec2(dot(world, _2907), dot(world, _2911)) - _2915) / _2918);\n    float _2922 = _2920.x;\n    bool _2923 = _2922 < 0.0;\n    bool _2930;\n    if (!_2923)\n    {\n        _2930 = _2920.y < 0.0;\n    }\n    else\n    {\n        _2930 = _2923;\n    }\n    bool _2937;\n    if (!_2930)\n    {\n        _2937 = _2922 >= 64.0;\n    }\n    else\n    {\n        _2937 = _2930;\n    }\n    bool _2944;\n    if (!_2937)\n    {\n        _2944 = _2920.y >= 64.0;\n    }\n    else\n    {\n        _2944 = _2937;\n    }\n    if (_2944)\n    {\n        return false;\n    }\n    ivec2 _2958 = (ivec2(_2886.zw + vec2(0.5)) + ivec2(_2920)) & ivec2(63);\n    int _2966 = (_2958.y * 64) + _2958.x;\n    int param_4 = (1024 * (1 + level)) + (_2966 >> 2);\n    vec4 _2976 = fa_vsm_texel(param_4);\n    int _2979 = _2966 & 3;\n    float _2983;\n    if (_2979 == 0)\n    {\n        _2983 = _2976.x;\n    }\n    else\n    {\n        float _2991;\n        if (_2979 == 1)\n        {\n            _2991 = _2976.y;\n        }\n        else\n        {\n            float _2999;\n            if (_2979 == 2)\n            {\n                _2999 = _2976.z;\n            }\n            else\n            {\n                _2999 = _2976.w;\n            }\n            _2991 = _2999;\n        }\n        _2983 = _2991;\n    }\n    if (_2983 < 0.5)\n    {\n        return false;\n    }\n    float _3019 = float(_2983 > 8191.5);\n    int _3028 = int((_2983 - (_3019 * 8192.0)) + 0.5) - 1;\n    int _3033 = int(_2897.w + 0.5);\n    int param_5 = 16;\n    vec4 _3036 = fa_vsm_texel(param_5);\n    float _3040 = _2902 * 0.0009765625;\n    float _3045 = clamp(dot(n, l), 0.0, 1.0);\n    float _3051 = sqrt(1.0 - (_3045 * _3045));\n    float _3057 = min(_3051 / max(_3045, 0.20000000298023223876953125), 4.0);\n    float _3062;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3062 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3062 = _2902 * 0.00146484375;\n    }\n    vec3 _3078 = world + (n * (_3062 * _3051));\n    int _3108 = _3028 / _3033;\n    vec2 _3124 = (vec2(float(_3028 - (_3108 * _3033)), float(_3108)) * 136.0) + vec2(4.0, 4.0 + _3036.w);\n    vec2 _3129 = _3036.xy;\n    uv = (_3124 + clamp((((vec2(dot(_3078, _2907), dot(_3078, _2911)) - _2915) / _2918) - _2920) * 128.0, vec2(-4.0), vec2(132.0))) / _3129;\n    rect = vec4((_3124 - vec2(3.5)) / _3129, (_3124 + vec2(131.5)) / _3129);\n    float _3153 = max(_3036.z, 0.001000000047497451305389404296875);\n    float _3158;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3158 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3158 = _2902 * 0.00146484375;\n    }\n    z = vec4(clamp((dot(_3078, _2897.xyz) - _2890.w) * _2894.w, 0.0, 1.0) - ((_3158 * (1.0 + (0.5 * _3057))) / _3153), _3040, _3153, ((_3040 * min(_3057, 3.0)) * 0.5) / _3153);\n    fa_vsm_fresh = _3019;\n    return true;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _2737 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _2742 = clamp(dot(n, l), 0.0, 1.0);\n    float _2748 = sqrt(1.0 - (_2742 * _2742));\n    float _2756 = min(_2748 / max(_2742, 0.20000000298023223876953125), 4.0);\n    float _2761;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _2761 = fa_shadows[26].y;\n    }\n    else\n    {\n        _2761 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _2786 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_2761 * _2748)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _2786.xy;\n    z = vec4(0.0);\n    float _2794 = _2786.x;\n    bool _2797 = _2794 < rect.x;\n    bool _2806;\n    if (!_2797)\n    {\n        _2806 = _2794 > rect.z;\n    }\n    else\n    {\n        _2806 = _2797;\n    }\n    bool _2815;\n    if (!_2806)\n    {\n        _2815 = _2786.y < rect.y;\n    }\n    else\n    {\n        _2815 = _2806;\n    }\n    bool _2824;\n    if (!_2815)\n    {\n        _2824 = _2786.y > rect.w;\n    }\n    else\n    {\n        _2824 = _2815;\n    }\n    bool _2831;\n    if (!_2824)\n    {\n        _2831 = _2786.z > 1.0;\n    }\n    else\n    {\n        _2831 = _2824;\n    }\n    if (_2831)\n    {\n        return false;\n    }\n    float _2840;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _2840 = fa_shadows[26].x;\n    }\n    else\n    {\n        _2840 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_2786.z - ((_2840 * (1.0 + (0.5 * _2756))) / _2737), fa_shadows[ci * 1 + 20].x, _2737, ((fa_shadows[ci * 1 + 20].x * min(_2756, 3.0)) * 0.5) / _2737);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2486 = fa_shadow_depth(param, param_1);\n    float _2490;\n    if (conv.x < 0.5)\n    {\n        _2490 = _2486;\n    }\n    else\n    {\n        _2490 = (conv.y * conv.z) / (conv.z - (_2486 * (conv.z - conv.y)));\n    }\n    return _2490;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2390;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n    {\n        _2390 = fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _2390 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2390, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2536 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2542 = vec2(cos(_2536), sin(_2536));\n    vec2 dir = _2542;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2551;\n        if (k < 0.0)\n        {\n            _2551 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2551 = k;\n        }\n        float _2574 = clamp((_2551 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2592 = sqrt((float(i) + 0.5) * 0.0625) * _2574;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2592));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2606 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2606 < (zr - (_2592 * plane)))\n            {\n                sum += _2606;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2634 = sum / cnt;\n        float _2644;\n        if (k < 0.0)\n        {\n            _2644 = (-k) / max(_2634, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2644 = k;\n        }\n        fa_shadow_want = ((max(zr - _2634, 0.0) * unit) * _2644) / texel_m;\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2542;\n    }\n    float lit = 0.0;\n    int _2672 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2672; i_1++)\n    {\n        float _2691 = sqrt((float(i_1) + 0.5) / float(_2672)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2691));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2691 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2672);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _3523 = int(fa_shadows[25].x + 0.5);\n    if (_3523 < 1)\n    {\n        return 1.0;\n    }\n    bool _3532 = fa_shadows[29].y > 0.5;\n    float _3542 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _3545;\n    if (_3532)\n    {\n        _3545 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _3523 - 1;\n        _3545 = fa_shadow_split_at(param);\n    }\n    if (_3542 > _3545)\n    {\n        return 1.0;\n    }\n    int _3567 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_3532)\n    {\n        int param_1 = 15;\n        vec4 _3579 = fa_vsm_texel(param_1);\n        int _3584 = int(_3579.w + 0.5);\n        float _3599 = log2(max(((_3579.x * _3542) + _3579.y) * 1024.0, 9.9999999747524270787835121154785e-07)) + _3579.z;\n        int _3604 = clamp(int(floor(_3599)), 0, _3584);\n        own = _3604;\n        if (((fa_shadows[25].y > 0.0) && (_3599 > 0.0)) && (_3604 < _3584))\n        {\n            t = clamp((fract(_3599) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _3629 = (_3567 == 2) && (own < _3584);\n        wide = _3629;\n        int _3631;\n        if (_3629)\n        {\n            _3631 = min((own + 2), _3584);\n        }\n        else\n        {\n            _3631 = own;\n        }\n        m = _3631;\n        end = _3584 + 1;\n        tries = _3584 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _3647 = _3523 > 1;\n        bool _3654;\n        if (_3647)\n        {\n            _3654 = _3542 > fa_shadows[24].x;\n        }\n        else\n        {\n            _3654 = _3647;\n        }\n        if (_3654)\n        {\n            m = 1;\n        }\n        bool _3658 = _3523 > 2;\n        bool _3665;\n        if (_3658)\n        {\n            _3665 = _3542 > fa_shadows[24].y;\n        }\n        else\n        {\n            _3665 = _3658;\n        }\n        if (_3665)\n        {\n            m = 2;\n        }\n        bool _3669 = _3523 > 3;\n        bool _3676;\n        if (_3669)\n        {\n            _3676 = _3542 > fa_shadows[24].z;\n        }\n        else\n        {\n            _3676 = _3669;\n        }\n        if (_3676)\n        {\n            m = 3;\n        }\n        int _3680 = min(_3523, 4);\n        end = _3680;\n        tries = _3680;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _3832;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        if (_3532)\n        {\n            int param_2 = m;\n            vec3 param_3 = world;\n            vec3 param_4 = n;\n            vec3 param_5 = l;\n            bool _3719 = fa_vsm_page_at(param_2, param_3, param_4, param_5, param_6, param_7, param_8);\n            uv = param_6;\n            rect = param_7;\n            z = param_8;\n            has = _3719;\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _3735 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _3735;\n        }\n        float v = -1.0;\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _3567;\n            float param_25 = fa_shadows[25].w;\n            float _3769 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25);\n            v = _3769;\n        }\n        if (wide)\n        {\n            wide = false;\n            bool _3778 = (v >= 0.0) && (v < 1.0);\n            bool _3789;\n            if (_3778)\n            {\n                _3789 = (fa_shadow_want * exp2(float(m - own))) > 3.5;\n            }\n            else\n            {\n                _3789 = _3778;\n            }\n            if (!_3789)\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            m++;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_3532)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_26 = m - 1;\n                    _3832 = fa_shadow_split_at(param_26);\n                }\n                else\n                {\n                    _3832 = fa_shadows[28].w;\n                }\n                int param_27 = m;\n                float _3851 = fa_shadows[25].y * max(fa_shadow_split_at(param_27) - _3832, 9.9999997473787516355514526367188e-05);\n                int param_28 = m;\n                t = clamp((_3542 - (fa_shadow_split_at(param_28) - _3851)) / _3851, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_3532)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_3532)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _3900 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_3542 - (fa_shadows[24].x - _3900)) / _3900, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _3921;\n        if ((found + 1) < _3523)\n        {\n            _3921 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _3921 = 1.0;\n        }\n        s = mix(s, _3921, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    bool _4090 = fa_mesh_fs_params[25].y > 0.5;\n    bool _4096;\n    if (_4090)\n    {\n        _4096 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4096 = _4090;\n    }\n    if (_4096)\n    {\n        float _4110 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _4118 = vec4(fa_world_pos, 1.0);\n        float _4124 = dot(fa_mesh_fs_params[28], _4118);\n        if (_4124 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _4143 = vec2(dot(fa_mesh_fs_params[26], _4118), dot(fa_mesh_fs_params[27], _4118)) / vec2(_4124);\n            float _4148 = (_4143.x * 0.5) + 0.5;\n            float _4152;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _4152 = (_4143.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _4152 = 0.5 - (_4143.y * 0.5);\n            }\n            bool _4168 = _4148 >= 0.0;\n            bool _4174;\n            if (_4168)\n            {\n                _4174 = _4148 < 1.0;\n            }\n            else\n            {\n                _4174 = _4168;\n            }\n            bool _4180;\n            if (_4174)\n            {\n                _4180 = _4152 >= 0.0;\n            }\n            else\n            {\n                _4180 = _4174;\n            }\n            bool _4186;\n            if (_4180)\n            {\n                _4186 = _4152 < 1.0;\n            }\n            else\n            {\n                _4186 = _4180;\n            }\n            if (_4186)\n            {\n                vec4 _4211 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_4148, _4152) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _4214 = _4211.w > 0.5;\n                bool _4230;\n                if (_4214)\n                {\n                    _4230 = abs(_4110 - _4211.x) <= (((0.00200000009499490261077880859375 * _4110) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _4230 = _4214;\n                }\n                if (_4230)\n                {\n                    rt_hit = true;\n                    rt_vis = _4211.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _4237 = !rt_hit;\n    bool _4244;\n    if (!_4237)\n    {\n        _4244 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4244 = _4237;\n    }\n    if (_4244)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _4253 = fa_shadow_sun(param, param_1, param_2);\n        sun = _4253;\n    }\n    if (rt_hit)\n    {\n        float _4260;\n        if (fa_mesh_fs_params[25].z > 0.5)\n        {\n            _4260 = min(rt_vis, sun);\n        }\n        else\n        {\n            _4260 = rt_vis;\n        }\n        return _4260;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    vec4 _4283 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(p, ivec2(0), size - ivec2(1)), 0);\n    bool _4286 = _4283.w > 0.5;\n    bool _4296;\n    if (_4286)\n    {\n        _4296 = abs(d - _4283.x) <= tol;\n    }\n    else\n    {\n        _4296 = _4286;\n    }\n    if (_4296)\n    {\n        best = min(best, mod(floor(_4283.z / div), 256.0) * 0.0039215688593685626983642578125);\n    }\n    return best;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3203 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3210;\n    if (!_3203)\n    {\n        _3210 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3210 = _3203;\n    }\n    if (_3210)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3223 = fa_light_texel(param);\n    float _3224 = _3223.x;\n    if (_3224 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3233 = int(_3224 + 0.5);\n    int param_1 = _3233;\n    vec4 _3237 = fa_light_texel(param_1);\n    int param_2 = _3233 + 1;\n    vec4 _3242 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3245 = _3237.y;\n    if (_3245 > 0.0)\n    {\n        float _3262 = 1.0 - smoothstep(0.75 * _3245, _3245, length(world - fa_shadows[27].xyz));\n        fade = _3262;\n        if (_3262 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    int face = 0;\n    if (_3237.x > 1.5)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    int _3286 = (_3233 + 2) + (face * 6);\n    int param_4 = _3286;\n    int param_5 = _3286 + 1;\n    int param_6 = _3286 + 3;\n    vec4 _3300 = fa_light_texel(param_6);\n    int param_7 = _3286 + 4;\n    vec4 _3305 = fa_light_texel(param_7);\n    int param_8 = _3286 + 5;\n    vec4 _3310 = fa_light_texel(param_8);\n    float _3322 = _3310.x * max(dot(_3300, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n    float _3327 = clamp(dot(n, l), 0.0, 1.0);\n    float _3350 = clamp(dot(n, _3300.xyz), -1.0, 1.0);\n    float _3369 = min(sqrt(1.0 - (_3350 * _3350)) / max(abs(dot(n, world - lpos)) / max(dot(_3300, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n    float _3372 = _3242.y;\n    float _3374;\n    if (_3372 > 0.0)\n    {\n        _3374 = _3372;\n    }\n    else\n    {\n        _3374 = 1.5 * _3322;\n    }\n    vec4 _3394 = vec4(world + (n * (_3374 * sqrt(1.0 - (_3327 * _3327)))), 1.0);\n    float _3398 = dot(_3300, _3394);\n    float _3401 = _3310.y;\n    if (_3398 < _3401)\n    {\n        return 1.0;\n    }\n    vec2 _3416 = vec2(dot(fa_light_texel(param_4), _3394), dot(fa_light_texel(param_5), _3394)) / vec2(_3398);\n    float _3418 = _3416.x;\n    bool _3421 = _3418 < _3305.x;\n    bool _3430;\n    if (!_3421)\n    {\n        _3430 = _3418 > _3305.z;\n    }\n    else\n    {\n        _3430 = _3421;\n    }\n    bool _3439;\n    if (!_3430)\n    {\n        _3439 = _3416.y < _3305.y;\n    }\n    else\n    {\n        _3439 = _3430;\n    }\n    bool _3448;\n    if (!_3439)\n    {\n        _3448 = _3416.y > _3305.w;\n    }\n    else\n    {\n        _3448 = _3439;\n    }\n    if (_3448)\n    {\n        return 1.0;\n    }\n    float _3454 = _3242.x;\n    float _3456;\n    if (_3454 > 0.0)\n    {\n        _3456 = _3454;\n    }\n    else\n    {\n        _3456 = 1.5 * _3322;\n    }\n    vec2 param_9 = _3416;\n    vec4 param_10 = _3305;\n    float param_11 = _3398 - (_3456 * (1.0 + (0.5 * _3369)));\n    float param_12 = _3322;\n    float param_13 = 1.0;\n    float param_14 = _3310.z * 0.25;\n    float param_15 = (_3322 * min(_3369, 3.0)) * 0.5;\n    vec3 param_16 = vec3(1.0, _3401, _3310.z);\n    int param_17 = int(_3237.z + 0.5);\n    float param_18 = _3237.w;\n    float _3507 = fa_shadow_filter(param_9, param_10, param_11, param_12, param_13, param_14, param_15, param_16, param_17, param_18);\n    return mix(1.0, _3507, fade);\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    bool _4316 = fa_mesh_fs_params[25].w > 0.5;\n    bool _4322;\n    if (_4316)\n    {\n        _4322 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _4322 = _4316;\n    }\n    bool _4328;\n    if (_4322)\n    {\n        _4328 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _4328 = _4322;\n    }\n    if (_4328)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _4340 = fa_light_texel(param);\n        float _4341 = _4340.z;\n        if (_4341 > 0.5)\n        {\n            traced = true;\n            float _4354 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _4360 = ((0.00200000009499490261077880859375 * _4354) + 0.00999999977648258209228515625) + fa_rt_slope;\n            vec4 _4366 = vec4(world, 1.0);\n            float _4371 = dot(fa_mesh_fs_params[28], _4366);\n            if (_4371 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _4388 = vec2(dot(fa_mesh_fs_params[26], _4366), dot(fa_mesh_fs_params[27], _4366)) / vec2(_4371);\n                float _4393 = (_4388.x * 0.5) + 0.5;\n                float _4397;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _4397 = (_4388.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _4397 = 0.5 - (_4388.y * 0.5);\n                }\n                bool _4413 = _4393 >= 0.0;\n                bool _4419;\n                if (_4413)\n                {\n                    _4419 = _4393 < 1.0;\n                }\n                else\n                {\n                    _4419 = _4413;\n                }\n                bool _4425;\n                if (_4419)\n                {\n                    _4425 = _4397 >= 0.0;\n                }\n                else\n                {\n                    _4425 = _4419;\n                }\n                bool _4431;\n                if (_4425)\n                {\n                    _4431 = _4397 < 1.0;\n                }\n                else\n                {\n                    _4431 = _4425;\n                }\n                if (_4431)\n                {\n                    ivec2 _4438 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _4449 = clamp(ivec2(vec2(_4393, _4397) * fa_mesh_fs_params[24].zw), ivec2(0), _4438 - ivec2(1));\n                    float _4453;\n                    if (_4341 < 1.5)\n                    {\n                        _4453 = 1.0;\n                    }\n                    else\n                    {\n                        _4453 = (_4341 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _4468 = texelFetch(fa_screen_tex_fa_shadow_smp, _4449, 0);\n                    bool _4471 = _4468.w > 0.5;\n                    bool _4481;\n                    if (_4471)\n                    {\n                        _4481 = abs(_4354 - _4468.x) <= _4360;\n                    }\n                    else\n                    {\n                        _4481 = _4471;\n                    }\n                    if (_4481)\n                    {\n                        best = mod(floor(_4468.z / _4453), 256.0) * 0.0039215688593685626983642578125;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _4449 + ivec2(-1);\n                        ivec2 param_2 = _4438;\n                        float param_3 = _4354;\n                        float param_4 = _4360;\n                        float param_5 = _4453;\n                        float param_6 = best;\n                        float _4506 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _4506;\n                        ivec2 param_7 = _4449 + ivec2(0, -1);\n                        ivec2 param_8 = _4438;\n                        float param_9 = _4354;\n                        float param_10 = _4360;\n                        float param_11 = _4453;\n                        float param_12 = _4506;\n                        float _4521 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _4521;\n                        ivec2 param_13 = _4449 + ivec2(1, -1);\n                        ivec2 param_14 = _4438;\n                        float param_15 = _4354;\n                        float param_16 = _4360;\n                        float param_17 = _4453;\n                        float param_18 = _4521;\n                        float _4536 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _4536;\n                        ivec2 param_19 = _4449 + ivec2(-1, 0);\n                        ivec2 param_20 = _4438;\n                        float param_21 = _4354;\n                        float param_22 = _4360;\n                        float param_23 = _4453;\n                        float param_24 = _4536;\n                        float _4551 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _4551;\n                        ivec2 param_25 = _4449 + ivec2(1, 0);\n                        ivec2 param_26 = _4438;\n                        float param_27 = _4354;\n                        float param_28 = _4360;\n                        float param_29 = _4453;\n                        float param_30 = _4551;\n                        float _4566 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _4566;\n                        ivec2 param_31 = _4449 + ivec2(-1, 1);\n                        ivec2 param_32 = _4438;\n                        float param_33 = _4354;\n                        float param_34 = _4360;\n                        float param_35 = _4453;\n                        float param_36 = _4566;\n                        float _4581 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _4581;\n                        ivec2 param_37 = _4449 + ivec2(0, 1);\n                        ivec2 param_38 = _4438;\n                        float param_39 = _4354;\n                        float param_40 = _4360;\n                        float param_41 = _4453;\n                        float param_42 = _4581;\n                        float _4596 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _4596;\n                        ivec2 param_43 = _4449 + ivec2(1);\n                        ivec2 param_44 = _4438;\n                        float param_45 = _4354;\n                        float param_46 = _4360;\n                        float param_47 = _4453;\n                        float param_48 = _4596;\n                        float _4611 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _4611;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _4614 = !traced;\n    bool _4621;\n    if (!_4614)\n    {\n        _4621 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _4621 = _4614;\n    }\n    if (_4621)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _4634 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _4634;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _6768 = fa_mesh_fs_params[24].x < 0.5;\n    bool _6775;\n    if (!_6768)\n    {\n        _6775 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _6775 = _6768;\n    }\n    if (_6775)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _6788 = fa_light_texel(param);\n    float _6789 = _6788.y;\n    float len = _6789;\n    if (_6789 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _6799 = fa_mesh_fs_params[65].x > 0.0;\n    bool _6807;\n    if (_6799)\n    {\n        _6807 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _6807 = _6799;\n    }\n    vec4 _6808;\n    if (_6807)\n    {\n        _6808 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _6808 = fa_mesh_fs_params[0];\n    }\n    float _6819 = length(world - _6808.xyz);\n    float _6828 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _6819);\n    if (_6828 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _6834 = len;\n    float _6837 = min(_6834, 0.89999997615814208984375 * dist);\n    len = _6837;\n    float _6842 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _6819);\n    float _6847 = _6842 + (0.5 * _6837);\n    vec3 _6853 = world + (gn * _6842);\n    float _6855 = fa_shadow_noise();\n    float occ = 0.0;\n    float _6916;\n    for (int k = 0; k < 12; k++)\n    {\n        float _6870 = (float(k) + _6855) * 0.083333335816860198974609375;\n        vec3 _6878 = _6853 + (l * (_6870 * len));\n        vec4 _6884 = vec4(_6878, 1.0);\n        float _6889 = dot(fa_mesh_fs_params[28], _6884);\n        if (_6889 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _6907 = vec2(dot(fa_mesh_fs_params[26], _6884), dot(fa_mesh_fs_params[27], _6884)) / vec2(_6889);\n        float _6911 = _6907.x * 0.5;\n        float _6912 = _6911 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _6916 = (_6907.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _6916 = 0.5 - (_6907.y * 0.5);\n        }\n        bool _6932 = _6912 < 0.0;\n        bool _6939;\n        if (!_6932)\n        {\n            _6939 = _6912 >= 1.0;\n        }\n        else\n        {\n            _6939 = _6932;\n        }\n        bool _6946;\n        if (!_6939)\n        {\n            _6946 = _6916 < 0.0;\n        }\n        else\n        {\n            _6946 = _6939;\n        }\n        bool _6953;\n        if (!_6946)\n        {\n            _6953 = _6916 >= 1.0;\n        }\n        else\n        {\n            _6953 = _6946;\n        }\n        if (_6953)\n        {\n            break;\n        }\n        vec4 _6977 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_6912, _6916) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_6977.w < 0.5)\n        {\n            continue;\n        }\n        float _6995 = (dot(fa_mesh_fs_params[29].xyz, _6878) + fa_mesh_fs_params[29].w) - _6977.x;\n        if ((_6995 > _6842) && (_6995 < _6847))\n        {\n            occ = max(occ, (1.0 - (_6870 * _6870)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_6912, 0.5 - _6911), min(_6916, 1.0 - _6916))));\n        }\n    }\n    return 1.0 - (occ * _6828);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    float _7654 = fa_baked_keep(param);\n    if (_7654 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _7680 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _12135 = _7680.color;\n    float _12136 = _7680.attenuation;\n    float _12137 = _7680.shadow;\n    bool _7683 = _7680.type == 0;\n    if (_7683 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _7680.direction;\n        float _7694 = fa_shadow_factor(param_5, param_6);\n        _12137 = _7694;\n        _12135 *= _7694;\n    }\n    else\n    {\n        bool _7705 = _7680.type != 0;\n        bool _7711;\n        if (_7705)\n        {\n            _7711 = _12136 > 0.0;\n        }\n        else\n        {\n            _7711 = _7705;\n        }\n        if (_7711)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _7680.direction;\n            float _7730 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _12137 = _7730;\n            _12135 *= _7730;\n        }\n    }\n    bool _7740 = fa_mesh_fs_params[24].x > 0.5;\n    bool _7746;\n    if (_7740)\n    {\n        _7746 = _12136 > 0.0;\n    }\n    else\n    {\n        _7746 = _7740;\n    }\n    if (_7746)\n    {\n        float _7753;\n        if (_7683)\n        {\n            _7753 = 1000000000.0;\n        }\n        else\n        {\n            _7753 = _7680._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _7680.direction;\n        float param_18 = _7753;\n        float _7771 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _12137 *= _7771;\n        _12135 *= _7771;\n    }\n    float _7784 = _12136;\n    float _7785 = _7784 * _7654;\n    _12136 = _7785;\n    vec3 _7789 = _12135;\n    vec3 _7790 = _7789 * _7654;\n    _12135 = _7790;\n    return LightSample(_7680.direction, _7790, _7785, _12137, _7680._distance, _7680.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _7861 = v - (n * dot(v, n));\n    vec3 t = _7861;\n    float _7865 = dot(_7861, _7861);\n    float l2 = _7865;\n    if (_7865 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _7875;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _7875 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _7875 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _7875;\n        l2 = dot(_7875, _7875);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _8262;\n    if ((j == 0) || (j == 7))\n    {\n        _8262 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8272;\n        if ((j == 3) || (j == 4))\n        {\n            _8272 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8272 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8262 = _8272;\n    }\n    float _8293;\n    if ((j == 1) || (j == 2))\n    {\n        _8293 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _8302;\n        if ((j == 5) || (j == 6))\n        {\n            _8302 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _8302 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _8293 = _8302;\n    }\n    return (pc + (ex * _8262)) + (ey * _8293);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _7910 = dot(a, a);\n    float _7914 = dot(b, b);\n    if ((_7910 < 1.0000000195414813782625560981111e-24) || (_7914 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _7928 = a * inversesqrt(_7910);\n    vec3 _7933 = b * inversesqrt(_7914);\n    float _7937 = dot(_7928, _7933);\n    float _7940 = abs(_7937);\n    float g = (((((((((((0.0416471660137176513671875 * _7940) - 0.1924748718738555908203125) * _7940) + 0.4179156124591827392578125) * _7940) - 0.616057217121124267578125) * _7940) + 0.777722418308258056640625) * _7940) - 0.999542415142059326171875) * _7940) + 1.570791721343994140625;\n    if (_7937 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_7937 * _7937), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_7928, _7933) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _7997 = a.z > 0.0;\n    bool _8001 = b.z > 0.0;\n    if (_7997 && _8001)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_7997 != _8001)\n        {\n            vec3 _8036 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _8036.z = 0.0;\n            if (_7997)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _8036;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _8036;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _8036;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _8036;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _8085 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _8111 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _8137 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _8163 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _8085;\n    vec3 param_1 = _8111;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _8111;\n    vec3 param_7 = _8137;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _8137;\n    vec3 param_13 = _8163;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _8163;\n    vec3 param_19 = _8085;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _8331 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _8349;\n    for (int k = 0; k < (2 * _8331); k++)\n    {\n        bool _8346 = k >= _8331;\n        if (_8346)\n        {\n            _8349 = k - _8331;\n        }\n        else\n        {\n            _8349 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_8331 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _8395 = 2 * _8349;\n            int param_4 = _8395 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _8395 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _8395 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _8432 = bvec4(_8346);\n        vec4 param_16 = vec4(_8432.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _8432.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _8432.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _8432.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _8443 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_8346)\n        {\n            vec2 _12426 = sum;\n            _12426.y = _12426.y + _8443;\n            sum = _12426;\n        }\n        else\n        {\n            vec2 _12429 = sum;\n            _12429.x = _12429.x + _8443;\n            sum = _12429;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _8467 = fa_light_base(param);\n    int param_1 = _8467;\n    int param_2 = _8467 + 1;\n    int param_3 = _8467 + 2;\n    int param_4 = _8467 + 4;\n    vec4 _8489 = fa_light_texel(param_4);\n    int param_5 = _8467 + 5;\n    vec4 _8494 = fa_light_texel(param_5);\n    int param_6 = _8467 + 6;\n    vec4 _8499 = fa_light_texel(param_6);\n    float _8500 = _8499.w;\n    vec3 _8505 = fa_light_texel(param_1).xyz - world_pos;\n    bool _8507 = _8500 < 1.5;\n    bool _8514;\n    if (_8507)\n    {\n        _8514 = dot(normalize(fa_light_texel(param_3).xyz), _8505) >= 0.0;\n    }\n    else\n    {\n        _8514 = _8507;\n    }\n    if (_8514)\n    {\n        return vec3(0.0);\n    }\n    bool _8523 = (_8500 > 0.5) && _8507;\n    float _8527 = _8523 ? 1.0539000034332275390625 : 1.0;\n    vec3 _8530 = _8489.xyz;\n    float _8532 = _8489.w;\n    vec3 _8538 = _8494.xyz;\n    float _8540 = _8494.w;\n    vec3 up = _8538 * (_8540 * _8527);\n    float _8546;\n    if (_8523)\n    {\n        _8546 = (3.1415927410125732421875 * _8532) * _8532;\n    }\n    else\n    {\n        _8546 = (4.0 * _8532) * _8540;\n    }\n    if (_8500 > 1.5)\n    {\n        vec3 _8572 = cross(_8530, -_8505);\n        vec3 perp = _8572;\n        float _8576 = dot(_8572, _8572);\n        vec3 _8579;\n        if (_8576 > 1.0000000133514319600180897396058e-10)\n        {\n            _8579 = perp * inversesqrt(_8576);\n        }\n        else\n        {\n            _8579 = _8538;\n        }\n        perp = _8579;\n        up = _8579 * _8540;\n    }\n    float _8600 = max(_8546, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _8610 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _8610;\n    vec3 param_10 = n;\n    vec3 param_11 = _8505;\n    vec3 param_12 = _8610;\n    vec3 param_13 = n;\n    vec3 param_14 = _8530 * (_8532 * _8527);\n    vec3 param_15 = _8610;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _8641 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _8641;\n    vec2 param_21 = _8641 + vec2(64.0, 0.0);\n    vec4 _8651 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _8500;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _8663 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _8663.x) + (((f0 * _8651.x) + ((vec3(f90) - f0) * _8651.y)) * _8663.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_8505, _8505)) + _8600) / _8600) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _6379 = 1.0 / alpha;\n    return ((2.0 + _6379) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _6379)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _6414 = max(dot(L.nc, l), 0.0);\n    float _6420 = max(dot(L.nc, h), 0.0);\n    float _6429 = ((_6420 * _6420) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _6429) * _6429)) * (0.5 / max(mix((2.0 * _6414) * L.coat_ndv, _6414 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _6414)) * _6414;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _8700;\n    if (L.sheen_on)\n    {\n        _8700 = L.sheen_scale;\n    }\n    else\n    {\n        _8700 = 1.0;\n    }\n    vec3 result = base * (L.keep * _8700);\n    vec3 _8713 = normalize(l + v);\n    int param = li;\n    vec3 _8724 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _8733 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _8713), 0.0);\n        float param_3 = _8733;\n        float param_4 = ndv;\n        result += ((L.sheen * _8724) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _8733)) * _8733) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _8713;\n        float param_8 = max(dot(v, _8713), 0.0);\n        result += (_8724 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _6282 = tdh / at;\n    float _6286 = bdh / ab;\n    float _6298 = ((_6282 * _6282) + (_6286 * _6286)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _6298) * _6298);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _6482 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _6486 = max(_6482 * 0.25, 1.0);\n    float _6508 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _6512 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _6508) * pow(sqrt(max(1.0 - (_6508 * _6508), 0.0)), _6482)) * (_6482 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _6512) * pow(sqrt(max(1.0 - (_6512 * _6512), 0.0)), _6486)) * (_6486 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _6559 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _6572 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _6638 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _6638) * _6638);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_6572 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6559);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _6572;\n        float param_17 = a2;\n        base = diffuse_color + mix((_6572 * ((d_ggx * vis) * 3.1415927410125732421875)) * _6559, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _6559));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _5546 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _5549 = _5546.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_5549 * _5549, exp2((-9.27999973297119140625) * ndv)) * _5549) + _5546.y)) + _5546.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _4979 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _4986 = dot(by.xyz, fa_world_pos) + by.w;\n    float _4993 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _4999 = dot(bx.xyz, d);\n    float _5003 = dot(by.xyz, d);\n    float _5007 = dot(bz.xyz, d);\n    float _5013;\n    if (_4999 > 9.9999999747524270787835121154785e-07)\n    {\n        _5013 = (1.0 - _4979) / _4999;\n    }\n    else\n    {\n        float _5027;\n        if (_4999 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5027 = ((-1.0) - _4979) / _4999;\n        }\n        else\n        {\n            _5027 = 1000000015047466219876688855040.0;\n        }\n        _5013 = _5027;\n    }\n    float tx = _5013;\n    float _5044;\n    if (_5003 > 9.9999999747524270787835121154785e-07)\n    {\n        _5044 = (1.0 - _4986) / _5003;\n    }\n    else\n    {\n        float _5057;\n        if (_5003 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5057 = ((-1.0) - _4986) / _5003;\n        }\n        else\n        {\n            _5057 = 1000000015047466219876688855040.0;\n        }\n        _5044 = _5057;\n    }\n    float ty = _5044;\n    float _5073;\n    if (_5007 > 9.9999999747524270787835121154785e-07)\n    {\n        _5073 = (1.0 - _4993) / _5007;\n    }\n    else\n    {\n        float _5086;\n        if (_5007 < (-9.9999999747524270787835121154785e-07))\n        {\n            _5086 = ((-1.0) - _4993) / _5007;\n        }\n        else\n        {\n            _5086 = 1000000015047466219876688855040.0;\n        }\n        _5073 = _5086;\n    }\n    float _5098 = tx;\n    float _5101 = (_5098 > 0.0) ? _5098 : 1000000015047466219876688855040.0;\n    tx = _5101;\n    float _5102 = ty;\n    float _5105 = (_5102 > 0.0) ? _5102 : 1000000015047466219876688855040.0;\n    ty = _5105;\n    float _5115 = min(_5101, min(_5105, (_5073 > 0.0) ? _5073 : 1000000015047466219876688855040.0));\n    if (_5115 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _5131 = (fa_world_pos + (d * _5115)) - posw.xyz;\n    vec3 _5136;\n    if (dot(_5131, _5131) > 1.0000000133514319600180897396058e-10)\n    {\n        _5136 = normalize(_5131);\n    }\n    else\n    {\n        _5136 = d;\n    }\n    return _5136;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _4812;\n    if (lv == 0)\n    {\n        _4812 = 0.0;\n    }\n    else\n    {\n        _4812 = res + 2.0;\n    }\n    float _4822;\n    if (lv == 0)\n    {\n        _4822 = 0.0;\n    }\n    else\n    {\n        _4822 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_4812, _4822)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _4868;\n    if (res > 64.5)\n    {\n        _4868 = 5.0;\n    }\n    else\n    {\n        _4868 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _4883 = clamp(rough, 0.0, 1.0) * (_4868 - 1.0);\n    int _4890 = int(min(floor(_4883), _4868 - 2.0));\n    float _4895 = _4883 - float(_4890);\n    vec3 param = d;\n    vec2 _4899 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _4890;\n    vec2 param_4 = _4899;\n    vec3 _4909 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_4895 < 0.00200000009499490261077880859375)\n    {\n        return _4909;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _4890 + 1;\n    vec2 param_8 = _4899;\n    return mix(_4909, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_4895));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _5162 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _5166 = _5162 > 0.0005000000237487256526947021484375;\n    bool _5173;\n    if (_5166)\n    {\n        _5173 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _5173 = _5166;\n    }\n    if (_5173)\n    {\n        float _5179 = rough * rough;\n        float _5208 = 0.60000002384185791015625 * _5179;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _5179)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _5208, 0.0500000007450580596923828125 + _5208, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_5179 * 0.60000002384185791015625)) * _5162;\n    }\n    vec4 _5272;\n    vec4 _5293;\n    vec4 _5307;\n    vec4 _5321;\n    vec4 _5335;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _5162;\n        bool _5262;\n        if (_5166)\n        {\n            _5262 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _5262 = _5166;\n        }\n        bool run = _5262;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _5272 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _5272 = fa_mesh_fs_params[47];\n            }\n            origin = _5272.xy;\n            res = _5272.z;\n            wgt = _5272.w;\n            run = _5272.w > 0.0;\n            if (t == 1)\n            {\n                _5293 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _5293 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _5307 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _5307 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _5321 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _5321 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _5335 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _5335 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _5293;\n                vec4 param_2 = _5307;\n                vec4 param_3 = _5321;\n                vec4 param_4 = _5335;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _6102 = cross(cross(L.ht, v), L.ht);\n        if (dot(_6102, _6102) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_6102), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _6130;\n            if (L.aniso >= 0.0)\n            {\n                _6130 = L.b;\n            }\n            else\n            {\n                _6130 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_6130, v), _6130), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _6161 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _6161.x) + (vec3(L.f90) * _6161.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _6231 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _6231.x) + _6231.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _7098 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _7102 = fa_xm_origin(param_1);\n    vec2 _7108 = (uv * _7098) - vec2(0.5);\n    vec2 _7111 = fract(_7108);\n    vec2 _7114 = floor(_7108);\n    vec2 param_2 = _7098;\n    vec2 param_3 = _7102;\n    vec2 param_4 = _7114;\n    vec2 param_5 = _7098;\n    vec2 param_6 = _7102;\n    vec2 param_7 = _7114 + vec2(1.0, 0.0);\n    vec2 param_8 = _7098;\n    vec2 param_9 = _7102;\n    vec2 param_10 = _7114 + vec2(0.0, 1.0);\n    vec2 param_11 = _7098;\n    vec2 param_12 = _7102;\n    vec2 param_13 = _7114 + vec2(1.0);\n    vec3 _7156 = vec3(_7111.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _7156), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _7156), vec3(_7111.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _7175 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _7179 = clamp(lod, 0.0, _7175);\n    int _7183 = int(floor(_7179));\n    int param = _7183;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _7193 = float(_7183);\n    float _7194 = _7179 - _7193;\n    bool _7196 = _7194 > 0.001000000047497451305389404296875;\n    bool _7203;\n    if (_7196)\n    {\n        _7203 = _7193 < _7175;\n    }\n    else\n    {\n        _7203 = _7196;\n    }\n    if (_7203)\n    {\n        int param_2 = _7183 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_7194));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7229 = fa_env_brdf(param, param_1);\n    vec3 _7253 = ((vec3(1.0) - clamp((f0 * _7229.x) + (vec3(f90) * _7229.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _7253;\n    float _7259 = max(s.thickness, 0.0);\n    bool _7264 = _7259 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _7264)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _7259);\n    }\n    bool _7289 = fa_mesh_fs_params[30].w > 1.5;\n    bool _7295;\n    if (_7289)\n    {\n        _7295 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _7295 = _7289;\n    }\n    bool _7302;\n    if (!_7295)\n    {\n        _7302 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _7302 = _7295;\n    }\n    if (_7302)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _7317 = vec4(fa_world_pos, 1.0);\n    float _7322 = dot(fa_mesh_fs_params[28], _7317);\n    vec2 uv0 = vec2(0.5);\n    if (_7322 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _7340 = vec2(dot(fa_mesh_fs_params[26], _7317), dot(fa_mesh_fs_params[27], _7317)) / vec2(_7322);\n        float _7348;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _7348 = (_7340.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _7348 = 0.5 - (_7340.y * 0.5);\n        }\n        uv0 = vec2((_7340.x * 0.5) + 0.5, _7348);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _7369 = fa_xm_size(param_2);\n        vec2 _7377 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _7369);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_7377), 0).w > 0.5)\n        {\n            int _7397 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _7420 = abs(dx) > _7397;\n                    bool _7428;\n                    if (!_7420)\n                    {\n                        _7428 = abs(dy) > _7397;\n                    }\n                    else\n                    {\n                        _7428 = _7420;\n                    }\n                    if (_7428)\n                    {\n                        continue;\n                    }\n                    vec4 _7449 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_7377 + vec2(float(dx), float(dy)), vec2(0.0), _7369 - vec2(1.0))), 0);\n                    if (_7449.w > 0.5)\n                    {\n                        acc += _7449.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _7253 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_7264)\n    {\n        vec4 _7497 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _7259), 1.0);\n        float _7502 = dot(fa_mesh_fs_params[28], _7497);\n        uv = vec2(0.5);\n        if (_7502 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _7519 = vec2(dot(fa_mesh_fs_params[26], _7497), dot(fa_mesh_fs_params[27], _7497)) / vec2(_7502);\n            float _7527;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _7527 = (_7519.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _7527 = 0.5 - (_7519.y * 0.5);\n            }\n            uv = vec2((_7519.x * 0.5) + 0.5, _7527);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if (fa_shadows[29].y > 0.5)\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _3962 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _3965;\n            if (_3962 == 0)\n            {\n                _3965 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _3973;\n                if (_3962 == 1)\n                {\n                    _3973 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _3981;\n                    if (_3962 == 2)\n                    {\n                        _3981 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _3989;\n                        if (_3962 == 3)\n                        {\n                            _3989 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _3999 = bvec3(_3962 == 4);\n                            _3989 = vec3(_3999.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _3999.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _3999.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _3981 = _3989;\n                    }\n                    _3973 = _3981;\n                }\n                _3965 = _3973;\n            }\n            paint = mix(_3965, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _4021 = int(fa_shadows[25].x + 0.5);\n    float _4031 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint_1 = vec3(0.3499999940395355224609375);\n    bool _4034 = _4021 > 0;\n    bool _4043;\n    if (_4034)\n    {\n        int param = _4021 - 1;\n        _4043 = _4031 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _4043 = _4034;\n    }\n    if (_4043)\n    {\n        tint_1 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _4047 = _4021 > 1;\n        bool _4054;\n        if (_4047)\n        {\n            _4054 = _4031 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4054 = _4047;\n        }\n        if (_4054)\n        {\n            tint_1 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _4058 = _4021 > 2;\n        bool _4065;\n        if (_4058)\n        {\n            _4065 = _4031 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4065 = _4058;\n        }\n        if (_4065)\n        {\n            tint_1 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _4069 = _4021 > 3;\n        bool _4076;\n        if (_4069)\n        {\n            _4076 = _4031 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4076 = _4069;\n        }\n        if (_4076)\n        {\n            tint_1 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint_1, vec3(0.550000011920928955078125));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _8885 = ivec2(frag) & ivec2(3);\n    int _8888 = _8885.x;\n    int _8891 = _8885.y;\n    int _8892 = _8891 & 1;\n    int _8905 = _8891 >> 1;\n    return (float((4 * ((2 * ((_8888 & 1) ^ _8892)) + _8892)) + ((2 * ((_8888 >> 1) ^ _8905)) + _8905)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _8928 = fa_mesh_fs_params[54].z > 0.5;\n    if (_8928)\n    {\n        vec3 param = c;\n        vec3 _8933 = fa_linear_to_srgb(param);\n        c = _8933;\n    }\n    float _8938 = exp2(fa_mesh_fs_params[54].x) - 1.0;\n    float _8943;\n    if (fa_mesh_fs_params[54].y > 0.5)\n    {\n        float _8953;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[65].x)\n        {\n            _8953 = fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _8953 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_8953, 0.0);\n        _8943 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _8943 = 0.5;\n    }\n    c = floor((c * _8938) + vec3(_8943)) / vec3(_8938);\n    if (_8928)\n    {\n        vec3 param_2 = c;\n        vec3 _8983 = fa_srgb_to_linear(param_2);\n        c = _8983;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _11656 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _11656 = -_11656;\n    }\n    vec2 param = fa_uv;\n    vec2 _10798 = fa_retro_uv(param);\n    bool _10805 = fa_mesh_fs_params[65].x > 0.0;\n    bool _10813;\n    if (_10805)\n    {\n        _10813 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n    }\n    else\n    {\n        _10813 = _10805;\n    }\n    vec4 _10814;\n    if (_10813)\n    {\n        _10814 = fa_mesh_fs_params[64];\n    }\n    else\n    {\n        _10814 = fa_mesh_fs_params[0];\n    }\n    vec3 _10826 = normalize(_10814.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _11656, fa_world_tangent, _10798, fa_vertex_color, _10826, gl_FrontFacing);\n    Surface _10834 = fa_standard_surface(param_2);\n    vec3 _11687 = _10834.albedo;\n    float _11688 = _10834.alpha;\n    vec3 _11689 = _10834.normal;\n    float _11690 = _10834.metallic;\n    float _11691 = _10834.roughness;\n    float _11692 = _10834.occlusion;\n    vec3 _11693 = _10834.emission;\n    float _11694 = _10834.clearcoat;\n    float _11695 = _10834.clearcoat_roughness;\n    vec3 _11696 = _10834.sheen_color;\n    float _11697 = _10834.sheen_roughness;\n    float _11698 = _10834.anisotropy;\n    float _11699 = _10834.anisotropy_rotation;\n    float _11700 = _10834.specular;\n    float _11701 = _10834.ior;\n    vec3 _11702 = _10834.specular_color;\n    float _11703 = _10834.transmission;\n    float _11704 = _10834.thickness;\n    vec3 _11705 = _10834.attenuation_color;\n    float _11706 = _10834.attenuation_distance;\n    float _11707 = _10834.hair;\n    float _11708 = _10834.hair_shift;\n    float _11709 = _10834.hair_secondary_shift;\n    vec3 _11710 = _10834.hair_secondary_color;\n    float _11711 = _10834.hair_wrap;\n    vec2 _11712 = _10834.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _11656, fa_world_tangent, _10798, fa_vertex_color, _10826, gl_FrontFacing);\n    Surface param_4 = _10834;\n    surface(param_3, param_4);\n    _11687 = param_4.albedo;\n    _11688 = param_4.alpha;\n    _11689 = param_4.normal;\n    _11690 = param_4.metallic;\n    _11691 = param_4.roughness;\n    _11692 = param_4.occlusion;\n    _11693 = param_4.emission;\n    _11694 = param_4.clearcoat;\n    _11695 = param_4.clearcoat_roughness;\n    _11696 = param_4.sheen_color;\n    _11697 = param_4.sheen_roughness;\n    _11698 = param_4.anisotropy;\n    _11699 = param_4.anisotropy_rotation;\n    _11700 = param_4.specular;\n    _11701 = param_4.ior;\n    _11702 = param_4.specular_color;\n    _11703 = param_4.transmission;\n    _11704 = param_4.thickness;\n    _11705 = param_4.attenuation_color;\n    _11706 = param_4.attenuation_distance;\n    _11707 = param_4.hair;\n    _11708 = param_4.hair_shift;\n    _11709 = param_4.hair_secondary_shift;\n    _11710 = param_4.hair_secondary_color;\n    _11711 = param_4.hair_wrap;\n    _11712 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _11656;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _11687 = param_7;\n    _11689 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697, _11698, _11699, _11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712);\n        vec3 param_10 = _11656;\n        fa_apply_weather(param_9, param_10);\n        _11687 = param_9.albedo;\n        _11688 = param_9.alpha;\n        _11689 = param_9.normal;\n        _11690 = param_9.metallic;\n        _11691 = param_9.roughness;\n        _11692 = param_9.occlusion;\n        _11693 = param_9.emission;\n        _11694 = param_9.clearcoat;\n        _11695 = param_9.clearcoat_roughness;\n        _11696 = param_9.sheen_color;\n        _11697 = param_9.sheen_roughness;\n        _11698 = param_9.anisotropy;\n        _11699 = param_9.anisotropy_rotation;\n        _11700 = param_9.specular;\n        _11701 = param_9.ior;\n        _11702 = param_9.specular_color;\n        _11703 = param_9.transmission;\n        _11704 = param_9.thickness;\n        _11705 = param_9.attenuation_color;\n        _11706 = param_9.attenuation_distance;\n        _11707 = param_9.hair;\n        _11708 = param_9.hair_shift;\n        _11709 = param_9.hair_secondary_shift;\n        _11710 = param_9.hair_secondary_color;\n        _11711 = param_9.hair_wrap;\n        _11712 = param_9.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _11687;\n    }\n    else\n    {\n        vec3 _10886 = normalize(_11689);\n        float _10893 = clamp(_11690, 0.0, 1.0);\n        float _10897 = clamp(_11691, 0.0500000007450580596923828125, 1.0);\n        float _10901 = _10897 * _10897;\n        float _10905 = _10901 * _10901;\n        float _10910 = max(dot(_10886, _10826), 9.9999997473787516355514526367188e-05);\n        float _10916 = 1.0 - _10893;\n        float _10917 = clamp(_11703, 0.0, 1.0) * _10916;\n        vec3 _10926 = (_11687 * _10916) * (1.0 - _10917);\n        vec3 _10933 = mix(vec3(0.039999999105930328369140625), _11687, vec3(_10893));\n        vec3 f0 = _10933;\n        SurfaceInput param_11 = SurfaceInput(fa_world_pos, _11656, fa_world_tangent, _10798, fa_vertex_color, _10826, gl_FrontFacing);\n        Surface param_12 = Surface(_11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697, _11698, _11699, _11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712);\n        vec3 param_13 = _10886;\n        vec3 param_14 = _10826;\n        float param_15 = _10893;\n        float param_16 = _10897;\n        vec3 param_17 = _10933;\n        FaLayers _10949 = fa_layers_setup(param_11, param_12, param_13, param_14, param_15, param_16, param_17);\n        f0 = param_17;\n        vec3 param_18 = _10886;\n        vec3 lit = (fa_indirect_diffuse(param_18) * _10926) * _11692;\n        if (_10949.on)\n        {\n            lit *= _10949.base_scale;\n        }\n        int _10971 = fa_cl_ndir + fa_cl_local;\n        float _11059;\n        for (int ln = 0; ln < _10971; ln++)\n        {\n            int param_19 = ln;\n            int _10984 = fa_cl_light(param_19);\n            int param_20 = _10984;\n            if (fa_baked_keep(param_20) <= 0.0)\n            {\n                continue;\n            }\n            vec3 sgn = _11656;\n            bool _10997 = fa_mesh_fs_params[58].x > 0.0;\n            bool _11004;\n            if (_10997)\n            {\n                int param_21 = _10984;\n                _11004 = fa_light_type(param_21) < 2.5;\n            }\n            else\n            {\n                _11004 = _10997;\n            }\n            if (_11004)\n            {\n                int param_22 = _10984;\n                vec3 param_23 = fa_world_pos;\n                vec3 param_24 = _11656;\n                sgn = fa_leaf_shadow_normal(param_22, param_23, param_24);\n            }\n            int param_25 = _10984;\n            vec3 param_26 = fa_world_pos;\n            vec3 param_27 = sgn;\n            LightSample _11023 = fa_light_shadowed(param_25, param_26, param_27);\n            float _11030 = dot(_10886, _11023.direction);\n            float _11031 = max(_11030, 0.0);\n            float _11037 = _11023.attenuation * _11023.shadow;\n            vec3 _11042 = normalize(_11023.direction + _10826);\n            float _11047 = max(dot(_10886, _11042), 0.0);\n            float _11052 = max(dot(_10826, _11042), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_10949.on)\n                {\n                    _11059 = _10949.f90;\n                }\n                else\n                {\n                    _11059 = 1.0;\n                }\n                int param_28 = _10984;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _10886;\n                vec3 param_31 = _10826;\n                vec3 param_32 = _10926;\n                vec3 param_33 = f0;\n                float param_34 = _11059;\n                float param_35 = _10897;\n                float param_36 = _10910;\n                float param_37 = _11037;\n                vec3 area = fa_area_shade(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37);\n                if (_10949.on)\n                {\n                    FaLayers param_38 = _10949;\n                    vec3 param_39 = area;\n                    int param_40 = _10984;\n                    vec3 param_41 = _10886;\n                    vec3 param_42 = _10826;\n                    vec3 param_43 = _11023.direction;\n                    float param_44 = _10910;\n                    float param_45 = _11037;\n                    area = fa_area_layers(param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                }\n                lit += area;\n            }\n            else\n            {\n                if (_10949.on)\n                {\n                    FaLayers param_46 = _10949;\n                    vec3 param_47 = _10926;\n                    vec3 param_48 = f0;\n                    vec3 param_49 = _10886;\n                    vec3 param_50 = _10826;\n                    vec3 param_51 = _11023.direction;\n                    vec3 param_52 = _11042;\n                    float param_53 = _11031;\n                    float param_54 = _10910;\n                    float param_55 = _11047;\n                    float param_56 = _11052;\n                    float param_57 = _10901;\n                    float param_58 = _10905;\n                    int param_59 = _10984;\n                    lit += (fa_layers_light(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55, param_56, param_57, param_58) * ((fa_light_rgb(param_59) * fa_light_tint) * _11037));\n                }\n                else\n                {\n                    float _11161 = ((_11047 * _11047) * (_10905 - 1.0)) + 1.0;\n                    int param_60 = _10984;\n                    lit += (((_10926 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _11052, 5.0))) * (((_10905 / ((3.1415927410125732421875 * _11161) * _11161)) * (0.5 / max(mix((2.0 * _11031) * _10910, _11031 + _10910, _10901), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _11031))) * (fa_light_rgb(param_60) * fa_light_tint)) * (_11031 * _11037));\n                }\n            }\n            if (_10997 && (!fa_light_is_area))\n            {\n                float _11229 = clamp(-_11030, 0.0, 1.0);\n                if (_11229 > 0.0)\n                {\n                    int param_61 = _10984;\n                    lit += (((_10926 * fa_mesh_fs_params[59].xyz) * (fa_light_rgb(param_61) * fa_light_tint)) * (((_11037 * _11229) * pow(clamp(dot(_10826, -_11023.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[58].y)) * fa_mesh_fs_params[58].x));\n                }\n            }\n        }\n        FaLayers param_62 = _10949;\n        vec3 param_63 = _10886;\n        vec3 param_64 = _10826;\n        vec3 param_65 = f0;\n        float param_66 = _10897;\n        float param_67 = _11692;\n        lit += fa_layers_ibl(param_62, param_63, param_64, param_65, param_66, param_67);\n        if (_10917 > 0.0)\n        {\n            float _11290;\n            if (_10949.on)\n            {\n                _11290 = _10949.f90;\n            }\n            else\n            {\n                _11290 = 1.0;\n            }\n            float _11298;\n            if (_10949.on)\n            {\n                _11298 = _10949.base_scale;\n            }\n            else\n            {\n                _11298 = 1.0;\n            }\n            Surface param_68 = Surface(_11687, _11688, _11689, _11690, _11691, _11692, _11693, _11694, _11695, _11696, _11697, _11698, _11699, _11700, _11701, _11702, _11703, _11704, _11705, _11706, _11707, _11708, _11709, _11710, _11711, _11712);\n            vec3 param_69 = _10886;\n            vec3 param_70 = _10826;\n            float param_71 = _10897;\n            vec3 param_72 = f0;\n            float param_73 = _11290;\n            float param_74 = _11298;\n            float param_75 = _10917;\n            float param_76 = fa_tr_blend;\n            vec3 _11322 = fa_transmitted(param_68, param_69, param_70, param_71, param_72, param_73, param_74, param_75, param_76);\n            fa_tr_blend = param_76;\n            lit += _11322;\n        }\n        result = lit;\n    }\n    vec3 _11329 = result;\n    vec3 _11330 = _11329 + _11693;\n    result = _11330;\n    vec3 param_77 = _11330;\n    vec3 param_78 = fa_world_pos;\n    result = fa_shadow_debug(param_77, param_78);\n    bool _11339 = fa_mesh_fs_params[7].w > 0.0;\n    bool _11346;\n    if (!_11339)\n    {\n        _11346 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _11346 = _11339;\n    }\n    if (_11346)\n    {\n        bool _11362;\n        if (_10805)\n        {\n            _11362 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n        }\n        else\n        {\n            _11362 = _10805;\n        }\n        vec4 _11363;\n        if (_11362)\n        {\n            _11363 = fa_mesh_fs_params[64];\n        }\n        else\n        {\n            _11363 = fa_mesh_fs_params[0];\n        }\n        vec3 _11373 = fa_world_pos - _11363.xyz;\n        float _11379 = dot(_11373, fa_mesh_fs_params[9].xyz);\n        bool _11383 = fa_mesh_fs_params[9].w > 0.5;\n        float _11384;\n        if (_11383)\n        {\n            _11384 = _11379;\n        }\n        else\n        {\n            _11384 = length(_11373);\n        }\n        float _11396 = _11384 - fa_mesh_fs_params[8].x;\n        if (_11396 > 0.0)\n        {\n            float _11405 = fa_mesh_fs_params[7].w * _11396;\n            float tau = _11405 * _11405;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _11421;\n                if (_11383)\n                {\n                    _11421 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _11379);\n                }\n                else\n                {\n                    bool _11441;\n                    if (_10805)\n                    {\n                        _11441 = gl_FragCoord.x >= fa_mesh_fs_params[65].x;\n                    }\n                    else\n                    {\n                        _11441 = _10805;\n                    }\n                    vec4 _11442;\n                    if (_11441)\n                    {\n                        _11442 = fa_mesh_fs_params[64];\n                    }\n                    else\n                    {\n                        _11442 = fa_mesh_fs_params[0];\n                    }\n                    _11421 = _11442.y;\n                }\n                float _11461 = mix(_11421, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _11384, 0.0, 1.0));\n                float _11465 = fa_world_pos.y - _11461;\n                float _11470 = _11461 - fa_mesh_fs_params[8].z;\n                float _11475 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _11478 = _11470 <= 0.0;\n                bool _11479 = !_11478;\n                bool _11485;\n                if (_11479)\n                {\n                    _11485 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11485 = _11478;\n                }\n                float _11486;\n                if (_11485)\n                {\n                    _11486 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _11486 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _11470, 80.0));\n                }\n                bool _11513;\n                if (_11479)\n                {\n                    _11513 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11513 = _11478;\n                }\n                float _11514;\n                if (_11513)\n                {\n                    _11514 = fa_mesh_fs_params[8].y * _11470;\n                }\n                else\n                {\n                    _11514 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11470, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _11539 = _11475 <= 0.0;\n                bool _11546;\n                if (!_11539)\n                {\n                    _11546 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _11546 = _11539;\n                }\n                float _11547;\n                if (_11546)\n                {\n                    _11547 = fa_mesh_fs_params[8].y * _11475;\n                }\n                else\n                {\n                    _11547 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _11475, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _11574;\n                if (abs(_11465) < 0.001000000047497451305389404296875)\n                {\n                    _11574 = _11486;\n                }\n                else\n                {\n                    _11574 = (_11547 - _11514) / _11465;\n                }\n                tau += (_11396 * max(_11574, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[54].w > 0.5)\n            {\n                f = clamp((_11384 - fa_mesh_fs_params[55].x) / max(fa_mesh_fs_params[55].y - fa_mesh_fs_params[55].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _11627 = 1.0 - fa_tr_blend;\n        result /= vec3(_11627);\n        _11688 *= _11627;\n    }\n    if (fa_mesh_fs_params[54].x > 0.0)\n    {\n        vec3 param_79 = result;\n        vec3 _11644 = fa_retro_depth(param_79);\n        result = _11644;\n    }\n    fa_frag_color = vec4(result, _11688);\n}\n\n",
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
            "inst_name": "_742",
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
            "inst_name": "_2439",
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
            "inst_name": "_8801",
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
            "inst_name": "_742",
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
            "inst_name": "_2439",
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
            "inst_name": "_8801",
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
            "inst_name": "_742",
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
            "inst_name": "_2439",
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
            "inst_name": "_8801",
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
            "inst_name": "_742",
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
            "inst_name": "_2439",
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
            "inst_name": "_8801",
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
