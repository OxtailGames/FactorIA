{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "1ed2972b9098bc2793666fb23bd3f888310f1fddea3e7d367ad8ec2817c16370",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7021[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10701;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10701 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10701 = uv;\n    }\n    return _10701;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1975 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1982;\n    if (!_1975)\n    {\n        _1982 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1982 = _1975;\n    }\n    bool _1990;\n    if (!_1982)\n    {\n        _1990 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _1990 = _1982;\n    }\n    bool _1997;\n    if (!_1990)\n    {\n        _1997 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _1997 = _1990;\n    }\n    bool _2004;\n    if (!_1997)\n    {\n        _2004 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2004 = _1997;\n    }\n    if (_2004)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2014 = vec4(world_pos, 1.0);\n    float _2020 = dot(fa_mesh_fs_params[16], _2014);\n    if (!(_2020 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2042 = vec2(dot(fa_mesh_fs_params[14], _2014), dot(fa_mesh_fs_params[15], _2014)) / vec2(_2020);\n    int _2046 = int(fa_mesh_fs_params[18].x);\n    int _2050 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2050) + clamp(int(floor(((_2042.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2050 - 1)) * _2046)) + clamp(int(floor(((_2042.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2046 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2126 = fa_cluster_texel(param);\n    return ivec2(int(_2126.x), int(_2126.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9003 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9006 = fwidth(_9003);\n    bool _9009 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9016;\n    if (!_9009)\n    {\n        _9016 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9016 = _9009;\n    }\n    if (_9016)\n    {\n        fa_rt_slope = min(1.5 * _9006, 0.100000001490116119384765625 * _9003);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9031 = fa_cluster_lookup(param);\n    fa_cl_slot = _9031.x;\n    fa_cl_local = _9031.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10266;\n    if (info.x < 0.0)\n    {\n        _10266 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10266 = info.x;\n    }\n    int _10277 = int(_10266);\n    int param = _10277 + (level >> 1);\n    vec4 _10284 = fa_vt_texel(param);\n    vec2 _10289;\n    if ((level & 1) == 0)\n    {\n        _10289 = _10284.xy;\n    }\n    else\n    {\n        _10289 = _10284.zw;\n    }\n    vec2 _10307 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10310 = fract(uv);\n    vec2 _10324 = min(floor((_10310 * _10307) * vec2(0.0078125)), ceil(_10307 * vec2(0.0078125)) - vec2(1.0));\n    int _10340 = (int(_10289.x) + (int(_10324.y) * int(_10289.y))) + int(_10324.x);\n    int param_1 = (_10277 + 8) + (_10340 >> 2);\n    vec4 _10348 = fa_vt_texel(param_1);\n    int _10351 = _10340 & 3;\n    float _10355;\n    if (_10351 == 0)\n    {\n        _10355 = _10348.x;\n    }\n    else\n    {\n        float _10363;\n        if (_10351 == 1)\n        {\n            _10363 = _10348.y;\n        }\n        else\n        {\n            float _10371;\n            if (_10351 == 2)\n            {\n                _10371 = _10348.z;\n            }\n            else\n            {\n                _10371 = _10348.w;\n            }\n            _10363 = _10371;\n        }\n        _10355 = _10363;\n    }\n    float _10385 = max(_10355 - 1.0, 0.0);\n    float _10390 = floor(_10385 * 0.000244140625);\n    float _10395 = _10385 - (_10390 * 4096.0);\n    float _10399 = floor(_10395 * 0.015625);\n    vec2 _10415 = max(floor(info.yz * exp2(-_10390)), vec2(1.0));\n    return vec4((((vec2(_10395 - (_10399 * 64.0), _10399) * 136.0) + vec2(4.0)) + clamp((_10310 * _10415) - (min(floor(_10324 * exp2(float(level) - _10390)), ceil(_10415 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10415 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10468 = dx * info.yz;\n    vec2 _10473 = dy * info.yz;\n    float _10477 = dot(_10468, _10468);\n    float _10481 = dot(_10473, _10473);\n    float _10502 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10511 = clamp((0.5 * log2(max(max(min(_10477, _10481), max(_10477, _10481) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10502);\n    float _10514 = floor(_10511);\n    weight = _10511 - _10514;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10514);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10514 + 1.0, _10502));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10541 = dx * tap.zw;\n    vec2 _10546 = dy * tap.zw;\n    float _10554 = max(length(_10541), length(_10546)) * side;\n    float _10558;\n    if (_10554 > 4.0)\n    {\n        _10558 = 4.0 / _10554;\n    }\n    else\n    {\n        _10558 = 1.0;\n    }\n    return vec4(_10541 * _10558, _10546 * _10558);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10600 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10606 = min(_10600, vec2(128.0) - _10600);\n    vec3 _10619 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10627 = bvec3(min(_10606.x, _10606.y) < 2.0);\n    return vec4(vec3(_10627.x ? vec3(0.0).x : _10619.x, _10627.y ? vec3(0.0).y : _10619.y, _10627.z ? vec3(0.0).z : _10619.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10685 = fa_linear_to_srgb(param);\n        c = _10685;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10693 = fa_srgb_to_linear(param_1);\n            c = _10693;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _769;\n    if (i.front_facing)\n    {\n        _769 = i.world_normal;\n    }\n    else\n    {\n        _769 = -i.world_normal;\n    }\n    vec3 _793 = normalize(i.world_tangent.xyz - (_769 * dot(_769, i.world_tangent.xyz)));\n    vec3 _820 = normalize(((_793 * m.x) + ((cross(_769, _793) * i.world_tangent.w) * m.y)) + (_769 * m.z));\n    vec3 _823;\n    if (i.front_facing)\n    {\n        _823 = _820;\n    }\n    else\n    {\n        _823 = -_820;\n    }\n    return _823;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10830 = dFdx(i.uv);\n    vec2 _10834 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10830;\n        vec2 param_3 = _10834;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10830;\n        vec2 param_9 = _10834;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10874 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10830;\n        vec2 param_13 = _10834;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10885 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10874.xy, _10874.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10885.xy, _10885.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10944 = fa_tex_fix(param_21, param_22);\n    vec4 _16235 = base_t;\n    _16235.x = _10944.x;\n    _16235.y = _10944.y;\n    _16235.z = _10944.z;\n    base_t = _16235;\n    vec4 _10958 = (_16235 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _15888 = i.world_normal;\n    vec2 _15911 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _10978 = dFdx(i.uv);\n        vec2 _10982 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _10978;\n            vec2 param_26 = _10982;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _10978;\n            vec2 param_32 = _10982;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11021 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _10978;\n            vec2 param_36 = _10982;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11032 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11021.xy, _11021.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11032.xy, _11032.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11091 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11091 * 2.0) - vec3(1.0);\n        bool _11098 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11105;\n        if (_11098)\n        {\n            _11105 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11105 = _11098;\n        }\n        if (_11105)\n        {\n            _15911 = m.xy;\n        }\n        else\n        {\n            vec3 _11114 = m;\n            vec2 _11116 = _11114.xy * fa_mesh_fs_params[6].x;\n            vec3 _16244 = _11114;\n            _16244.x = _11116.x;\n            _16244.y = _11116.y;\n            m = _16244;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _16244;\n            _15888 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11130 = dFdx(i.uv);\n    vec2 _11134 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11130;\n        vec2 param_51 = _11134;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11130;\n        vec2 param_57 = _11134;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11173 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11130;\n        vec2 param_61 = _11134;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11184 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11173.xy, _11173.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11184.xy, _11184.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11242 = fa_tex_fix(param_69, param_70);\n    vec4 _16248 = mrt;\n    _16248.x = _11242.x;\n    _16248.y = _11242.y;\n    _16248.z = _11242.z;\n    mrt = _16248;\n    vec2 _11266 = dFdx(i.uv);\n    vec2 _11270 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11266;\n        vec2 param_74 = _11270;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11266;\n        vec2 param_80 = _11270;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11309 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11266;\n        vec2 param_84 = _11270;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11320 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11309.xy, _11309.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11320.xy, _11320.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11379 = fa_tex_fix(param_92, param_93);\n    vec2 _11391 = dFdx(i.uv);\n    vec2 _11395 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11391;\n        vec2 param_97 = _11395;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11391;\n        vec2 param_103 = _11395;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11434 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11391;\n        vec2 param_107 = _11395;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11445 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11434.xy, _11434.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11445.xy, _11445.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11509 = fa_tex_fix(param_115, param_116);\n    float _15893 = fa_mesh_fs_params[20].x;\n    float _15894 = fa_mesh_fs_params[20].y;\n    float _15897 = fa_mesh_fs_params[20].z;\n    float _15896 = fa_mesh_fs_params[21].w;\n    float _15899 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _15893 *= _11379.y;\n            _15894 *= _11379.z;\n            _15896 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _15897 *= mrt.x;\n            _15899 *= mrt.w;\n        }\n    }\n    return Surface(_10958.xyz, _10958.w, _15888, clamp(fa_mesh_fs_params[5].x * _11242.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11242.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11379.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11509), _15893, _15894, fa_mesh_fs_params[21].xyz, _15896, _15897, fa_mesh_fs_params[20].w, _15899, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _15911);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2206 = rect.zw - rect.xy;\n    vec2 _2210 = _2206 * atlas;\n    vec2 _2214 = ddx * _2210;\n    vec2 _2218 = ddy * _2210;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2206), clamp(0.5 * log2(max(max(dot(_2214, _2214), dot(_2218, _2218)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2251 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2258;\n    if (!_2251)\n    {\n        _2258 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2258 = _2251;\n    }\n    if (_2258)\n    {\n        return;\n    }\n    vec3 _2264 = dFdx(world_pos);\n    vec3 _2267 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2271 = fa_cluster_texel(param);\n    int _2275 = int(_2271.w);\n    if (_2275 < 1)\n    {\n        return;\n    }\n    int _2285 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2285;\n    vec4 _2289 = fa_light_texel(param_1);\n    vec2 _2292 = _2289.yz;\n    int _2296 = int(_2289.w);\n    int param_2 = _2285 + 1;\n    vec4 _2301 = fa_light_texel(param_2);\n    float _2302 = _2301.x;\n    int _2308 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2312 = int(_2271.z);\n    vec3 _2577;\n    for (int k = 0; k < _2275; k++)\n    {\n        int _2325 = _2312 + k;\n        int param_3 = _2296 + (_2325 >> 2);\n        int _2342 = (_2285 + 2) + (int(fa_light_texel(param_3)[_2325 & 3]) * 7);\n        int param_4 = _2342 + 6;\n        vec4 _2347 = fa_light_texel(param_4);\n        if (((int(_2347.w + 0.5) >> _2308) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2342;\n        vec4 _2362 = fa_light_texel(param_5);\n        int param_6 = _2342 + 1;\n        vec4 _2367 = fa_light_texel(param_6);\n        int param_7 = _2342 + 2;\n        vec4 _2372 = fa_light_texel(param_7);\n        vec3 _2375 = _2362.xyz;\n        float _2380 = dot(_2375, world_pos) + _2362.w;\n        vec3 _2382 = _2367.xyz;\n        float _2387 = dot(_2382, world_pos) + _2367.w;\n        vec3 _2389 = _2372.xyz;\n        float _2394 = dot(_2389, world_pos) + _2372.w;\n        bool _2399 = abs(_2380) > 0.5;\n        bool _2407;\n        if (!_2399)\n        {\n            _2407 = abs(_2387) > 0.5;\n        }\n        else\n        {\n            _2407 = _2399;\n        }\n        bool _2415;\n        if (!_2407)\n        {\n            _2415 = abs(_2394) > 0.5;\n        }\n        else\n        {\n            _2415 = _2407;\n        }\n        if (_2415)\n        {\n            continue;\n        }\n        float _2430 = clamp(dot(geo_normal, normalize(_2389)) * _2347.z, 0.0, 1.0);\n        if (_2430 <= 0.0)\n        {\n            continue;\n        }\n        float _2450 = (clamp((0.5 - abs(_2394)) * 10.0, 0.0, 1.0) * _2430) * _2347.x;\n        vec2 _2458 = vec2(_2380 + 0.5, 0.5 - _2387);\n        vec2 _2468 = vec2(dot(_2375, _2264), dot(_2382, _2264));\n        vec2 _2478 = vec2(dot(_2375, _2267), dot(_2382, _2267));\n        int param_8 = _2342 + 5;\n        vec4 _2483 = fa_light_texel(param_8);\n        int param_9 = _2342 + 3;\n        vec4 _2488 = fa_light_texel(param_9);\n        int param_10 = _2342 + 4;\n        vec4 _2493 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2483.xyz;\n        bool _2503 = _2488.z > _2488.x;\n        if (_2503)\n        {\n            vec4 param_11 = _2488;\n            vec2 param_12 = _2458;\n            vec2 param_13 = _2292;\n            vec2 param_14 = _2468;\n            vec2 param_15 = _2478;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2302 > 0.5) && (_2302 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2529 = fa_dc_to_linear(param_16);\n                vec4 _15989 = tx;\n                _15989.x = _2529.x;\n                _15989.y = _2529.y;\n                _15989.z = _2529.z;\n                tx = _15989;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2450 * tex_a) * _2483.w, 0.0, 1.0)));\n        if (_2493.z > _2493.x)\n        {\n            vec4 param_17 = _2493;\n            vec2 param_18 = _2458;\n            vec2 param_19 = _2292;\n            vec2 param_20 = _2468;\n            vec2 param_21 = _2478;\n            vec4 _2573 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2302 > 1.5)\n            {\n                vec3 param_22 = _2573.xyz;\n                vec3 _2583 = fa_dc_to_srgb(param_22);\n                _2577 = _2583;\n            }\n            else\n            {\n                _2577 = _2573.xyz;\n            }\n            vec3 _2592 = (_2577 * 2.0) - vec3(1.0);\n            vec2 _2597 = _2592.xy * _2347.y;\n            vec3 _2619 = (normalize(_2375) * _2597.x) + (normalize(_2382) * _2597.y);\n            vec3 _2622 = normalize(normal);\n            normal = normalize(mix(_2622, normalize((_2622 * max(_2592.z, 0.0500000007450580596923828125)) + (_2619 - (_2622 * dot(_2622, _2619)))), vec3(clamp(_2450 * (_2503 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11838 = ix < org.x;\n    bool _11847;\n    if (!_11838)\n    {\n        _11847 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11847 = _11838;\n    }\n    bool _11855;\n    if (!_11847)\n    {\n        _11855 = iz < org.y;\n    }\n    else\n    {\n        _11855 = _11847;\n    }\n    bool _11864;\n    if (!_11855)\n    {\n        _11864 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11864 = _11855;\n    }\n    if (_11864)\n    {\n        return 0.0;\n    }\n    int _11874 = ((ix & 31) * 32) + (iz & 31);\n    int _11879 = base + (_11874 >> 2);\n    vec4 _11890 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11879 & 1023, _11879 >> 10), 0);\n    int _11893 = _11874 & 3;\n    float _11897;\n    if (_11893 == 0)\n    {\n        _11897 = _11890.x;\n    }\n    else\n    {\n        float _11905;\n        if (_11893 == 1)\n        {\n            _11905 = _11890.y;\n        }\n        else\n        {\n            float _11913;\n            if (_11893 == 2)\n            {\n                _11913 = _11890.z;\n            }\n            else\n            {\n                _11913 = _11890.w;\n            }\n            _11905 = _11913;\n        }\n        _11897 = _11905;\n    }\n    return float(y < (_11897 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11943 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11948 = _11943.xz - vec2(0.5);\n    vec2 _11951 = floor(_11948);\n    vec2 _11955 = _11948 - _11951;\n    int _11959 = int(_11951.x);\n    int _11963 = int(_11951.y);\n    int _11967 = int(fa_mesh_fs_params[68].x);\n    ivec2 _11975 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _11959;\n    int param_1 = _11963;\n    float _11983 = _11943.y;\n    float param_2 = _11983;\n    int param_3 = _11967;\n    ivec2 param_4 = _11975;\n    int _11991 = _11959 + 1;\n    int param_5 = _11991;\n    int param_6 = _11963;\n    float param_7 = _11983;\n    int param_8 = _11967;\n    ivec2 param_9 = _11975;\n    int _12005 = _11963 + 1;\n    int param_10 = _11959;\n    int param_11 = _12005;\n    float param_12 = _11983;\n    int param_13 = _11967;\n    ivec2 param_14 = _11975;\n    int param_15 = _11991;\n    int param_16 = _12005;\n    float param_17 = _11983;\n    int param_18 = _11967;\n    ivec2 param_19 = _11975;\n    float _12035 = _11955.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12035), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12035), _11955.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11625 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11635 = _11625 + vec3(dot(_11625, _11625.yzx + vec3(33.3300018310546875)));\n    return fract((_11635.x + _11635.y) * _11635.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11649 = floor(p);\n    vec2 _11652 = fract(p);\n    vec2 _11660 = (_11652 * _11652) * (vec2(3.0) - (_11652 * 2.0));\n    vec2 _11665 = mod(_11649, vec2(period));\n    vec2 _11672 = mod(_11649 + vec2(1.0), vec2(period));\n    vec2 param = _11665;\n    vec2 param_1 = vec2(_11672.x, _11665.y);\n    float _11684 = _11660.x;\n    vec2 param_2 = vec2(_11665.x, _11672.y);\n    vec2 param_3 = _11672;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11684), mix(fa_hash21(param_2), fa_hash21(param_3), _11684), _11660.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11727 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11727 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11735 = xz * 3.0;\n    vec2 _11741 = mod(floor(_11735), vec2(3840.0));\n    vec2 param = _11741 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11759 = fract(_11735) - vec2(0.5);\n    vec2 param_1 = _11741 + vec2(3.0);\n    vec2 param_2 = _11741 + vec2(29.0);\n    vec2 _11777 = _11759 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11741 + vec2(17.0);\n    float _11789 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11792 = length(_11777);\n    float _11797 = _11792 - (_11789 * 0.3499999940395355224609375);\n    return (_11777 / vec2(max(_11792, 9.9999997473787516355514526367188e-05))) * ((sin(_11797 * 70.0) * (((1.0 - _11789) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11797)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11759.x), abs(_11759.y))))) * _11727);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12051 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12051;\n    float _12055 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12055;\n    float _12059 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12059;\n    if (((_12051 <= 0.0) && (_12055 <= 0.0)) && (_12059 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12077 = 1.0 - fa_shelter(param);\n    float _12079 = wet;\n    float _12080 = _12079 * _12077;\n    wet = _12080;\n    float _12082 = snow;\n    float _12083 = _12082 * _12077;\n    snow = _12083;\n    float _12085 = pud;\n    float _12086 = _12085 * _12077;\n    pud = _12086;\n    if (((_12080 <= 0.0) && (_12083 <= 0.0)) && (_12086 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12101 = s.normal;\n    float _12105 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12101).y);\n    float _12108 = s.metallic;\n    float _12110 = 1.0 - clamp(_12108, 0.0, 1.0);\n    float _12114 = 1.0 - _12105;\n    float _12115 = wet * _12114;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12115) * _12110));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12115);\n    float _12138 = (0.300000011920928955078125 * _12115) * _12110;\n    if (_12138 > s.clearcoat)\n    {\n        s.clearcoat = _12138;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12151;\n    if (pud > 0.0)\n    {\n        _12151 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12151 = 0.0;\n    }\n    if (_12151 > 0.0)\n    {\n        vec2 _12169 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12169 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12169 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12202 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12151) * _12114;\n        if (_12202 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12202));\n            float _12217 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12217 > 0.0)\n            {\n                vec2 param_5 = _12169;\n                float param_6 = _12217;\n                float param_7 = fa_footprint;\n                vec2 _12229 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12229.x, 0.0, _12229.y) * _12202);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12202));\n            s.metallic *= (1.0 - _12202);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12202);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12202);\n            s.clearcoat = max(s.clearcoat, _12202);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12105 * 0.949999988079071044921875));\n    s.metallic *= _12114;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12105);\n    s.clearcoat *= _12114;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _853;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _853 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _853 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_853, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _881 = fa_dither_noise();\n        bool _884;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _884 = _881 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _884 = _881 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_884)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12930 = float(3 << rootLevel);\n    float span = _12930;\n    vec3 _12936 = floor(rel / vec3(_12930));\n    bool _12939 = any(lessThan(_12936, vec3(0.0)));\n    bool _12947;\n    if (!_12939)\n    {\n        _12947 = any(greaterThanEqual(_12936, dims));\n    }\n    else\n    {\n        _12947 = _12939;\n    }\n    if (_12947)\n    {\n        return 0;\n    }\n    int _12967 = int((_12936.x + (dims.x * (_12936.y + (dims.y * _12936.z)))) + 0.5);\n    int param = base + (_12967 / 4);\n    int code = int(fa_light_texel(param)[_12967 & 3]);\n    vec3 org = _12936 * span;\n    int _12985 = rootLevel + 2;\n    for (int k = 0; (k < _12985) && (code > 0); k++)\n    {\n        float _12998 = span;\n        float _12999 = _12998 * 0.5;\n        span = _12999;\n        vec3 _13001 = org;\n        vec3 _13006 = step(_13001 + vec3(_12999), rel);\n        org = _13001 + (_13006 * _12999);\n        int _13024 = int(((_13006.x + (2.0 * _13006.y)) + (4.0 * _13006.z)) + 0.5);\n        int param_1 = (base + code) + (_13024 / 4);\n        code = int(fa_light_texel(param_1)[_13024 & 3]);\n    }\n    int _13041;\n    if (code < 0)\n    {\n        _13041 = -code;\n    }\n    else\n    {\n        _13041 = 0;\n    }\n    return _13041;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6127 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6130 = _6127.x;\n    float _6132 = _6127.z;\n    vec2 e = vec2(_6130, _6132);\n    if (_6127.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6132)) * ((_6130 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6130)) * ((_6132 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13056 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13064 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13072 = fa_light_texel(param_2);\n    float _13076 = max(_13056.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13084 = (fa_world_pos - _13056.xyz) / vec3(_13076);\n    int _13091 = region + int(_13072.x + 0.5);\n    int param_3 = _13091;\n    vec3 param_4 = _13084;\n    vec3 param_5 = _13064.xyz;\n    int param_6 = int(_13064.w + 0.5);\n    int _13105 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13105 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13119 = _13084 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13123 = _13091 + _13105;\n    int param_7 = _13123;\n    vec4 _13125 = fa_light_texel(param_7);\n    bool _13129 = _13125.x < 0.0;\n    int _13132;\n    if (_13129)\n    {\n        _13132 = min(int(_13125.y + 0.5), 8);\n    }\n    else\n    {\n        _13132 = 1;\n    }\n    float _13146 = 0.3257350027561187744140625 * n.y;\n    float _13150 = 0.3257350027561187744140625 * n.z;\n    float _13154 = 0.3257350027561187744140625 * n.x;\n    float _13161 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13168 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13177 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13184 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13197 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13207 = 8 + int(_13072.w);\n    int _13219;\n    float _13375;\n    float _13388;\n    float _13402;\n    for (int i = 0; i < _13132; i++)\n    {\n        if (_13129)\n        {\n            int param_8 = (_13123 + 1) + (i / 4);\n            _13219 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13219 = _13105;\n        }\n        vec4 brick = _13125;\n        if (_13129)\n        {\n            int param_9 = _13091 + _13219;\n            brick = fa_light_texel(param_9);\n        }\n        int _13252 = int(brick.x + 0.5);\n        int _13255 = _13252 & 15;\n        float _13259 = float(1 << _13255);\n        bool _13262 = !_13129;\n        bool _13268;\n        if (_13262)\n        {\n            _13268 = (_13252 & 16) != 0;\n        }\n        else\n        {\n            _13268 = _13262;\n        }\n        bool _13272 = (_13252 & 32) != 0;\n        vec3 spot = _13084;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13129)\n        {\n            vec3 _13281 = spot;\n            vec3 _13290 = clamp(_13281, brick.yzw, brick.yzw + vec3(3.0 * _13259));\n            float _13297 = 1.0 - (length(_13281 - _13290) / _13259);\n            within = _13297;\n            spot = _13290;\n            if (!(_13297 > 0.0))\n            {\n                continue;\n            }\n            float _13307 = 1.0 - within;\n            pull = within / max(_13307 * _13307, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13334 = (spot - brick.yzw) / vec3(_13259);\n        vec3 _13337 = floor(_13334);\n        vec3 _13338 = clamp(_13337, vec3(0.0), vec3(2.0));\n        vec3 _13343 = clamp(_13334 - _13338, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13207; k++)\n        {\n            float _13361 = float(k & 1);\n            float _13365 = float((k >> 1) & 1);\n            float _13369 = float((k >> 2) & 1);\n            if (_13361 > 0.5)\n            {\n                _13375 = _13343.x;\n            }\n            else\n            {\n                _13375 = 1.0 - _13343.x;\n            }\n            if (_13365 > 0.5)\n            {\n                _13388 = _13343.y;\n            }\n            else\n            {\n                _13388 = 1.0 - _13343.y;\n            }\n            if (_13369 > 0.5)\n            {\n                _13402 = _13343.z;\n            }\n            else\n            {\n                _13402 = 1.0 - _13343.z;\n            }\n            float w = (_13375 * _13388) * _13402;\n            vec3 _13416 = _13338 + vec3(_13361, _13365, _13369);\n            int _13429 = int(((_13416.x + (4.0 * _13416.y)) + (16.0 * _13416.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13091 + _13219) + 1) + (_13429 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13449 = int(blocks[_13429 & 3]);\n            if (_13449 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13449 < 0))\n            {\n                continue;\n            }\n            vec2 _13476 = vec2(float(_13449 % 102) * 10.0, 1024.0 + (float(_13449 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13272)\n            {\n                vec2 param_11 = _13476 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13499 = ((_13119 - (brick.yzw + (_13416 * _13259))) * _13076) - moved;\n            float _13502 = length(_13499);\n            if (_13502 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13511 = _13499 / vec3(_13502);\n                float _13518 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13511, n)) * 0.5);\n                w *= (_13518 * _13518);\n                if (!_13268)\n                {\n                    vec3 param_12 = _13511;\n                    vec2 param_13 = (_13476 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13539 = fa_gi_fetch(param_13);\n                    float _13546 = min(_13502 / _13072.y, 1.0);\n                    float _13549 = _13539.x;\n                    if (_13546 > _13549)\n                    {\n                        float _13562 = max(_13539.y - (_13549 * _13549), 0.0);\n                        float _13567 = _13546 - _13549;\n                        float _13576 = _13562 / max(_13562 + (_13567 * _13567), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13576 * _13576) * _13576);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13476 + vec2(0.5, 10.5);\n            vec4 _13596 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13476 + vec2(1.5, 10.5);\n            vec4 _13601 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13476 + vec2(2.5, 10.5);\n            vec4 _13606 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13476 + vec2(3.5, 10.5);\n            vec4 _13611 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13476 + vec2(4.5, 10.5);\n            vec4 _13616 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13476 + vec2(5.5, 10.5);\n            vec4 _13621 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13476 + vec2(6.5, 10.5);\n            here += ((((((((((_13596.xyz * 0.2820948064327239990234375) + (vec3(_13596.w, _13601.xy) * _13146)) + (vec3(_13601.zw, _13606.x) * _13150)) + (_13606.yzw * _13154)) + (_13611.xyz * _13161)) + (vec3(_13611.w, _13616.xy) * _13168)) + (vec3(_13616.zw, _13621.x) * _13177)) + (_13621.yzw * _13184)) + (fa_gi_fetch(param_20).xyz * _13197)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13712 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13712 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13712 / total));\n        weights += _13712;\n        if (_13262 || (_13712 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13337, vec3(1.0)), 2.0);\n        }\n        if (_13129 && (_13712 > strongest))\n        {\n            strongest = _13712;\n            spacing = _13076 * _13259;\n            info.x = float(_13255);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13072.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13786 = !moving;\n    bool _13793;\n    if (_13786)\n    {\n        _13793 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13793 = _13786;\n    }\n    if (_13793)\n    {\n        return;\n    }\n    vec4 _13798 = slot;\n    float _13800 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13798;\n    spacing = _13800;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13809 = left * layer.w;\n    bool _13812 = !(left > 0.001000000047497451305389404296875);\n    bool _13819;\n    if (!_13812)\n    {\n        _13819 = !(_13809 > 0.0);\n    }\n    else\n    {\n        _13819 = _13812;\n    }\n    if (_13819)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13809);\n    left -= _13809;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13837 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13842 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13842) && (i < 8); i++)\n    {\n        int param = _13837;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13884 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13884;\n        if (!(_13884.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13842 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6947 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6955 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6958 = int(_6947);\n    int _6961 = int(_6955);\n    float _6971 = _6955 - float(_6961);\n    int _7025 = (_6958 * 9) + _6961;\n    int _7045 = ((_6958 + 1) * 9) + _6961;\n    return mix(mix(_7021[_7025], _7021[_7025 + 1], _6971), mix(_7021[_7045], _7021[_7045 + 1], _6971), _6947 - float(_6958));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _15797 = false;\n    float _15798 = 1.0;\n    float _15799 = 1.0;\n    float _15800 = 1.0;\n    float _15801 = 0.0;\n    float _15802 = 0.0;\n    float _15803 = 0.0;\n    float _15804 = 0.0;\n    float _15806 = 1.0;\n    bool _15807 = false;\n    vec3 _15808 = vec3(0.0);\n    float _15809 = 1.0;\n    float _15810 = 1.0;\n    float _15811 = 1.0;\n    float _15812 = 0.0;\n    float _15813 = 0.0;\n    vec3 _15814 = vec3(1.0, 0.0, 0.0);\n    vec3 _15815 = vec3(0.0, 0.0, 1.0);\n    float _15816 = 1.0;\n    float _15817 = 1.0;\n    bool _15818 = false;\n    float _15819 = 0.0;\n    vec3 _15820 = vec3(1.0, 0.0, 0.0);\n    float _15821 = 0.0;\n    float _15822 = 0.0;\n    vec3 _15823 = vec3(1.0);\n    float _15824 = 0.0;\n    float _7104 = clamp(s.specular, 0.0, 1.0);\n    float _7108 = clamp(s.ior, 1.0, 3.0);\n    bool _7113 = (_7104 != 1.0) || (_7108 != 1.5);\n    bool _7121;\n    if (!_7113)\n    {\n        _7121 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7121 = _7113;\n    }\n    if (_7121)\n    {\n        float _7129 = (_7108 - 1.0) / (_7108 + 1.0);\n        f0 = mix(min(vec3(_7129 * _7129) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7104, s.albedo, vec3(metallic));\n        _15798 = mix(_7104, 1.0, metallic);\n        _15797 = true;\n    }\n    float _7156 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7156 > 0.0)\n    {\n        float _7164 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _15801 = _7156;\n        _15802 = _7164;\n        float _7171 = _7164 * _7164;\n        _15803 = _7171;\n        _15804 = _7171 * _7171;\n        float _7183 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _15806 = _7183;\n        _15799 = 1.0 - (_7156 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7183, 0.0, 1.0), 5.0))));\n        _15797 = true;\n    }\n    vec3 _7202 = max(s.sheen_color, vec3(0.0));\n    float _7211 = max(_7202.x, max(_7202.y, _7202.z));\n    if (_7211 > 0.0)\n    {\n        float _7219 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _15807 = true;\n        _15808 = _7202;\n        _15809 = _7219;\n        _15810 = _7219 * _7219;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7219;\n        float _7236 = fa_sheen_albedo(param, param_1);\n        _15812 = _7236;\n        _15811 = 1.0 - min(_7211 * _7236, 1.0);\n        _15797 = true;\n    }\n    _15800 = _15799 * _15811;\n    float _7255 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7255 != 0.0)\n    {\n        vec3 _7270 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7270;\n        if (dot(_7270, _7270) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7282 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7282.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7282.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7282.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7286 = t;\n        vec3 _7287 = normalize(_7286);\n        t = _7287;\n        vec3 _7312 = normalize((_7287 * cos(s.anisotropy_rotation)) + ((cross(n, _7287) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _15814 = _7312;\n        _15815 = cross(n, _7312);\n        float _7322 = roughness * roughness;\n        float _7328 = mix(_7322, 1.0, _7255 * _7255);\n        bool _7330 = _7255 > 0.0;\n        _15816 = _7330 ? _7328 : _7322;\n        _15817 = _7330 ? _7322 : _7328;\n        _15813 = _7255;\n        _15797 = true;\n    }\n    float _7347 = clamp(s.hair, 0.0, 1.0);\n    if (_7347 > 0.0)\n    {\n        vec3 _7362 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7362;\n        if (dot(_7362, _7362) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7373 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7373.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7373.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7373.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7377 = t_1;\n        vec3 _7378 = normalize(_7377);\n        t_1 = _7378;\n        vec3 _7387 = cross(n, _7378) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _15820 = normalize((t_1 * s.hair_flow.x) + (_7387 * s.hair_flow.y));\n        }\n        else\n        {\n            _15820 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7387 * sin(s.anisotropy_rotation)));\n        }\n        _15818 = true;\n        _15819 = _7347;\n        _15821 = clamp(s.hair_shift, -1.0, 1.0);\n        _15822 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _15823 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _15824 = clamp(s.hair_wrap, 0.0, 1.0) * _7347;\n        _15797 = true;\n    }\n    return FaLayers(_15797, _15798, _15799, _15800, _15801, _15802, _15803, _15804, i.world_normal, _15806, _15807, _15808, _15809, _15810, _15811, _15812, _15813, _15814, _15815, _15816, _15817, _15818, _15819, _15820, _15821, _15822, _15823, _15824);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6107 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6107;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6759 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6764 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6759 > 0.0005000000237487256526947021484375)\n    {\n        if (_6764)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6759;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6759;\n        }\n    }\n    bool _6814 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6814)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6845 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6845)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6764 || _6814) || _6845)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12317 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12322 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12327 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12332 = fa_light_texel(param_3);\n    bool _12335 = _12332.z < 0.5;\n    bool _12343;\n    if (!_12335)\n    {\n        _12343 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12343 = _12335;\n    }\n    if (_12343)\n    {\n        return vec3(0.0);\n    }\n    float _12350 = max(_12317.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12353 = _12322.xyz;\n    vec3 _12357 = _12317.xyz;\n    vec3 _12361 = (fa_world_pos - _12357) / vec3(_12350);\n    vec3 _12370 = min(_12361 + vec3(0.5), (_12353 - vec3(0.5)) - _12361);\n    float _12379 = min(_12370.x, min(_12370.y, _12370.z));\n    if (!(_12379 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12394 = _12353 - vec3(1.0);\n    vec3 _12395 = clamp(_12361, vec3(0.0), _12394);\n    vec3 _12403 = min(floor(_12395), max(_12353 - vec3(2.0), vec3(0.0)));\n    vec3 _12407 = _12395 - _12403;\n    vec3 _12418 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12350));\n    int _12423 = int(_12327.y + 0.5);\n    float _12428 = 0.3257350027561187744140625 * n.y;\n    float _12432 = 0.3257350027561187744140625 * n.z;\n    float _12436 = 0.3257350027561187744140625 * n.x;\n    float _12443 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12450 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12459 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12466 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12479 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12486 = 8 + int(_12332.w);\n    float _12513;\n    float _12526;\n    float _12540;\n    for (int k = 0; k < _12486; k++)\n    {\n        float _12499 = float(k & 1);\n        float _12503 = float((k >> 1) & 1);\n        float _12507 = float((k >> 2) & 1);\n        if (_12499 > 0.5)\n        {\n            _12513 = _12407.x;\n        }\n        else\n        {\n            _12513 = 1.0 - _12407.x;\n        }\n        if (_12503 > 0.5)\n        {\n            _12526 = _12407.y;\n        }\n        else\n        {\n            _12526 = 1.0 - _12407.y;\n        }\n        if (_12507 > 0.5)\n        {\n            _12540 = _12407.z;\n        }\n        else\n        {\n            _12540 = 1.0 - _12407.z;\n        }\n        float _12550 = (_12513 * _12526) * _12540;\n        if (!(_12550 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12563 = min(_12403 + vec3(_12499, _12503, _12507), _12394);\n        int _12583 = int(((_12327.x + _12563.x) + (_12322.x * (_12563.y + (_12322.y * _12563.z)))) + 0.5);\n        vec2 _12597 = vec2(float(_12583 % _12423) * 10.0, 1024.0 + (float(_12583 / _12423) * 11.0));\n        vec2 param_4 = _12597 + vec2(9.5, 10.5);\n        vec4 _12605 = fa_gi_fetch(param_4);\n        bool _12608 = _12605.y < 0.5;\n        bool _12617;\n        if (!_12608)\n        {\n            _12617 = _12605.x > _12332.y;\n        }\n        else\n        {\n            _12617 = _12608;\n        }\n        if (_12617)\n        {\n            continue;\n        }\n        vec3 _12629 = _12418 - (_12357 + (_12563 * _12350));\n        float _12632 = length(_12629);\n        vec3 _12638 = _12629 / vec3(max(_12632, 9.9999997473787516355514526367188e-05));\n        float _12648 = max(9.9999997473787516355514526367188e-05, (dot(-_12638, n) + 1.0) * 0.5);\n        float w = _12550 * (_12648 * _12648);\n        vec3 param_5 = _12638;\n        vec2 param_6 = (_12597 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12667 = fa_gi_fetch(param_6);\n        float _12674 = _12632 / max(_12327.z, 9.9999997473787516355514526367188e-05);\n        float _12677 = _12667.x;\n        if (_12674 > _12677)\n        {\n            float _12690 = max(_12667.y - (_12677 * _12677), 0.0);\n            float _12695 = _12674 - _12677;\n            float _12704 = _12690 / max(_12690 + (_12695 * _12695), 9.9999999600419720025001879548654e-13);\n            w *= ((_12704 * _12704) * _12704);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12597 + vec2(0.5, 10.5);\n        vec2 param_8 = _12597 + vec2(1.5, 10.5);\n        vec2 param_9 = _12597 + vec2(2.5, 10.5);\n        vec2 param_10 = _12597 + vec2(3.5, 10.5);\n        vec2 param_11 = _12597 + vec2(4.5, 10.5);\n        vec2 param_12 = _12597 + vec2(5.5, 10.5);\n        vec2 param_13 = _12597 + vec2(6.5, 10.5);\n        vec2 param_14 = _12597 + vec2(7.5, 10.5);\n        vec2 param_15 = _12597 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12428)) + (fa_gi_fetch(param_9).xyz * _12432)) + (fa_gi_fetch(param_10).xyz * _12436)) + (fa_gi_fetch(param_11).xyz * _12443)) + (fa_gi_fetch(param_12).xyz * _12450)) + (fa_gi_fetch(param_13).xyz * _12459)) + (fa_gi_fetch(param_14).xyz * _12466)) + (fa_gi_fetch(param_15).xyz * _12479)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12379 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12827;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12827 = _12332.x;\n    }\n    else\n    {\n        _12827 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12327.w * _12827);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12847 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12855;\n    if (_12847)\n    {\n        _12855 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12855 = _12847;\n    }\n    vec4 _12856;\n    if (_12855)\n    {\n        _12856 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12856 = fa_mesh_fs_params[0];\n    }\n    vec3 _12868 = normalize(_12856.xyz - fa_world_pos);\n    int _12873 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12878 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12878) && (k < 8); k++)\n    {\n        int param = _12873 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12868;\n        vec3 _12903 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12908 = param_3 * left;\n        acc += (_12903 * _12908);\n        left -= _12908;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14221 = 1.0 - fa_pv_cover;\n    float left = _14221;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14221 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14236 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14236;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14277 = vec4(fa_world_pos, 1.0);\n        vec2 _14296 = vec2(dot(fa_mesh_fs_params[26], _14277), dot(fa_mesh_fs_params[27], _14277)) / vec2(max(dot(fa_mesh_fs_params[28], _14277), 9.9999997473787516355514526367188e-05));\n        float _14305;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14305 = (_14296.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14305 = 0.5 - (_14296.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14296.x * 0.5) + 0.5, _14305) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8933;\n    if (fa_lm.z > 0.5)\n    {\n        _8933 = 0.0;\n    }\n    else\n    {\n        _8933 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8949 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8933 >= 1.0) && (!_8949))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8964 = fa_light_texel(param_1);\n    bool _8979;\n    if (_8949)\n    {\n        _8979 = (int(_8964.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _8979 = _8949;\n    }\n    if (_8979)\n    {\n        return 0.0;\n    }\n    bool _8984 = _8933 < 1.0;\n    bool _8990;\n    if (_8984)\n    {\n        _8990 = _8964.w > 0.5;\n    }\n    else\n    {\n        _8990 = _8984;\n    }\n    return _8990 ? _8933 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9252 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9258;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9258 = normalize(_9252);\n    }\n    else\n    {\n        _9258 = normalize(_9252 - world_pos);\n    }\n    vec3 _9273;\n    if (dot(gn, _9258) < 0.0)\n    {\n        _9273 = -gn;\n    }\n    else\n    {\n        _9273 = gn;\n    }\n    return _9273;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1208 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1221 = (c - (ru * hx)) - p;\n        vec3 _1227 = ru * (2.0 * hx);\n        float _1233 = max(dot(_1227, _1227), 9.9999999392252902907785028219223e-09);\n        float _1237 = dot(_1221, _1227);\n        float t = clamp((-_1237) / _1233, 0.0, 1.0);\n        if (_1208)\n        {\n            float _1252 = dot(r, _1227);\n            float _1258 = _1233 - (_1252 * _1252);\n            if (abs(_1258) > (9.9999997473787516355514526367188e-06 * _1233))\n            {\n                t = clamp(((dot(r, _1221) * _1252) - _1237) / _1258, 0.0, 1.0);\n            }\n        }\n        return (p + _1221) + (_1227 * t);\n    }\n    vec3 q = p;\n    float _1290 = dot(r, axis);\n    bool _1298;\n    if (_1208)\n    {\n        _1298 = abs(_1290) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1298 = _1208;\n    }\n    if (_1298)\n    {\n        float _1308 = dot(c - p, axis) / _1290;\n        if (_1308 > 0.0)\n        {\n            q = p + (r * _1308);\n        }\n    }\n    vec3 _1321 = q - c;\n    vec2 xy = vec2(dot(_1321, ru), dot(_1321, uu));\n    if (shape > 0.5)\n    {\n        float _1336 = length(xy);\n        if (_1336 > hx)\n        {\n            xy *= (hx / _1336);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _901 = abs(d);\n    float _903 = _901.x;\n    float _905 = _901.y;\n    bool _906 = _903 >= _905;\n    bool _914;\n    if (_906)\n    {\n        _914 = _903 >= _901.z;\n    }\n    else\n    {\n        _914 = _906;\n    }\n    int _915;\n    if (_914)\n    {\n        _915 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _928;\n        if (_905 >= _901.z)\n        {\n            _928 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _928 = (d.z > 0.0) ? 4 : 5;\n        }\n        _915 = _928;\n    }\n    return _915;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1127 = dot(d, right);\n    float _1131 = dot(d, up);\n    float _1142;\n    if (((_1127 * _1127) + (_1131 * _1131)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1142 = atan(_1131, _1127) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1142 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1142 - floor(_1142)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1374 = fa_light_base(param);\n    bool _1378 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1374;\n    vec4 _1382 = fa_light_texel(param_1);\n    int param_2 = _1374 + 1;\n    vec4 _1387 = fa_light_texel(param_2);\n    float _1390 = _1387.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1400 = _1378 && (_1390 > 2.5);\n    fa_light_is_area = _1400;\n    bool _1402 = _1390 < 0.5;\n    vec3 l;\n    if (_1402)\n    {\n        l = normalize(_1382.xyz);\n        if (_1378)\n        {\n            int param_3 = _1374 + 6;\n            vec4 _1416 = fa_light_texel(param_3);\n            if (_1416.z > 0.5)\n            {\n                int param_4 = _1374 + 4;\n                vec4 _1426 = fa_light_texel(param_4);\n                int param_5 = _1374 + 5;\n                vec4 _1431 = fa_light_texel(param_5);\n                vec2 param_6 = _1416.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1426.xyz) * _1426.w, (-dot(world_pos, _1431.xyz)) * _1431.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1461 = _1382.xyz;\n        vec3 _1463 = _1461 - world_pos;\n        vec3 to_light = _1463;\n        float _1466 = length(_1463);\n        float reach = _1466;\n        bool front = true;\n        if (_1400)\n        {\n            int param_8 = _1374 + 7;\n            reach = max(_1466 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1374 + 4;\n            vec4 _1490 = fa_light_texel(param_9);\n            int param_10 = _1374 + 5;\n            vec4 _1495 = fa_light_texel(param_10);\n            int param_11 = _1374 + 6;\n            vec4 _1500 = fa_light_texel(param_11);\n            float _1501 = _1500.w;\n            int param_12 = _1374 + 2;\n            vec3 _1508 = normalize(fa_light_texel(param_12).xyz);\n            bool _1510 = _1501 > 1.5;\n            bool _1518;\n            if (!_1510)\n            {\n                _1518 = dot(_1508, to_light) < 0.0;\n            }\n            else\n            {\n                _1518 = _1510;\n            }\n            front = _1518;\n            vec3 r = vec3(0.0);\n            bool _1523 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1531;\n            if (_1523)\n            {\n                _1531 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1531 = _1523;\n            }\n            vec4 _1532;\n            if (_1531)\n            {\n                _1532 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1532 = fa_mesh_fs_params[0];\n            }\n            vec3 _1545 = _1532.xyz - world_pos;\n            bool _1549 = dot(n, n) > 0.5;\n            bool _1557;\n            if (_1549)\n            {\n                _1557 = dot(_1545, _1545) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1557 = _1549;\n            }\n            if (_1557)\n            {\n                r = reflect(-normalize(_1545), normalize(n));\n            }\n            vec3 param_13 = _1461;\n            vec3 param_14 = _1508;\n            vec3 param_15 = _1490.xyz;\n            vec3 param_16 = _1495.xyz;\n            float param_17 = _1490.w;\n            float param_18 = _1495.w;\n            float param_19 = _1501;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1593 = length(to_light);\n        dist = _1593;\n        l = to_light / vec3(max(_1593, 9.9999997473787516355514526367188e-05));\n        float _1607 = reach / max(_1382.w, 0.001000000047497451305389404296875);\n        float _1613 = clamp(1.0 - (_1607 * _1607), 0.0, 1.0);\n        float _1615;\n        if (front)\n        {\n            _1615 = _1613 * _1613;\n        }\n        else\n        {\n            _1615 = 0.0;\n        }\n        atten = _1615;\n        bool _1626 = _1390 < 2.5;\n        if ((_1390 > 1.5) && _1626)\n        {\n            int param_22 = _1374 + 2;\n            vec4 _1634 = fa_light_texel(param_22);\n            float _1644 = _1634.w;\n            int param_23 = _1374 + 3;\n            vec4 _1649 = fa_light_texel(param_23);\n            float _1650 = _1649.x;\n            float cos_inner = _1650;\n            if (_1650 > 1.5)\n            {\n                cos_inner = mix(_1644, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1644, cos_inner, dot(-l, normalize(_1634.xyz)));\n        }\n        if (_1378 && (_1390 < 1.5))\n        {\n            int param_24 = _1374 + 6;\n            vec4 _1674 = fa_light_texel(param_24);\n            if (_1674.z > 0.5)\n            {\n                vec3 _1682 = -to_light;\n                int param_25 = _1374 + 4;\n                int param_26 = _1374 + 5;\n                vec3 _1696 = fa_light_texel(param_25).xyz;\n                vec3 _1700 = fa_light_texel(param_26).xyz;\n                vec3 _1709 = vec3(dot(_1682, _1696), dot(_1682, _1700), dot(_1682, cross(_1696, _1700)));\n                vec3 param_27 = _1709;\n                int _1713 = fa_cube_face(param_27);\n                int param_28 = _1713;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1740 = vec2(dot(_1709, cross(param_29, param_30)), dot(_1709, param_30)) / vec2(max(dot(_1709, param_29), 9.9999997473787516355514526367188e-05));\n                int _1744 = _1713 / 3;\n                vec2 param_31 = _1674.xy + (vec2(float(_1713 - (_1744 * 3)), float(_1744)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1740.x), 0.5 - (0.5 * _1740.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1374 + 7;\n            vec4 _1774 = fa_light_texel(param_33);\n            if (_1774.z > 0.5)\n            {\n                int param_34 = _1374 + 2;\n                int param_35 = _1374 + 4;\n                int param_36 = _1374 + 5;\n                vec2 param_37 = _1774.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1378 && _1626)\n            {\n                int param_42 = _1374 + 6;\n                vec4 _1821 = fa_light_texel(param_42);\n                int param_43 = _1374 + 7;\n                vec4 _1826 = fa_light_texel(param_43);\n                bool _1829 = _1821.z > 0.5;\n                bool _1836;\n                if (!_1829)\n                {\n                    _1836 = _1826.z > 0.5;\n                }\n                else\n                {\n                    _1836 = _1829;\n                }\n                if (_1836)\n                {\n                    int param_44 = _1374 + 2;\n                    vec4 _1843 = fa_light_texel(param_44);\n                    vec3 _1847 = normalize(_1843.xyz);\n                    int param_45 = _1374 + 4;\n                    vec4 _1852 = fa_light_texel(param_45);\n                    int param_46 = _1374 + 5;\n                    vec4 _1857 = fa_light_texel(param_46);\n                    if (_1829)\n                    {\n                        vec3 _1865 = -to_light;\n                        float _1872 = _1843.w;\n                        float _1888 = 0.5 / max(dot(_1865, _1847) * (sqrt(max(1.0 - (_1872 * _1872), 0.0)) / max(_1872, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1821.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1865, _1852.xyz) * _1888), 0.5 - (dot(_1865, _1857.xyz) * _1888));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1826.z > 0.5)\n                    {\n                        vec2 param_49 = _1826.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1847;\n                        vec3 param_52 = _1852.xyz;\n                        vec3 param_53 = _1857.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _15785 = _1387.xyz * atten;\n    if (_1378)\n    {\n        _15785 *= fa_light_tint;\n    }\n    int _1957;\n    if (_1402)\n    {\n        _1957 = 0;\n    }\n    else\n    {\n        _1957 = ((_1390 > 1.5) && (_1390 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _15785, atten, 1.0, dist, _1957);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2697;\n    if (i == 0)\n    {\n        _2697 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2715;\n        if (i == 1)\n        {\n            _2715 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2723;\n            if (i == 2)\n            {\n                _2723 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2723 = fa_shadows[24].w;\n            }\n            _2715 = _2723;\n        }\n        _2697 = _2715;\n    }\n    return _2697;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3165 = fa_vsm_texel(param);\n    int _3168 = entry & 3;\n    float _3171;\n    if (_3168 == 0)\n    {\n        _3171 = _3165.x;\n    }\n    else\n    {\n        float _3179;\n        if (_3168 == 1)\n        {\n            _3179 = _3165.y;\n        }\n        else\n        {\n            float _3187;\n            if (_3168 == 2)\n            {\n                _3187 = _3165.z;\n            }\n            else\n            {\n                _3187 = _3165.w;\n            }\n            _3179 = _3187;\n        }\n        _3171 = _3179;\n    }\n    return _3171;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3214 = 0.125 * exp2(float(level));\n    float _3220 = exp2(float(got - level));\n    float _3243 = _3214 * _3220;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3214)) + vec2(0.5))) / vec2(_3220)) * _3243), _3243, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3262 = 0.125 * exp2(float(level));\n    vec2 _3271 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3262));\n    float _3273 = _3271.x;\n    bool _3274 = _3273 < 0.0;\n    bool _3281;\n    if (!_3274)\n    {\n        _3281 = _3271.y < 0.0;\n    }\n    else\n    {\n        _3281 = _3274;\n    }\n    bool _3288;\n    if (!_3281)\n    {\n        _3288 = _3273 >= 64.0;\n    }\n    else\n    {\n        _3288 = _3281;\n    }\n    bool _3295;\n    if (!_3288)\n    {\n        _3295 = _3271.y >= 64.0;\n    }\n    else\n    {\n        _3295 = _3288;\n    }\n    if (_3295)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3311 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3271)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3311.y * 64) + _3311.x;\n    float _3323 = fa_vsm_entry(param, param_1);\n    if (_3323 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3335 = (int(_3323 + 0.5) >> 14) & 15;\n    if (_3335 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3335;\n        vec2 param_4 = _3271;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3323);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3271 * _3262), _3262, _3323);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3372 = int(found.w + 0.5);\n    int _3380 = (_3372 & 16383) - 1;\n    int _3386 = int(fa_shadows[44].w + 0.5);\n    float _3390 = found.z * 0.0078125;\n    float _3395;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3395 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3395 = found.z * 0.01171875;\n    }\n    float _3408 = _3395 * b.z;\n    int _3434 = _3380 / _3386;\n    vec2 _3445 = vec2(float(_3380 - (_3434 * _3386)), float(_3434)) * 136.0;\n    uv = ((_3445 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3408)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3445 + vec2(0.5)) / fa_shadows[46].xy, (_3445 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3479 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3484;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3484 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3484 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3408)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3484 * (1.0 + (0.5 * b.w))) / _3479), _3390, _3479, ((_3390 * min(b.w, 3.0)) * 0.5) / _3479);\n    fa_vsm_fresh = float(_3372 >> 18);\n    return (_3372 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3012 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3017 = clamp(dot(n, l), 0.0, 1.0);\n    float _3023 = sqrt(1.0 - (_3017 * _3017));\n    float _3031 = min(_3023 / max(_3017, 0.20000000298023223876953125), 4.0);\n    float _3036;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3036 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3036 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3061 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3036 * _3023)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3061.xy;\n    z = vec4(0.0);\n    float _3069 = _3061.x;\n    bool _3072 = _3069 < rect.x;\n    bool _3081;\n    if (!_3072)\n    {\n        _3081 = _3069 > rect.z;\n    }\n    else\n    {\n        _3081 = _3072;\n    }\n    bool _3090;\n    if (!_3081)\n    {\n        _3090 = _3061.y < rect.y;\n    }\n    else\n    {\n        _3090 = _3081;\n    }\n    bool _3099;\n    if (!_3090)\n    {\n        _3099 = _3061.y > rect.w;\n    }\n    else\n    {\n        _3099 = _3090;\n    }\n    bool _3106;\n    if (!_3099)\n    {\n        _3106 = _3061.z > 1.0;\n    }\n    else\n    {\n        _3106 = _3099;\n    }\n    if (_3106)\n    {\n        return false;\n    }\n    float _3115;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3115 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3115 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3061.z - ((_3115 * (1.0 + (0.5 * _3031))) / _3012), fa_shadows[ci * 1 + 20].x, _3012, ((fa_shadows[ci * 1 + 20].x * min(_3031, 3.0)) * 0.5) / _3012);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2756 = fa_shadow_depth(param, param_1);\n    float _2760;\n    if (conv.x < 0.5)\n    {\n        _2760 = _2756;\n    }\n    else\n    {\n        _2760 = (conv.y * conv.z) / (conv.z - (_2756 * (conv.z - conv.y)));\n    }\n    return _2760;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2661;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2661 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2661 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2661, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2806 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2812 = vec2(cos(_2806), sin(_2806));\n    vec2 dir = _2812;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2821;\n        if (k < 0.0)\n        {\n            _2821 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2821 = k;\n        }\n        float _2843 = clamp((_2821 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2861 = sqrt((float(i) + 0.5) * 0.0625) * _2843;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2861));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2875 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2875 < (zr - (_2861 * plane)))\n            {\n                sum += _2875;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2903 = sum / cnt;\n        float _2913;\n        if (k < 0.0)\n        {\n            _2913 = (-k) / max(_2903, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2913 = k;\n        }\n        fa_shadow_want = ((max(zr - _2903, 0.0) * unit) * _2913) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2812;\n    }\n    float lit = 0.0;\n    int _2947 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2947; i_1++)\n    {\n        float _2966 = sqrt((float(i_1) + 0.5) / float(_2947)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2966));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2966 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2947);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4468 = int(fa_shadows[25].x + 0.5);\n    if (_4468 < 1)\n    {\n        return 1.0;\n    }\n    bool _4477 = fa_shadows[29].y > 0.5;\n    float _4487 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4490;\n    if (_4477)\n    {\n        _4490 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4468 - 1;\n        _4490 = fa_shadow_split_at(param);\n    }\n    if (_4487 > _4490)\n    {\n        return 1.0;\n    }\n    int _4512 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4477)\n    {\n        int _4529 = int(fa_shadows[45].w + 0.5);\n        float _4544 = log2(max(((fa_shadows[45].x * _4487) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4549 = clamp(int(floor(_4544)), 0, _4529);\n        own = _4549;\n        if (((fa_shadows[25].y > 0.0) && (_4544 > 0.0)) && (_4549 < _4529))\n        {\n            t = clamp((fract(_4544) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4574 = (_4512 == 2) && (own < _4529);\n        wide = _4574;\n        int _4576;\n        if (_4574)\n        {\n            _4576 = min((own + 2), _4529);\n        }\n        else\n        {\n            _4576 = own;\n        }\n        m = _4576;\n        end = _4529 + 1;\n        tries = _4529 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4592 = _4468 > 1;\n        bool _4599;\n        if (_4592)\n        {\n            _4599 = _4487 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4599 = _4592;\n        }\n        if (_4599)\n        {\n            m = 1;\n        }\n        bool _4603 = _4468 > 2;\n        bool _4610;\n        if (_4603)\n        {\n            _4610 = _4487 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4610 = _4603;\n        }\n        if (_4610)\n        {\n            m = 2;\n        }\n        bool _4614 = _4468 > 3;\n        bool _4621;\n        if (_4614)\n        {\n            _4621 = _4487 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4621 = _4614;\n        }\n        if (_4621)\n        {\n            m = 3;\n        }\n        int _4625 = min(_4468, 4);\n        end = _4625;\n        tries = _4625;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4477)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4661 = clamp(dot(n, l), 0.0, 1.0);\n        float _4667 = sqrt(1.0 - (_4661 * _4661));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4667, min(_4667 / max(_4661, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4760;\n    int _4831;\n    float _4859;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4477)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4714 = fa_vsm_page_at(param_1, param_2);\n            float _4716 = _4714.w;\n            bool _4717 = _4716 >= 0.0;\n            has = _4717;\n            none = (_4716 > (-1.5)) && (!_4717);\n            if (_4717)\n            {\n                vec4 param_3 = _4714;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4737 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4737;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4753 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4753;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4760 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4760 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4512;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4760;\n            float _4802 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4802;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4831 = end;\n            }\n            else\n            {\n                _4831 = m + 1;\n            }\n            m = _4831;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4477)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4859 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4859 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4878 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4859, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4487 - (fa_shadow_split_at(param_29) - _4878)) / _4878, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4477)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4477)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4927 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4487 - (fa_shadows[24].x - _4927)) / _4927, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4948;\n        if ((found + 1) < _4468)\n        {\n            _4948 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4948 = 1.0;\n        }\n        s = mix(s, _4948, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5122 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5128;\n    if (_5122)\n    {\n        _5128 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5128 = _5122;\n    }\n    if (_5128)\n    {\n        float _5142 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5150 = vec4(fa_world_pos, 1.0);\n        float _5156 = dot(fa_mesh_fs_params[28], _5150);\n        if (_5156 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5175 = vec2(dot(fa_mesh_fs_params[26], _5150), dot(fa_mesh_fs_params[27], _5150)) / vec2(_5156);\n            float _5180 = (_5175.x * 0.5) + 0.5;\n            float _5184;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5184 = (_5175.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5184 = 0.5 - (_5175.y * 0.5);\n            }\n            bool _5200 = _5180 >= 0.0;\n            bool _5206;\n            if (_5200)\n            {\n                _5206 = _5180 < 1.0;\n            }\n            else\n            {\n                _5206 = _5200;\n            }\n            bool _5212;\n            if (_5206)\n            {\n                _5212 = _5184 >= 0.0;\n            }\n            else\n            {\n                _5212 = _5206;\n            }\n            bool _5218;\n            if (_5212)\n            {\n                _5218 = _5184 < 1.0;\n            }\n            else\n            {\n                _5218 = _5212;\n            }\n            if (_5218)\n            {\n                vec4 _5242 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5180, _5184) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5245 = _5242.w > 0.5;\n                bool _5261;\n                if (_5245)\n                {\n                    _5261 = abs(_5142 - _5242.x) <= (((0.00200000009499490261077880859375 * _5142) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5261 = _5245;\n                }\n                if (_5261)\n                {\n                    rt_hit = true;\n                    rt_vis = _5242.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5270 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5270)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5283 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5283;\n    }\n    if (rt_hit)\n    {\n        float _5288;\n        if (_5270)\n        {\n            _5288 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5288 = rt_vis;\n        }\n        return _5288;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5306 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5313 = texelFetch(fa_screen_tex_fa_shadow_smp, _5306, 0);\n    bool _5316 = _5313.w > 0.5;\n    bool _5326;\n    if (_5316)\n    {\n        _5326 = abs(d - _5313.x) <= tol;\n    }\n    else\n    {\n        _5326 = _5316;\n    }\n    if (_5326)\n    {\n        best = min(best, mod(floor(_5313.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5306;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3543 = int(face.y + 0.5);\n    int _3554 = 32 >> _3543;\n    int _3557 = 32 >> ((want < _3543) ? _3543 : want);\n    int n = _3557;\n    vec2 _3569 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3581 = ivec2(clamp(floor(_3569 * float(_3557)), vec2(0.0), vec2(float(_3557 - 1))));\n    ivec2 page = _3581;\n    int _3599 = (((((_3554 * _3554) - (_3557 * _3557)) * 4) / 3) + (_3581.y * _3557)) + _3581.x;\n    int param = int(face.x + 0.5) + (_3599 >> 2);\n    vec4 _3609 = fa_light_texel(param);\n    int _3612 = _3599 & 3;\n    float _3616;\n    if (_3612 == 0)\n    {\n        _3616 = _3609.x;\n    }\n    else\n    {\n        float _3624;\n        if (_3612 == 1)\n        {\n            _3624 = _3609.y;\n        }\n        else\n        {\n            float _3632;\n            if (_3612 == 2)\n            {\n                _3632 = _3609.z;\n            }\n            else\n            {\n                _3632 = _3609.w;\n            }\n            _3624 = _3632;\n        }\n        _3616 = _3624;\n    }\n    if (_3616 < 0.5)\n    {\n        return -1;\n    }\n    int _3651 = int(_3616 + 0.5);\n    int _3655 = (_3651 >> 14) & 15;\n    int _3657 = 32 >> _3655;\n    n = _3657;\n    float _3660 = float(_3657);\n    page = ivec2(clamp(floor(_3569 * _3660), vec2(0.0), vec2(float(_3657 - 1))));\n    int _3672 = (_3651 & 16383) - 1;\n    int _3677 = int(fa_shadows[44].w + 0.5);\n    float _3688 = ((2.0 * face.z) * q.z) / (_3660 * 128.0);\n    float _3693;\n    if (biases.y > 0.0)\n    {\n        _3693 = biases.y;\n    }\n    else\n    {\n        _3693 = 1.5 * _3688;\n    }\n    vec3 _3707 = q + (dq * _3693);\n    float _3715 = _3707.z;\n    int _3735 = _3672 / _3677;\n    vec2 _3745 = vec2(float(_3672 - (_3735 * _3677)), float(_3735)) * 136.0;\n    uv = ((_3745 + vec2(4.0)) + clamp(((((_3707.xy / vec2((2.0 * face.z) * max(_3715, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3745 + vec2(0.5)) / fa_shadows[46].xy, (_3745 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3775;\n    if (biases.x > 0.0)\n    {\n        _3775 = biases.x;\n    }\n    else\n    {\n        _3775 = 1.5 * _3688;\n    }\n    z = vec4(_3715 - (_3775 * (1.0 + (0.5 * biases.z))), _3688, (_3688 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3651 >> 18);\n    return _3655;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3809 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3816;\n    if (!_3809)\n    {\n        _3816 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3816 = _3809;\n    }\n    if (_3816)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3829 = fa_light_texel(param);\n    float _3830 = _3829.x;\n    if (_3830 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3839 = int(_3830 + 0.5);\n    int param_1 = _3839;\n    vec4 _3843 = fa_light_texel(param_1);\n    int param_2 = _3839 + 1;\n    vec4 _3848 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3851 = _3843.y;\n    if (_3851 > 0.0)\n    {\n        float _3868 = 1.0 - smoothstep(0.75 * _3851, _3851, length(world - fa_shadows[27].xyz));\n        fade = _3868;\n        if (_3868 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3876 = _3843.x;\n    bool _3877 = _3876 > 2.5;\n    int face = 0;\n    bool _3881 = _3876 > 3.5;\n    bool _3893;\n    if (!_3881)\n    {\n        bool _3886 = !_3877;\n        bool _3892;\n        if (_3886)\n        {\n            _3892 = _3876 > 1.5;\n        }\n        else\n        {\n            _3892 = _3886;\n        }\n        _3893 = _3892;\n    }\n    else\n    {\n        _3893 = _3881;\n    }\n    if (_3893)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3907 = clamp(dot(n, l), 0.0, 1.0);\n    float _3913 = sqrt(1.0 - (_3907 * _3907));\n    int _3918 = int(_3843.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3877)\n    {\n        int param_4 = _3839 + 2;\n        vec4 _3937 = fa_light_texel(param_4);\n        int param_5 = (_3839 + 3) + face;\n        vec4 _3944 = fa_light_texel(param_5);\n        if (_3944.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3955 = world - lpos;\n        vec3 axis;\n        if (_3881)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3955;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3913;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3839 + 4;\n            vec3 _3985 = fa_light_texel(param_12).xyz;\n            int param_13 = _3839 + 5;\n            vec3 _3991 = fa_light_texel(param_13).xyz;\n            int param_14 = _3839 + 6;\n            vec3 _3997 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3955, _3985), dot(_3955, _3991), dot(_3955, _3997));\n            vec3 _4017 = vec3(dot(n, _3985), dot(n, _3991), dot(n, _3997));\n            axis = _4017;\n            dq = _4017 * _3913;\n        }\n        planes = _3937.xy;\n        bool _4027 = q.z < _3937.x;\n        bool _4036;\n        if (!_4027)\n        {\n            _4036 = q.z > planes.y;\n        }\n        else\n        {\n            _4036 = _4027;\n        }\n        bool _4049;\n        if (!_4036)\n        {\n            _4049 = abs(q.x) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4049 = _4036;\n        }\n        bool _4062;\n        if (!_4049)\n        {\n            _4062 = abs(q.y) > (_3937.w * q.z);\n        }\n        else\n        {\n            _4062 = _4049;\n        }\n        if (_4062)\n        {\n            return 1.0;\n        }\n        float _4069 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3848.xy, min(sqrt(1.0 - (_4069 * _4069)) / max(abs(dot(n, _3955)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3944.xy, _3937.w, 0.0);\n        int _4142 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3937.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3848.z)), int(_3944.z + 0.5), 5);\n        own = _4142;\n        bool _4147 = (_3918 == 2) && (_4142 < 5);\n        wide = _4147;\n        tries = _4147 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4156 = (_3839 + 2) + (face * 6);\n        int param_15 = _4156;\n        int param_16 = _4156 + 1;\n        int param_17 = _4156 + 3;\n        vec4 _4170 = fa_light_texel(param_17);\n        int param_18 = _4156 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4156 + 5;\n        vec4 _4179 = fa_light_texel(param_19);\n        float _4191 = _4179.x * max(dot(_4170, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4208 = clamp(dot(n, _4170.xyz), -1.0, 1.0);\n        float _4227 = min(sqrt(1.0 - (_4208 * _4208)) / max(abs(dot(n, world - lpos)) / max(dot(_4170, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4230 = _3848.y;\n        float _4232;\n        if (_4230 > 0.0)\n        {\n            _4232 = _4230;\n        }\n        else\n        {\n            _4232 = 1.5 * _4191;\n        }\n        vec4 _4252 = vec4(world + (n * (_4232 * _3913)), 1.0);\n        float _4256 = dot(_4170, _4252);\n        if (_4256 < _4179.y)\n        {\n            return 1.0;\n        }\n        vec2 _4273 = vec2(dot(fa_light_texel(param_15), _4252), dot(fa_light_texel(param_16), _4252)) / vec2(_4256);\n        uv = _4273;\n        bool _4278 = _4273.x < rect.x;\n        bool _4287;\n        if (!_4278)\n        {\n            _4287 = uv.x > rect.z;\n        }\n        else\n        {\n            _4287 = _4278;\n        }\n        bool _4296;\n        if (!_4287)\n        {\n            _4296 = uv.y < rect.y;\n        }\n        else\n        {\n            _4296 = _4287;\n        }\n        bool _4305;\n        if (!_4296)\n        {\n            _4305 = uv.y > rect.w;\n        }\n        else\n        {\n            _4305 = _4296;\n        }\n        if (_4305)\n        {\n            return 1.0;\n        }\n        float _4311 = _3848.x;\n        float _4313;\n        if (_4311 > 0.0)\n        {\n            _4313 = _4311;\n        }\n        else\n        {\n            _4313 = 1.5 * _4191;\n        }\n        z = vec4(_4256 - (_4313 * (1.0 + (0.5 * _4227))), _4191, (_4191 * min(_4227, 3.0)) * 0.5, 0.0);\n        planes = _4179.yz;\n    }\n    float s = -1.0;\n    int _4353;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4385;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3877)\n        {\n            if (wide)\n            {\n                _4353 = min((own + 2), 5);\n            }\n            else\n            {\n                _4353 = own;\n            }\n            int param_20 = _4353;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4374 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4374;\n            if (_4374 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4385 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4385 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3918;\n        float param_37 = _3843.w;\n        float param_38 = _4385;\n        float _4428 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4428 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4428;\n        if (_3877)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4448;\n    if (s < 0.0)\n    {\n        _4448 = 1.0;\n    }\n    else\n    {\n        _4448 = mix(1.0, s, fade);\n    }\n    return _4448;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5690 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5696;\n    if (_5690)\n    {\n        _5696 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5696 = _5690;\n    }\n    bool _5702;\n    if (_5696)\n    {\n        _5702 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5702 = _5696;\n    }\n    if (_5702)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5714 = fa_light_texel(param);\n        float _5715 = _5714.z;\n        if (_5715 > 0.5)\n        {\n            traced = true;\n            float _5728 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5733 = fa_rt_slope;\n            float _5734 = ((0.00200000009499490261077880859375 * _5728) + 0.00999999977648258209228515625) + _5733;\n            vec4 _5740 = vec4(world, 1.0);\n            float _5745 = dot(fa_mesh_fs_params[28], _5740);\n            if (_5745 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5762 = vec2(dot(fa_mesh_fs_params[26], _5740), dot(fa_mesh_fs_params[27], _5740)) / vec2(_5745);\n                float _5767 = (_5762.x * 0.5) + 0.5;\n                float _5771;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5771 = (_5762.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5771 = 0.5 - (_5762.y * 0.5);\n                }\n                bool _5787 = _5767 >= 0.0;\n                bool _5793;\n                if (_5787)\n                {\n                    _5793 = _5767 < 1.0;\n                }\n                else\n                {\n                    _5793 = _5787;\n                }\n                bool _5799;\n                if (_5793)\n                {\n                    _5799 = _5771 >= 0.0;\n                }\n                else\n                {\n                    _5799 = _5793;\n                }\n                bool _5805;\n                if (_5799)\n                {\n                    _5805 = _5771 < 1.0;\n                }\n                else\n                {\n                    _5805 = _5799;\n                }\n                if (_5805)\n                {\n                    ivec2 _5812 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5823 = clamp(ivec2(vec2(_5767, _5771) * fa_mesh_fs_params[24].zw), ivec2(0), _5812 - ivec2(1));\n                    float _5827;\n                    if (_5715 < 1.5)\n                    {\n                        _5827 = 1.0;\n                    }\n                    else\n                    {\n                        _5827 = (_5715 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5842 = texelFetch(fa_screen_tex_fa_shadow_smp, _5823, 0);\n                    bool _5845 = _5842.w > 0.5;\n                    bool _5855;\n                    if (_5845)\n                    {\n                        _5855 = abs(_5728 - _5842.x) <= _5734;\n                    }\n                    else\n                    {\n                        _5855 = _5845;\n                    }\n                    if (_5855)\n                    {\n                        best = mod(floor(_5842.z / _5827), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5823;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5823 + ivec2(-1);\n                        ivec2 param_2 = _5812;\n                        float param_3 = _5728;\n                        float param_4 = _5734;\n                        float param_5 = _5827;\n                        float param_6 = best;\n                        float _5880 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5880;\n                        ivec2 param_7 = _5823 + ivec2(0, -1);\n                        ivec2 param_8 = _5812;\n                        float param_9 = _5728;\n                        float param_10 = _5734;\n                        float param_11 = _5827;\n                        float param_12 = _5880;\n                        float _5894 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5894;\n                        ivec2 param_13 = _5823 + ivec2(1, -1);\n                        ivec2 param_14 = _5812;\n                        float param_15 = _5728;\n                        float param_16 = _5734;\n                        float param_17 = _5827;\n                        float param_18 = _5894;\n                        float _5908 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5908;\n                        ivec2 param_19 = _5823 + ivec2(-1, 0);\n                        ivec2 param_20 = _5812;\n                        float param_21 = _5728;\n                        float param_22 = _5734;\n                        float param_23 = _5827;\n                        float param_24 = _5908;\n                        float _5922 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5922;\n                        ivec2 param_25 = _5823 + ivec2(1, 0);\n                        ivec2 param_26 = _5812;\n                        float param_27 = _5728;\n                        float param_28 = _5734;\n                        float param_29 = _5827;\n                        float param_30 = _5922;\n                        float _5936 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5936;\n                        ivec2 param_31 = _5823 + ivec2(-1, 1);\n                        ivec2 param_32 = _5812;\n                        float param_33 = _5728;\n                        float param_34 = _5734;\n                        float param_35 = _5827;\n                        float param_36 = _5936;\n                        float _5950 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5950;\n                        ivec2 param_37 = _5823 + ivec2(0, 1);\n                        ivec2 param_38 = _5812;\n                        float param_39 = _5728;\n                        float param_40 = _5734;\n                        float param_41 = _5827;\n                        float param_42 = _5950;\n                        float _5964 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5964;\n                        ivec2 param_43 = _5823 + ivec2(1);\n                        ivec2 param_44 = _5812;\n                        float param_45 = _5728;\n                        float param_46 = _5734;\n                        float param_47 = _5827;\n                        float param_48 = _5964;\n                        float _5978 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5978;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5981 = !traced;\n    bool _5988;\n    if (!_5981)\n    {\n        _5988 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _5988 = _5981;\n    }\n    if (_5988)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _6001 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _6001;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8132 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8139;\n    if (!_8132)\n    {\n        _8139 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8139 = _8132;\n    }\n    if (_8139)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8152 = fa_light_texel(param);\n    float _8153 = _8152.y;\n    float len = _8153;\n    if (_8153 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8163 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8171;\n    if (_8163)\n    {\n        _8171 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8171 = _8163;\n    }\n    vec4 _8172;\n    if (_8171)\n    {\n        _8172 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8172 = fa_mesh_fs_params[0];\n    }\n    float _8183 = length(world - _8172.xyz);\n    float _8192 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8183);\n    if (_8192 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8198 = len;\n    float _8201 = min(_8198, 0.89999997615814208984375 * dist);\n    len = _8201;\n    float _8206 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8183);\n    float _8211 = _8206 + (0.5 * _8201);\n    vec3 _8217 = world + (gn * _8206);\n    float _8219 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8280;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8234 = (float(k) + _8219) * 0.083333335816860198974609375;\n        vec3 _8242 = _8217 + (l * (_8234 * len));\n        vec4 _8248 = vec4(_8242, 1.0);\n        float _8253 = dot(fa_mesh_fs_params[28], _8248);\n        if (_8253 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8271 = vec2(dot(fa_mesh_fs_params[26], _8248), dot(fa_mesh_fs_params[27], _8248)) / vec2(_8253);\n        float _8275 = _8271.x * 0.5;\n        float _8276 = _8275 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8280 = (_8271.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8280 = 0.5 - (_8271.y * 0.5);\n        }\n        bool _8296 = _8276 < 0.0;\n        bool _8303;\n        if (!_8296)\n        {\n            _8303 = _8276 >= 1.0;\n        }\n        else\n        {\n            _8303 = _8296;\n        }\n        bool _8310;\n        if (!_8303)\n        {\n            _8310 = _8280 < 0.0;\n        }\n        else\n        {\n            _8310 = _8303;\n        }\n        bool _8317;\n        if (!_8310)\n        {\n            _8317 = _8280 >= 1.0;\n        }\n        else\n        {\n            _8317 = _8310;\n        }\n        if (_8317)\n        {\n            break;\n        }\n        vec4 _8341 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8276, _8280) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8341.w < 0.5)\n        {\n            continue;\n        }\n        float _8359 = (dot(fa_mesh_fs_params[29].xyz, _8242) + fa_mesh_fs_params[29].w) - _8341.x;\n        if ((_8359 > _8206) && (_8359 < _8211))\n        {\n            occ = max(occ, (1.0 - (_8234 * _8234)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8276, 0.5 - _8275), min(_8280, 1.0 - _8280))));\n        }\n    }\n    return 1.0 - (occ * _8192);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9057 = fa_baked_keep(param);\n    if (_9057 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9083 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _15868 = _9083.color;\n    float _15869 = _9083.attenuation;\n    float _15870 = _9083.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9087 = shadow_always || fa_light_is_area;\n    bool _9094;\n    if (!_9087)\n    {\n        _9094 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9094 = _9087;\n    }\n    bool _9103;\n    if (!_9094)\n    {\n        _9103 = dot(seen, _9083.direction) > 0.0;\n    }\n    else\n    {\n        _9103 = _9094;\n    }\n    bool _9112;\n    if (!_9103)\n    {\n        _9112 = dot(coat, _9083.direction) > 0.0;\n    }\n    else\n    {\n        _9112 = _9103;\n    }\n    bool _9119;\n    if (_9112)\n    {\n        _9119 = _9083.type == 0;\n    }\n    else\n    {\n        _9119 = _9112;\n    }\n    if (_9119 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9083.direction;\n        float _9130 = fa_shadow_factor(param_5, param_6);\n        _15870 = _9130;\n        _15868 = (_15868 * _9130) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9147;\n        if (_9112)\n        {\n            _9147 = _9083.type != 0;\n        }\n        else\n        {\n            _9147 = _9112;\n        }\n        bool _9153;\n        if (_9147)\n        {\n            _9153 = _15869 > 0.0;\n        }\n        else\n        {\n            _9153 = _9147;\n        }\n        if (_9153)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9083.direction;\n            float _9172 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _15870 = _9172;\n            _15868 = (_15868 * _9172) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9191;\n    if (_9112)\n    {\n        _9191 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9191 = _9112;\n    }\n    bool _9197;\n    if (_9191)\n    {\n        _9197 = _15869 > 0.0;\n    }\n    else\n    {\n        _9197 = _9191;\n    }\n    if (_9197)\n    {\n        float _9204;\n        if (_9083.type == 0)\n        {\n            _9204 = 1000000000.0;\n        }\n        else\n        {\n            _9204 = _9083._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9083.direction;\n        float param_18 = _9204;\n        float _9222 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _15870 *= _9222;\n        _15868 *= _9222;\n    }\n    float _9235 = _15869;\n    float _9236 = _9235 * _9057;\n    _15869 = _9236;\n    vec3 _9240 = _15868;\n    vec3 _9241 = _9240 * _9057;\n    _15868 = _9241;\n    return LightSample(_9083.direction, _9241, _9236, _15870, _9083._distance, _9083.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9312 = v - (n * dot(v, n));\n    vec3 t = _9312;\n    float _9316 = dot(_9312, _9312);\n    float l2 = _9316;\n    if (_9316 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9326;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9326 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9326 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9326;\n        l2 = dot(_9326, _9326);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9713;\n    if ((j == 0) || (j == 7))\n    {\n        _9713 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9723;\n        if ((j == 3) || (j == 4))\n        {\n            _9723 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9723 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9713 = _9723;\n    }\n    float _9744;\n    if ((j == 1) || (j == 2))\n    {\n        _9744 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9753;\n        if ((j == 5) || (j == 6))\n        {\n            _9753 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9753 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9744 = _9753;\n    }\n    return (pc + (ex * _9713)) + (ey * _9744);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9361 = dot(a, a);\n    float _9365 = dot(b, b);\n    if ((_9361 < 1.0000000195414813782625560981111e-24) || (_9365 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9379 = a * inversesqrt(_9361);\n    vec3 _9384 = b * inversesqrt(_9365);\n    float _9388 = dot(_9379, _9384);\n    float _9391 = abs(_9388);\n    float g = (((((((((((0.0416471660137176513671875 * _9391) - 0.1924748718738555908203125) * _9391) + 0.4179156124591827392578125) * _9391) - 0.616057217121124267578125) * _9391) + 0.777722418308258056640625) * _9391) - 0.999542415142059326171875) * _9391) + 1.570791721343994140625;\n    if (_9388 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9388 * _9388), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9379, _9384) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9448 = a.z > 0.0;\n    bool _9452 = b.z > 0.0;\n    if (_9448 && _9452)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9448 != _9452)\n        {\n            vec3 _9487 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9487.z = 0.0;\n            if (_9448)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9487;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9487;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9487;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9487;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9536 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9562 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9588 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9614 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9536;\n    vec3 param_1 = _9562;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9562;\n    vec3 param_7 = _9588;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9588;\n    vec3 param_13 = _9614;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9614;\n    vec3 param_19 = _9536;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9782 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9800;\n    for (int k = 0; k < (2 * _9782); k++)\n    {\n        bool _9797 = k >= _9782;\n        if (_9797)\n        {\n            _9800 = k - _9782;\n        }\n        else\n        {\n            _9800 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9782 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9846 = 2 * _9800;\n            int param_4 = _9846 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9846 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9846 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9883 = bvec4(_9797);\n        vec4 param_16 = vec4(_9883.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9883.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9883.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9883.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9894 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9797)\n        {\n            vec2 _16201 = sum;\n            _16201.y = _16201.y + _9894;\n            sum = _16201;\n        }\n        else\n        {\n            vec2 _16204 = sum;\n            _16204.x = _16204.x + _9894;\n            sum = _16204;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9918 = fa_light_base(param);\n    int param_1 = _9918;\n    int param_2 = _9918 + 1;\n    int param_3 = _9918 + 2;\n    int param_4 = _9918 + 4;\n    vec4 _9940 = fa_light_texel(param_4);\n    int param_5 = _9918 + 5;\n    vec4 _9945 = fa_light_texel(param_5);\n    int param_6 = _9918 + 6;\n    vec4 _9950 = fa_light_texel(param_6);\n    float _9951 = _9950.w;\n    vec3 _9956 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9958 = _9951 < 1.5;\n    bool _9965;\n    if (_9958)\n    {\n        _9965 = dot(normalize(fa_light_texel(param_3).xyz), _9956) >= 0.0;\n    }\n    else\n    {\n        _9965 = _9958;\n    }\n    if (_9965)\n    {\n        return vec3(0.0);\n    }\n    bool _9974 = (_9951 > 0.5) && _9958;\n    float _9978 = _9974 ? 1.0539000034332275390625 : 1.0;\n    vec3 _9981 = _9940.xyz;\n    float _9983 = _9940.w;\n    vec3 _9989 = _9945.xyz;\n    float _9991 = _9945.w;\n    vec3 up = _9989 * (_9991 * _9978);\n    float _9997;\n    if (_9974)\n    {\n        _9997 = (3.1415927410125732421875 * _9983) * _9983;\n    }\n    else\n    {\n        _9997 = (4.0 * _9983) * _9991;\n    }\n    if (_9951 > 1.5)\n    {\n        vec3 _10023 = cross(_9981, -_9956);\n        vec3 perp = _10023;\n        float _10027 = dot(_10023, _10023);\n        vec3 _10030;\n        if (_10027 > 1.0000000133514319600180897396058e-10)\n        {\n            _10030 = perp * inversesqrt(_10027);\n        }\n        else\n        {\n            _10030 = _9989;\n        }\n        perp = _10030;\n        up = _10030 * _9991;\n    }\n    float _10051 = max(_9997, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10061 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10061;\n    vec3 param_10 = n;\n    vec3 param_11 = _9956;\n    vec3 param_12 = _10061;\n    vec3 param_13 = n;\n    vec3 param_14 = _9981 * (_9983 * _9978);\n    vec3 param_15 = _10061;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10092 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10092;\n    vec2 param_21 = _10092 + vec2(64.0, 0.0);\n    vec4 _10102 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9951;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10114 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10114.x) + (((f0 * _10102.x) + ((vec3(f90) - f0) * _10102.y)) * _10114.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9956, _9956)) + _10051) / _10051) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7743 = 1.0 / alpha;\n    return ((2.0 + _7743) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7743)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7778 = max(dot(L.nc, l), 0.0);\n    float _7784 = max(dot(L.nc, h), 0.0);\n    float _7793 = ((_7784 * _7784) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7793) * _7793)) * (0.5 / max(mix((2.0 * _7778) * L.coat_ndv, _7778 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7778)) * _7778;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10151;\n    if (L.sheen_on)\n    {\n        _10151 = L.sheen_scale;\n    }\n    else\n    {\n        _10151 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10151);\n    vec3 _10164 = normalize(l + v);\n    int param = li;\n    vec3 _10175 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10184 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10164), 0.0);\n        float param_3 = _10184;\n        float param_4 = ndv;\n        result += ((L.sheen * _10175) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10184)) * _10184) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10164;\n        float param_8 = max(dot(v, _10164), 0.0);\n        result += (_10175 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7646 = tdh / at;\n    float _7650 = bdh / ab;\n    float _7662 = ((_7646 * _7646) + (_7650 * _7650)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7662) * _7662);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7846 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7850 = max(_7846 * 0.25, 1.0);\n    float _7872 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7876 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7872) * pow(sqrt(max(1.0 - (_7872 * _7872), 0.0)), _7846)) * (_7846 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7876) * pow(sqrt(max(1.0 - (_7876 * _7876), 0.0)), _7850)) * (_7850 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7923 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7936 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8002 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8002) * _8002);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7936 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7923);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7936;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7936 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7923, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7923));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5348 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5355 = texelFetch(fa_screen_tex_fa_shadow_smp, _5348, 0);\n    float _5361 = abs(d - _5355.x);\n    if ((_5355.w > 0.5) && (_5361 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5361;\n        fa_rt_many_px = _5348;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5378 = vec4(world, 1.0);\n    vec2 _5397 = vec2(dot(fa_mesh_fs_params[26], _5378), dot(fa_mesh_fs_params[27], _5378)) / vec2(max(dot(fa_mesh_fs_params[28], _5378), 9.9999997473787516355514526367188e-05));\n    float _5406;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5406 = (_5397.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5406 = 0.5 - (_5397.y * 0.5);\n    }\n    ivec2 _5424 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5435 = clamp(ivec2(vec2((_5397.x * 0.5) + 0.5, _5406) * fa_mesh_fs_params[24].zw), ivec2(0), _5424 - ivec2(1));\n    float _5444 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5435;\n    ivec2 param_1 = _5424;\n    float param_2 = _5444;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5444)))\n    {\n        ivec2 param_3 = _5435 + ivec2(-1, 0);\n        ivec2 param_4 = _5424;\n        float param_5 = _5444;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5435 + ivec2(1, 0);\n        ivec2 param_7 = _5424;\n        float param_8 = _5444;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5435 + ivec2(0, -1);\n        ivec2 param_10 = _5424;\n        float param_11 = _5444;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5435 + ivec2(0, 1);\n        ivec2 param_13 = _5424;\n        float param_14 = _5444;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5435 + ivec2(-1);\n        ivec2 param_16 = _5424;\n        float param_17 = _5444;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5435 + ivec2(1, -1);\n        ivec2 param_19 = _5424;\n        float param_20 = _5444;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5435 + ivec2(-1, 1);\n        ivec2 param_22 = _5424;\n        float param_23 = _5444;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5435 + ivec2(1);\n        ivec2 param_25 = _5424;\n        float param_26 = _5444;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5435 + ivec2(-2, 0);\n        ivec2 param_28 = _5424;\n        float param_29 = _5444;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5435 + ivec2(2, 0);\n        ivec2 param_31 = _5424;\n        float param_32 = _5444;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5435 + ivec2(0, -2);\n        ivec2 param_34 = _5424;\n        float param_35 = _5444;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5435 + ivec2(0, 2);\n        ivec2 param_37 = _5424;\n        float param_38 = _5444;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5435 + ivec2(-2);\n        ivec2 param_40 = _5424;\n        float param_41 = _5444;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5435 + ivec2(2, -2);\n        ivec2 param_43 = _5424;\n        float param_44 = _5444;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5435 + ivec2(-2, 2);\n        ivec2 param_46 = _5424;\n        float param_47 = _5444;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5435 + ivec2(2);\n        ivec2 param_49 = _5424;\n        float param_50 = _5444;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5435 + ivec2(-3, 0);\n        ivec2 param_52 = _5424;\n        float param_53 = _5444;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5435 + ivec2(3, 0);\n        ivec2 param_55 = _5424;\n        float param_56 = _5444;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5435 + ivec2(0, -3);\n        ivec2 param_58 = _5424;\n        float param_59 = _5444;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5435 + ivec2(0, 3);\n        ivec2 param_61 = _5424;\n        float param_62 = _5444;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5658 = _5424.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5658, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5658, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6911 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6914 = _6911.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6914 * _6914, exp2((-9.27999973297119140625) * ndv)) * _6914) + _6911.y)) + _6911.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6346 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6353 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6360 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6366 = dot(bx.xyz, d);\n    float _6370 = dot(by.xyz, d);\n    float _6374 = dot(bz.xyz, d);\n    float _6380;\n    if (_6366 > 9.9999999747524270787835121154785e-07)\n    {\n        _6380 = (1.0 - _6346) / _6366;\n    }\n    else\n    {\n        float _6394;\n        if (_6366 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6394 = ((-1.0) - _6346) / _6366;\n        }\n        else\n        {\n            _6394 = 1000000015047466219876688855040.0;\n        }\n        _6380 = _6394;\n    }\n    float tx = _6380;\n    float _6411;\n    if (_6370 > 9.9999999747524270787835121154785e-07)\n    {\n        _6411 = (1.0 - _6353) / _6370;\n    }\n    else\n    {\n        float _6424;\n        if (_6370 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6424 = ((-1.0) - _6353) / _6370;\n        }\n        else\n        {\n            _6424 = 1000000015047466219876688855040.0;\n        }\n        _6411 = _6424;\n    }\n    float ty = _6411;\n    float _6440;\n    if (_6374 > 9.9999999747524270787835121154785e-07)\n    {\n        _6440 = (1.0 - _6360) / _6374;\n    }\n    else\n    {\n        float _6453;\n        if (_6374 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6453 = ((-1.0) - _6360) / _6374;\n        }\n        else\n        {\n            _6453 = 1000000015047466219876688855040.0;\n        }\n        _6440 = _6453;\n    }\n    float _6465 = tx;\n    float _6468 = (_6465 > 0.0) ? _6465 : 1000000015047466219876688855040.0;\n    tx = _6468;\n    float _6469 = ty;\n    float _6472 = (_6469 > 0.0) ? _6469 : 1000000015047466219876688855040.0;\n    ty = _6472;\n    float _6482 = min(_6468, min(_6472, (_6440 > 0.0) ? _6440 : 1000000015047466219876688855040.0));\n    if (_6482 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6498 = (fa_world_pos + (d * _6482)) - posw.xyz;\n    vec3 _6503;\n    if (dot(_6498, _6498) > 1.0000000133514319600180897396058e-10)\n    {\n        _6503 = normalize(_6498);\n    }\n    else\n    {\n        _6503 = d;\n    }\n    return _6503;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6179;\n    if (lv == 0)\n    {\n        _6179 = 0.0;\n    }\n    else\n    {\n        _6179 = res + 2.0;\n    }\n    float _6189;\n    if (lv == 0)\n    {\n        _6189 = 0.0;\n    }\n    else\n    {\n        _6189 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6179, _6189)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6235;\n    if (res > 64.5)\n    {\n        _6235 = 5.0;\n    }\n    else\n    {\n        _6235 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6250 = clamp(rough, 0.0, 1.0) * (_6235 - 1.0);\n    int _6257 = int(min(floor(_6250), _6235 - 2.0));\n    float _6262 = _6250 - float(_6257);\n    vec3 param = d;\n    vec2 _6266 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6257;\n    vec2 param_4 = _6266;\n    vec3 _6276 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6262 < 0.00200000009499490261077880859375)\n    {\n        return _6276;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6257 + 1;\n    vec2 param_8 = _6266;\n    return mix(_6276, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6262));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6529 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6533 = _6529 > 0.0005000000237487256526947021484375;\n    bool _6539;\n    if (_6533)\n    {\n        _6539 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6539 = _6533;\n    }\n    if (_6539)\n    {\n        float _6545 = rough * rough;\n        float _6574 = 0.60000002384185791015625 * _6545;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6545)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6574, 0.0500000007450580596923828125 + _6574, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6545 * 0.60000002384185791015625)) * _6529;\n    }\n    vec4 _6638;\n    vec4 _6659;\n    vec4 _6673;\n    vec4 _6687;\n    vec4 _6701;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6529;\n        bool _6628;\n        if (_6533)\n        {\n            _6628 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6628 = _6533;\n        }\n        bool run = _6628;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6638 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6638 = fa_mesh_fs_params[47];\n            }\n            origin = _6638.xy;\n            res = _6638.z;\n            wgt = _6638.w;\n            run = _6638.w > 0.0;\n            if (t == 1)\n            {\n                _6659 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6659 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6673 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6673 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6687 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6687 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6701 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6701 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6659;\n                vec4 param_2 = _6673;\n                vec4 param_3 = _6687;\n                vec4 param_4 = _6701;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7466 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7466, _7466) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7466), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7494;\n            if (L.aniso >= 0.0)\n            {\n                _7494 = L.b;\n            }\n            else\n            {\n                _7494 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7494, v), _7494), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7525 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7525.x) + (vec3(L.f90) * _7525.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7595 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7595.x) + _7595.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14118 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14118 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14118);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8462 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8466 = fa_xm_origin(param_1);\n    vec2 _8472 = (uv * _8462) - vec2(0.5);\n    vec2 _8475 = fract(_8472);\n    vec2 _8478 = floor(_8472);\n    vec2 param_2 = _8462;\n    vec2 param_3 = _8466;\n    vec2 param_4 = _8478;\n    vec2 param_5 = _8462;\n    vec2 param_6 = _8466;\n    vec2 param_7 = _8478 + vec2(1.0, 0.0);\n    vec2 param_8 = _8462;\n    vec2 param_9 = _8466;\n    vec2 param_10 = _8478 + vec2(0.0, 1.0);\n    vec2 param_11 = _8462;\n    vec2 param_12 = _8466;\n    vec2 param_13 = _8478 + vec2(1.0);\n    vec3 _8520 = vec3(_8475.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8520), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8520), vec3(_8475.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8539 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8543 = clamp(lod, 0.0, _8539);\n    int _8547 = int(floor(_8543));\n    int param = _8547;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8557 = float(_8547);\n    float _8558 = _8543 - _8557;\n    bool _8560 = _8558 > 0.001000000047497451305389404296875;\n    bool _8567;\n    if (_8560)\n    {\n        _8567 = _8557 < _8539;\n    }\n    else\n    {\n        _8567 = _8560;\n    }\n    if (_8567)\n    {\n        int param_2 = _8547 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8558));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8593 = fa_env_brdf(param, param_1);\n    vec3 _8617 = ((vec3(1.0) - clamp((f0 * _8593.x) + (vec3(f90) * _8593.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8617;\n    float _8623 = max(s.thickness, 0.0);\n    bool _8628 = _8623 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8628)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8623);\n    }\n    bool _8653 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8659;\n    if (_8653)\n    {\n        _8659 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8659 = _8653;\n    }\n    bool _8666;\n    if (!_8659)\n    {\n        _8666 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8666 = _8659;\n    }\n    if (_8666)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8681 = vec4(fa_world_pos, 1.0);\n    float _8686 = dot(fa_mesh_fs_params[28], _8681);\n    vec2 uv0 = vec2(0.5);\n    if (_8686 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8704 = vec2(dot(fa_mesh_fs_params[26], _8681), dot(fa_mesh_fs_params[27], _8681)) / vec2(_8686);\n        float _8712;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8712 = (_8704.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8712 = 0.5 - (_8704.y * 0.5);\n        }\n        uv0 = vec2((_8704.x * 0.5) + 0.5, _8712);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8733 = fa_xm_size(param_2);\n        vec2 _8741 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8733);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8741), 0).w > 0.5)\n        {\n            int _8761 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8783 = abs(dx) > _8761;\n                    bool _8791;\n                    if (!_8783)\n                    {\n                        _8791 = abs(dy) > _8761;\n                    }\n                    else\n                    {\n                        _8791 = _8783;\n                    }\n                    if (_8791)\n                    {\n                        continue;\n                    }\n                    vec4 _8812 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8741 + vec2(float(dx), float(dy)), vec2(0.0), _8733 - vec2(1.0))), 0);\n                    if (_8812.w > 0.5)\n                    {\n                        acc += _8812.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8617 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8628)\n    {\n        vec4 _8860 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8623), 1.0);\n        float _8865 = dot(fa_mesh_fs_params[28], _8860);\n        uv = vec2(0.5);\n        if (_8865 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8882 = vec2(dot(fa_mesh_fs_params[26], _8860), dot(fa_mesh_fs_params[27], _8860)) / vec2(_8865);\n            float _8890;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8890 = (_8882.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8890 = 0.5 - (_8882.y * 0.5);\n            }\n            uv = vec2((_8882.x * 0.5) + 0.5, _8890);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _4992 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _4995;\n            if (_4992 == 0)\n            {\n                _4995 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5003;\n                if (_4992 == 1)\n                {\n                    _5003 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5011;\n                    if (_4992 == 2)\n                    {\n                        _5011 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5019;\n                        if (_4992 == 3)\n                        {\n                            _5019 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5029 = bvec3(_4992 == 4);\n                            _5019 = vec3(_5029.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5029.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5029.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5011 = _5019;\n                    }\n                    _5003 = _5011;\n                }\n                _4995 = _5003;\n            }\n            paint = mix(_4995, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5051 = int(fa_shadows[25].x + 0.5);\n    float _5061 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5064 = _5051 > 0;\n    bool _5073;\n    if (_5064)\n    {\n        int param = _5051 - 1;\n        _5073 = _5061 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5073 = _5064;\n    }\n    if (_5073)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5077 = _5051 > 1;\n        bool _5084;\n        if (_5077)\n        {\n            _5084 = _5061 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5084 = _5077;\n        }\n        if (_5084)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5088 = _5051 > 2;\n        bool _5095;\n        if (_5088)\n        {\n            _5095 = _5061 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5095 = _5088;\n        }\n        if (_5095)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5099 = _5051 > 3;\n        bool _5106;\n        if (_5099)\n        {\n            _5106 = _5061 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5106 = _5099;\n        }\n        if (_5106)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14170 = int(fa_pv_info.x + 0.5);\n    vec3 _14174;\n    if (_14170 == 0)\n    {\n        _14174 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14181;\n        if (_14170 == 1)\n        {\n            _14181 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14191 = bvec3(_14170 == 2);\n            _14181 = vec3(_14191.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14191.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14191.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14174 = _14181;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14174 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10717 = ivec2(frag) & ivec2(3);\n    int _10720 = _10717.x;\n    int _10723 = _10717.y;\n    int _10724 = _10723 & 1;\n    int _10737 = _10723 >> 1;\n    return (float((4 * ((2 * ((_10720 & 1) ^ _10724)) + _10724)) + ((2 * ((_10720 >> 1) ^ _10737)) + _10737)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10760 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10760)\n    {\n        vec3 param = c;\n        vec3 _10765 = fa_linear_to_srgb(param);\n        c = _10765;\n    }\n    float _10770 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10775;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10785;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10785 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10785 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10785, 0.0);\n        _10775 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10775 = 0.5;\n    }\n    c = floor((c * _10770) + vec3(_10775)) / vec3(_10770);\n    if (_10760)\n    {\n        vec3 param_2 = c;\n        vec3 _10815 = fa_srgb_to_linear(param_2);\n        c = _10815;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _15389 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _15389 = -_15389;\n    }\n    vec2 param = fa_uv;\n    vec2 _14423 = fa_retro_uv(param);\n    bool _14430 = fa_mesh_fs_params[71].x > 0.0;\n    bool _14438;\n    if (_14430)\n    {\n        _14438 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _14438 = _14430;\n    }\n    vec4 _14439;\n    if (_14438)\n    {\n        _14439 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _14439 = fa_mesh_fs_params[0];\n    }\n    vec3 _14451 = normalize(_14439.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing);\n    Surface _14459 = fa_standard_surface(param_2);\n    vec3 _15420 = _14459.albedo;\n    float _15421 = _14459.alpha;\n    vec3 _15422 = _14459.normal;\n    float _15423 = _14459.metallic;\n    float _15424 = _14459.roughness;\n    float _15425 = _14459.occlusion;\n    vec3 _15426 = _14459.emission;\n    float _15427 = _14459.clearcoat;\n    float _15428 = _14459.clearcoat_roughness;\n    vec3 _15429 = _14459.sheen_color;\n    float _15430 = _14459.sheen_roughness;\n    float _15431 = _14459.anisotropy;\n    float _15432 = _14459.anisotropy_rotation;\n    float _15433 = _14459.specular;\n    float _15434 = _14459.ior;\n    vec3 _15435 = _14459.specular_color;\n    float _15436 = _14459.transmission;\n    float _15437 = _14459.thickness;\n    vec3 _15438 = _14459.attenuation_color;\n    float _15439 = _14459.attenuation_distance;\n    float _15440 = _14459.hair;\n    float _15441 = _14459.hair_shift;\n    float _15442 = _14459.hair_secondary_shift;\n    vec3 _15443 = _14459.hair_secondary_color;\n    float _15444 = _14459.hair_wrap;\n    vec2 _15445 = _14459.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing);\n    Surface param_4 = _14459;\n    surface(param_3, param_4);\n    _15420 = param_4.albedo;\n    _15421 = param_4.alpha;\n    _15422 = param_4.normal;\n    _15423 = param_4.metallic;\n    _15424 = param_4.roughness;\n    _15425 = param_4.occlusion;\n    _15426 = param_4.emission;\n    _15427 = param_4.clearcoat;\n    _15428 = param_4.clearcoat_roughness;\n    _15429 = param_4.sheen_color;\n    _15430 = param_4.sheen_roughness;\n    _15431 = param_4.anisotropy;\n    _15432 = param_4.anisotropy_rotation;\n    _15433 = param_4.specular;\n    _15434 = param_4.ior;\n    _15435 = param_4.specular_color;\n    _15436 = param_4.transmission;\n    _15437 = param_4.thickness;\n    _15438 = param_4.attenuation_color;\n    _15439 = param_4.attenuation_distance;\n    _15440 = param_4.hair;\n    _15441 = param_4.hair_shift;\n    _15442 = param_4.hair_secondary_shift;\n    _15443 = param_4.hair_secondary_color;\n    _15444 = param_4.hair_wrap;\n    _15445 = param_4.hair_flow;\n    vec3 param_5 = fa_world_pos;\n    vec3 param_6 = _15389;\n    vec3 param_7 = param_4.albedo;\n    vec3 param_8 = param_4.normal;\n    fa_apply_decals(param_5, param_6, param_7, param_8);\n    _15420 = param_7;\n    _15422 = param_8;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_9 = Surface(_15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445);\n        vec3 param_10 = _15389;\n        fa_apply_weather(param_9, param_10);\n        _15420 = param_9.albedo;\n        _15421 = param_9.alpha;\n        _15422 = param_9.normal;\n        _15423 = param_9.metallic;\n        _15424 = param_9.roughness;\n        _15425 = param_9.occlusion;\n        _15426 = param_9.emission;\n        _15427 = param_9.clearcoat;\n        _15428 = param_9.clearcoat_roughness;\n        _15429 = param_9.sheen_color;\n        _15430 = param_9.sheen_roughness;\n        _15431 = param_9.anisotropy;\n        _15432 = param_9.anisotropy_rotation;\n        _15433 = param_9.specular;\n        _15434 = param_9.ior;\n        _15435 = param_9.specular_color;\n        _15436 = param_9.transmission;\n        _15437 = param_9.thickness;\n        _15438 = param_9.attenuation_color;\n        _15439 = param_9.attenuation_distance;\n        _15440 = param_9.hair;\n        _15441 = param_9.hair_shift;\n        _15442 = param_9.hair_secondary_shift;\n        _15443 = param_9.hair_secondary_color;\n        _15444 = param_9.hair_wrap;\n        _15445 = param_9.hair_flow;\n    }\n    float param_11 = _15421;\n    float _14498 = fa_alpha_clip(param_11);\n    _15421 = _14498;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _15420;\n    }\n    else\n    {\n        vec3 _14517 = normalize(_15422);\n        bool _14523 = fa_mesh_fs_params[54].y > 0.5;\n        bool _14529;\n        if (_14523)\n        {\n            _14529 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _14529 = _14523;\n        }\n        if (_14529)\n        {\n            vec3 param_12 = _14517;\n            vec3 param_13 = _14451;\n            fa_pv_apply(param_12, param_13);\n        }\n        float _14540 = clamp(_15423, 0.0, 1.0);\n        float _14544 = clamp(_15424, 0.0500000007450580596923828125, 1.0);\n        float _14548 = _14544 * _14544;\n        float _14552 = _14548 * _14548;\n        float _14557 = max(dot(_14517, _14451), 9.9999997473787516355514526367188e-05);\n        float _14563 = 1.0 - _14540;\n        float _14564 = clamp(_15436, 0.0, 1.0) * _14563;\n        vec3 _14573 = (_15420 * _14563) * (1.0 - _14564);\n        vec3 _14580 = mix(vec3(0.039999999105930328369140625), _15420, vec3(_14540));\n        vec3 f0 = _14580;\n        SurfaceInput param_14 = SurfaceInput(fa_world_pos, _15389, fa_world_tangent, _14423, fa_vertex_color, _14451, gl_FrontFacing);\n        Surface param_15 = Surface(_15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445);\n        vec3 param_16 = _14517;\n        vec3 param_17 = _14451;\n        float param_18 = _14540;\n        float param_19 = _14544;\n        vec3 param_20 = _14580;\n        FaLayers _14596 = fa_layers_setup(param_14, param_15, param_16, param_17, param_18, param_19, param_20);\n        f0 = param_20;\n        vec3 param_21 = _14517;\n        vec3 lit = (fa_indirect_diffuse(param_21) * _14573) * _15425;\n        if (_14596.on)\n        {\n            lit *= _14596.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _14694;\n        float _14765;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_22 = ln;\n            int _14637 = fa_cl_light(param_22);\n            int param_23 = _14637;\n            if (fa_baked_keep(param_23) <= 0.0)\n            {\n                continue;\n            }\n            bool _14651 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _14658;\n            if (_14651)\n            {\n                int param_24 = _14637;\n                _14658 = !fa_light_looped(param_24);\n            }\n            else\n            {\n                _14658 = _14651;\n            }\n            if (_14658)\n            {\n                continue;\n            }\n            vec3 sgn = _15389;\n            bool _14667 = fa_mesh_fs_params[59].x > 0.0;\n            bool _14674;\n            if (_14667)\n            {\n                int param_25 = _14637;\n                _14674 = fa_light_type(param_25) < 2.5;\n            }\n            else\n            {\n                _14674 = _14667;\n            }\n            if (_14674)\n            {\n                int param_26 = _14637;\n                vec3 param_27 = fa_world_pos;\n                vec3 param_28 = _15389;\n                sgn = fa_leaf_shadow_normal(param_26, param_27, param_28);\n            }\n            bool _14693;\n            if (_14596.on)\n            {\n                _14693 = _14596.coat > 0.0;\n            }\n            else\n            {\n                _14693 = _14596.on;\n            }\n            if (_14693)\n            {\n                _14694 = _14596.nc;\n            }\n            else\n            {\n                _14694 = _14517;\n            }\n            bool _14714;\n            if (!_14667)\n            {\n                _14714 = _14596.on && _14596.hair_on;\n            }\n            else\n            {\n                _14714 = _14667;\n            }\n            int param_29 = _14637;\n            vec3 param_30 = fa_world_pos;\n            vec3 param_31 = sgn;\n            vec3 param_32 = _14517;\n            vec3 param_33 = _14694;\n            bool param_34 = _14714;\n            LightSample _14729 = fa_light_shadowed(param_29, param_30, param_31, param_32, param_33, param_34);\n            float _14736 = dot(_14517, _14729.direction);\n            float _14737 = max(_14736, 0.0);\n            float _14743 = _14729.attenuation * _14729.shadow;\n            vec3 _14748 = normalize(_14729.direction + _14451);\n            float _14753 = max(dot(_14517, _14748), 0.0);\n            float _14758 = max(dot(_14451, _14748), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_14596.on)\n                {\n                    _14765 = _14596.f90;\n                }\n                else\n                {\n                    _14765 = 1.0;\n                }\n                int param_35 = _14637;\n                vec3 param_36 = fa_world_pos;\n                vec3 param_37 = _14517;\n                vec3 param_38 = _14451;\n                vec3 param_39 = _14573;\n                vec3 param_40 = f0;\n                float param_41 = _14765;\n                float param_42 = _14544;\n                float param_43 = _14557;\n                float param_44 = _14743;\n                vec3 area = fa_area_shade(param_35, param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44);\n                if (_14596.on)\n                {\n                    FaLayers param_45 = _14596;\n                    vec3 param_46 = area;\n                    int param_47 = _14637;\n                    vec3 param_48 = _14517;\n                    vec3 param_49 = _14451;\n                    vec3 param_50 = _14729.direction;\n                    float param_51 = _14557;\n                    float param_52 = _14743;\n                    area = fa_area_layers(param_45, param_46, param_47, param_48, param_49, param_50, param_51, param_52);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_14596.on)\n                {\n                    FaLayers param_53 = _14596;\n                    vec3 param_54 = _14573;\n                    vec3 param_55 = f0;\n                    vec3 param_56 = _14517;\n                    vec3 param_57 = _14451;\n                    vec3 param_58 = _14729.direction;\n                    vec3 param_59 = _14748;\n                    float param_60 = _14737;\n                    float param_61 = _14557;\n                    float param_62 = _14753;\n                    float param_63 = _14758;\n                    float param_64 = _14548;\n                    float param_65 = _14552;\n                    int param_66 = _14637;\n                    lit += (fa_layers_light(param_53, param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65) * ((fa_light_rgb(param_66) * fa_light_tint) * _14743));\n                }\n                else\n                {\n                    float _14869 = ((_14753 * _14753) * (_14552 - 1.0)) + 1.0;\n                    int param_67 = _14637;\n                    lit += (((_14573 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _14758, 5.0))) * (((_14552 / ((3.1415927410125732421875 * _14869) * _14869)) * (0.5 / max(mix((2.0 * _14737) * _14557, _14737 + _14557, _14548), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _14737))) * (fa_light_rgb(param_67) * fa_light_tint)) * (_14737 * _14743));\n                }\n            }\n            if (_14667 && (!fa_light_is_area))\n            {\n                float _14937 = clamp(-_14736, 0.0, 1.0);\n                if (_14937 > 0.0)\n                {\n                    int param_68 = _14637;\n                    lit += (((_14573 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_68) * fa_light_tint)) * (((_14743 * _14937) * pow(clamp(dot(_14451, -_14729.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_69 = fa_world_pos;\n            vec3 param_70 = _14573;\n            vec3 param_71 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _14989 = fa_rt_many(param_69, param_70, param_71);\n            lit += _14989;\n        }\n        FaLayers param_72 = _14596;\n        vec3 param_73 = _14517;\n        vec3 param_74 = _14451;\n        vec3 param_75 = f0;\n        float param_76 = _14544;\n        float param_77 = _15425;\n        vec3 param_78 = _14517;\n        float param_79 = _14544;\n        lit += (fa_layers_ibl(param_72, param_73, param_74, param_75, param_76, param_77) * fa_pv_reflect(param_78, param_79));\n        if (_14564 > 0.0)\n        {\n            float _15020;\n            if (_14596.on)\n            {\n                _15020 = _14596.f90;\n            }\n            else\n            {\n                _15020 = 1.0;\n            }\n            float _15028;\n            if (_14596.on)\n            {\n                _15028 = _14596.base_scale;\n            }\n            else\n            {\n                _15028 = 1.0;\n            }\n            Surface param_80 = Surface(_15420, _15421, _15422, _15423, _15424, _15425, _15426, _15427, _15428, _15429, _15430, _15431, _15432, _15433, _15434, _15435, _15436, _15437, _15438, _15439, _15440, _15441, _15442, _15443, _15444, _15445);\n            vec3 param_81 = _14517;\n            vec3 param_82 = _14451;\n            float param_83 = _14544;\n            vec3 param_84 = f0;\n            float param_85 = _15020;\n            float param_86 = _15028;\n            float param_87 = _14564;\n            float param_88 = fa_tr_blend;\n            vec3 _15052 = fa_transmitted(param_80, param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88);\n            fa_tr_blend = param_88;\n            lit += _15052;\n        }\n        result = lit;\n    }\n    vec3 _15059 = result;\n    vec3 _15060 = _15059 + _15426;\n    result = _15060;\n    vec3 param_89 = _15060;\n    vec3 param_90 = fa_world_pos;\n    vec3 _15066 = fa_shadow_debug(param_89, param_90);\n    result = _15066;\n    vec3 param_91 = _15066;\n    result = fa_pv_debug(param_91);\n    bool _15072 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15079;\n    if (!_15072)\n    {\n        _15079 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15079 = _15072;\n    }\n    if (_15079)\n    {\n        bool _15095;\n        if (_14430)\n        {\n            _15095 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15095 = _14430;\n        }\n        vec4 _15096;\n        if (_15095)\n        {\n            _15096 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15096 = fa_mesh_fs_params[0];\n        }\n        vec3 _15106 = fa_world_pos - _15096.xyz;\n        float _15112 = dot(_15106, fa_mesh_fs_params[9].xyz);\n        bool _15116 = fa_mesh_fs_params[9].w > 0.5;\n        float _15117;\n        if (_15116)\n        {\n            _15117 = _15112;\n        }\n        else\n        {\n            _15117 = length(_15106);\n        }\n        float _15129 = _15117 - fa_mesh_fs_params[8].x;\n        if (_15129 > 0.0)\n        {\n            float _15138 = fa_mesh_fs_params[7].w * _15129;\n            float tau = _15138 * _15138;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15154;\n                if (_15116)\n                {\n                    _15154 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15112);\n                }\n                else\n                {\n                    bool _15174;\n                    if (_14430)\n                    {\n                        _15174 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15174 = _14430;\n                    }\n                    vec4 _15175;\n                    if (_15174)\n                    {\n                        _15175 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15175 = fa_mesh_fs_params[0];\n                    }\n                    _15154 = _15175.y;\n                }\n                float _15194 = mix(_15154, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15117, 0.0, 1.0));\n                float _15198 = fa_world_pos.y - _15194;\n                float _15203 = _15194 - fa_mesh_fs_params[8].z;\n                float _15208 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15211 = _15203 <= 0.0;\n                bool _15212 = !_15211;\n                bool _15218;\n                if (_15212)\n                {\n                    _15218 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15218 = _15211;\n                }\n                float _15219;\n                if (_15218)\n                {\n                    _15219 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15219 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15203, 80.0));\n                }\n                bool _15246;\n                if (_15212)\n                {\n                    _15246 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15246 = _15211;\n                }\n                float _15247;\n                if (_15246)\n                {\n                    _15247 = fa_mesh_fs_params[8].y * _15203;\n                }\n                else\n                {\n                    _15247 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15203, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15272 = _15208 <= 0.0;\n                bool _15279;\n                if (!_15272)\n                {\n                    _15279 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15279 = _15272;\n                }\n                float _15280;\n                if (_15279)\n                {\n                    _15280 = fa_mesh_fs_params[8].y * _15208;\n                }\n                else\n                {\n                    _15280 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15208, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _15307;\n                if (abs(_15198) < 0.001000000047497451305389404296875)\n                {\n                    _15307 = _15219;\n                }\n                else\n                {\n                    _15307 = (_15280 - _15247) / _15198;\n                }\n                tau += (_15129 * max(_15307, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15117 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _15360 = 1.0 - fa_tr_blend;\n        result /= vec3(_15360);\n        _15421 *= _15360;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_92 = result;\n        vec3 _15377 = fa_retro_depth(param_92);\n        result = _15377;\n    }\n    fa_frag_color = vec4(result, _15421);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2709",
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
            "inst_name": "_10639",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2709",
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
            "inst_name": "_10639",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2709",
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
            "inst_name": "_10639",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_847",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_2709",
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
            "inst_name": "_10639",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _750;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _750 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _750 = uv;\n    }\n    return _750;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _288;\n    if (info.x < 0.0)\n    {\n        _288 = (-1.0) - info.x;\n    }\n    else\n    {\n        _288 = info.x;\n    }\n    int _300 = int(_288);\n    int param = _300 + (level >> 1);\n    vec4 _307 = fa_vt_texel(param);\n    vec2 _312;\n    if ((level & 1) == 0)\n    {\n        _312 = _307.xy;\n    }\n    else\n    {\n        _312 = _307.zw;\n    }\n    vec2 _331 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _334 = fract(uv);\n    vec2 _349 = min(floor((_334 * _331) * vec2(0.0078125)), ceil(_331 * vec2(0.0078125)) - vec2(1.0));\n    int _365 = (int(_312.x) + (int(_349.y) * int(_312.y))) + int(_349.x);\n    int param_1 = (_300 + 8) + (_365 >> 2);\n    vec4 _374 = fa_vt_texel(param_1);\n    int _377 = _365 & 3;\n    float _381;\n    if (_377 == 0)\n    {\n        _381 = _374.x;\n    }\n    else\n    {\n        float _389;\n        if (_377 == 1)\n        {\n            _389 = _374.y;\n        }\n        else\n        {\n            float _397;\n            if (_377 == 2)\n            {\n                _397 = _374.z;\n            }\n            else\n            {\n                _397 = _374.w;\n            }\n            _389 = _397;\n        }\n        _381 = _389;\n    }\n    float _411 = max(_381 - 1.0, 0.0);\n    float _416 = floor(_411 * 0.000244140625);\n    float _421 = _411 - (_416 * 4096.0);\n    float _426 = floor(_421 * 0.015625);\n    vec2 _442 = max(floor(info.yz * exp2(-_416)), vec2(1.0));\n    return vec4((((vec2(_421 - (_426 * 64.0), _426) * 136.0) + vec2(4.0)) + clamp((_334 * _442) - (min(floor(_349 * exp2(float(level) - _416)), ceil(_442 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _442 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _499 = dx * info.yz;\n    vec2 _504 = dy * info.yz;\n    float _508 = dot(_499, _499);\n    float _512 = dot(_504, _504);\n    float _534 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _545 = clamp((0.5 * log2(max(max(min(_508, _512), max(_508, _512) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _534);\n    float _548 = floor(_545);\n    weight = _545 - _548;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_548);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_548 + 1.0, _534));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _575 = dx * tap.zw;\n    vec2 _580 = dy * tap.zw;\n    float _588 = max(length(_575), length(_580)) * side;\n    float _592;\n    if (_588 > 4.0)\n    {\n        _592 = 4.0 / _588;\n    }\n    else\n    {\n        _592 = 1.0;\n    }\n    return vec4(_575 * _592, _580 * _592);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _634 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _640 = min(_634, vec2(128.0) - _634);\n    vec3 _655 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _664 = bvec3(min(_640.x, _640.y) < 2.0);\n    return vec4(vec3(_664.x ? vec3(0.0).x : _655.x, _664.y ? vec3(0.0).y : _655.y, _664.z ? vec3(0.0).z : _655.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _734 = fa_linear_to_srgb(param);\n        c = _734;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _742 = fa_srgb_to_linear(param_1);\n            c = _742;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _116;\n    if (i.front_facing)\n    {\n        _116 = i.world_normal;\n    }\n    else\n    {\n        _116 = -i.world_normal;\n    }\n    vec3 _140 = normalize(i.world_tangent.xyz - (_116 * dot(_116, i.world_tangent.xyz)));\n    vec3 _168 = normalize(((_140 * m.x) + ((cross(_116, _140) * i.world_tangent.w) * m.y)) + (_116 * m.z));\n    vec3 _171;\n    if (i.front_facing)\n    {\n        _171 = _168;\n    }\n    else\n    {\n        _171 = -_168;\n    }\n    return _171;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _774 = dFdx(i.uv);\n    vec2 _778 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _774;\n        vec2 param_3 = _778;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _774;\n        vec2 param_9 = _778;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _820 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _774;\n        vec2 param_13 = _778;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _831 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _820.xy, _820.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _831.xy, _831.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _890 = fa_tex_fix(param_21, param_22);\n    vec4 _1997 = base_t;\n    _1997.x = _890.x;\n    _1997.y = _890.y;\n    _1997.z = _890.z;\n    base_t = _1997;\n    vec4 _905 = (_1997 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1929 = i.world_normal;\n    vec2 _1952 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _927 = dFdx(i.uv);\n        vec2 _931 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _927;\n            vec2 param_26 = _931;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _927;\n            vec2 param_32 = _931;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _970 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _927;\n            vec2 param_36 = _931;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _981 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _970.xy, _970.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _981.xy, _981.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1040 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1040 * 2.0) - vec3(1.0);\n        bool _1047 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1054;\n        if (_1047)\n        {\n            _1054 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1054 = _1047;\n        }\n        if (_1054)\n        {\n            _1952 = m.xy;\n        }\n        else\n        {\n            vec3 _1063 = m;\n            vec2 _1065 = _1063.xy * fa_mesh_fs_params[6].x;\n            vec3 _2006 = _1063;\n            _2006.x = _1065.x;\n            _2006.y = _1065.y;\n            m = _2006;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2006;\n            _1929 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1079 = dFdx(i.uv);\n    vec2 _1083 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1079;\n        vec2 param_51 = _1083;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1079;\n        vec2 param_57 = _1083;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1122 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1079;\n        vec2 param_61 = _1083;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1133 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1122.xy, _1122.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1133.xy, _1133.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1191 = fa_tex_fix(param_69, param_70);\n    vec4 _2010 = mrt;\n    _2010.x = _1191.x;\n    _2010.y = _1191.y;\n    _2010.z = _1191.z;\n    mrt = _2010;\n    vec2 _1217 = dFdx(i.uv);\n    vec2 _1221 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1217;\n        vec2 param_74 = _1221;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1217;\n        vec2 param_80 = _1221;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1260 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1217;\n        vec2 param_84 = _1221;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1271 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1260.xy, _1260.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1271.xy, _1271.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1331 = fa_tex_fix(param_92, param_93);\n    vec2 _1343 = dFdx(i.uv);\n    vec2 _1347 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1343;\n        vec2 param_97 = _1347;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1343;\n        vec2 param_103 = _1347;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1386 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1343;\n        vec2 param_107 = _1347;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1397 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1386.xy, _1386.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1397.xy, _1397.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1461 = fa_tex_fix(param_115, param_116);\n    float _1934 = fa_mesh_fs_params[20].x;\n    float _1935 = fa_mesh_fs_params[20].y;\n    float _1938 = fa_mesh_fs_params[20].z;\n    float _1937 = fa_mesh_fs_params[21].w;\n    float _1940 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1934 *= _1331.y;\n            _1935 *= _1331.z;\n            _1937 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1938 *= mrt.x;\n            _1940 *= mrt.w;\n        }\n    }\n    return Surface(_905.xyz, _905.w, _1929, clamp(fa_mesh_fs_params[5].x * _1191.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1191.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1331.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1461), _1934, _1935, fa_mesh_fs_params[21].xyz, _1937, _1938, fa_mesh_fs_params[20].w, _1940, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1952);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _202;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _202 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _202 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_202, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _230 = fa_dither_noise();\n        bool _233;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _233 = _230 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _233 = _230 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_233)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1800 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1800 = -_1800;\n    }\n    vec2 param = fa_uv;\n    vec2 _1629 = fa_retro_uv(param);\n    bool _1636 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1644;\n    if (_1636)\n    {\n        _1644 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1644 = _1636;\n    }\n    vec4 _1645;\n    if (_1644)\n    {\n        _1645 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1645 = fa_mesh_fs_params[0];\n    }\n    vec3 _1658 = normalize(_1645.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1800, fa_world_tangent, _1629, fa_vertex_color, _1658, gl_FrontFacing);\n    Surface _1663 = fa_standard_surface(param_1);\n    vec3 _1824 = _1663.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1800, fa_world_tangent, _1629, fa_vertex_color, _1658, gl_FrontFacing);\n    Surface param_3 = _1663;\n    surface(param_2, param_3);\n    _1824 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1673 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _1679 = normalize(_1824);\n    vec3 _1694 = normalize(vec3(dot(fa_pre_r0, _1679), dot(fa_pre_r1, _1679), dot(fa_pre_r2, _1679)));\n    float _1706 = _1694.z;\n    vec2 e = _1694.xy / vec2((abs(_1694.x) + abs(_1694.y)) + abs(_1706));\n    if (_1706 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1749 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1756;\n    if (_1749)\n    {\n        _1756 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1756 = _1749;\n    }\n    if (_1756)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_676",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_676",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_676",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_196",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_676",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _51 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_51 >> 16) & 255), float((_51 >> 8) & 255), float(_51 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _101 = cross(model[1].xyz, model[2].xyz);\n    float _106 = (dot(model[0].xyz, _101) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_101 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _106, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _106), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData _264 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _315 = _264.world_pos;\n    fa_world_pos = _315;\n    fa_world_normal = _264.world_normal;\n    fa_world_tangent = _264.world_tangent;\n    fa_uv = _264.uv;\n    fa_vertex_color = _264.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_315, 1.0);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 5) in vec3 fa_hash_pos;\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _213;\n    if (info.x < 0.0)\n    {\n        _213 = (-1.0) - info.x;\n    }\n    else\n    {\n        _213 = info.x;\n    }\n    int _225 = int(_213);\n    int param = _225 + (level >> 1);\n    vec4 _232 = fa_vt_texel(param);\n    vec2 _237;\n    if ((level & 1) == 0)\n    {\n        _237 = _232.xy;\n    }\n    else\n    {\n        _237 = _232.zw;\n    }\n    vec2 _256 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _259 = fract(uv);\n    vec2 _274 = min(floor((_259 * _256) * vec2(0.0078125)), ceil(_256 * vec2(0.0078125)) - vec2(1.0));\n    int _290 = (int(_237.x) + (int(_274.y) * int(_237.y))) + int(_274.x);\n    int param_1 = (_225 + 8) + (_290 >> 2);\n    vec4 _299 = fa_vt_texel(param_1);\n    int _302 = _290 & 3;\n    float _306;\n    if (_302 == 0)\n    {\n        _306 = _299.x;\n    }\n    else\n    {\n        float _314;\n        if (_302 == 1)\n        {\n            _314 = _299.y;\n        }\n        else\n        {\n            float _322;\n            if (_302 == 2)\n            {\n                _322 = _299.z;\n            }\n            else\n            {\n                _322 = _299.w;\n            }\n            _314 = _322;\n        }\n        _306 = _314;\n    }\n    float _336 = max(_306 - 1.0, 0.0);\n    float _341 = floor(_336 * 0.000244140625);\n    float _346 = _336 - (_341 * 4096.0);\n    float _351 = floor(_346 * 0.015625);\n    vec2 _367 = max(floor(info.yz * exp2(-_341)), vec2(1.0));\n    return vec4((((vec2(_346 - (_351 * 64.0), _351) * 136.0) + vec2(4.0)) + clamp((_259 * _367) - (min(floor(_274 * exp2(float(level) - _341)), ceil(_367 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _367 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _424 = dx * info.yz;\n    vec2 _429 = dy * info.yz;\n    float _433 = dot(_424, _424);\n    float _437 = dot(_429, _429);\n    float _459 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _470 = clamp((0.5 * log2(max(max(min(_433, _437), max(_433, _437) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _459);\n    float _473 = floor(_470);\n    weight = _470 - _473;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_473);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_473 + 1.0, _459));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _500 = dx * tap.zw;\n    vec2 _505 = dy * tap.zw;\n    float _513 = max(length(_500), length(_505)) * side;\n    float _517;\n    if (_513 > 4.0)\n    {\n        _517 = 4.0 / _513;\n    }\n    else\n    {\n        _517 = 1.0;\n    }\n    return vec4(_500 * _517, _505 * _517);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _559 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _565 = min(_559, vec2(128.0) - _559);\n    vec3 _580 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _589 = bvec3(min(_565.x, _565.y) < 2.0);\n    return vec4(vec3(_589.x ? vec3(0.0).x : _580.x, _589.y ? vec3(0.0).y : _580.y, _589.z ? vec3(0.0).z : _580.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _646 = fa_linear_to_srgb(param);\n        c = _646;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _654 = fa_srgb_to_linear(param_1);\n            c = _654;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _108;\n    if (i.front_facing)\n    {\n        _108 = i.world_normal;\n    }\n    else\n    {\n        _108 = -i.world_normal;\n    }\n    vec3 _132 = normalize(i.world_tangent.xyz - (_108 * dot(_108, i.world_tangent.xyz)));\n    vec3 _160 = normalize(((_132 * m.x) + ((cross(_108, _132) * i.world_tangent.w) * m.y)) + (_108 * m.z));\n    vec3 _163;\n    if (i.front_facing)\n    {\n        _163 = _160;\n    }\n    else\n    {\n        _163 = -_160;\n    }\n    return _163;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _670 = dFdx(i.uv);\n    vec2 _674 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _670;\n        vec2 param_3 = _674;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _670;\n        vec2 param_9 = _674;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _724 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _670;\n        vec2 param_13 = _674;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _735 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _724.xy, _724.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _735.xy, _735.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _794 = fa_tex_fix(param_21, param_22);\n    vec4 _1923 = base_t;\n    _1923.x = _794.x;\n    _1923.y = _794.y;\n    _1923.z = _794.z;\n    base_t = _1923;\n    vec4 _809 = (_1923 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1861 = i.world_normal;\n    vec2 _1884 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _831 = dFdx(i.uv);\n        vec2 _835 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _831;\n            vec2 param_26 = _835;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _831;\n            vec2 param_32 = _835;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _874 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _831;\n            vec2 param_36 = _835;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _885 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _874.xy, _874.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _885.xy, _885.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _944 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_944 * 2.0) - vec3(1.0);\n        bool _951 = fa_mesh_fs_params[58].w > 0.5;\n        bool _958;\n        if (_951)\n        {\n            _958 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _958 = _951;\n        }\n        if (_958)\n        {\n            _1884 = m.xy;\n        }\n        else\n        {\n            vec3 _967 = m;\n            vec2 _969 = _967.xy * fa_mesh_fs_params[6].x;\n            vec3 _1932 = _967;\n            _1932.x = _969.x;\n            _1932.y = _969.y;\n            m = _1932;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1932;\n            _1861 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _983 = dFdx(i.uv);\n    vec2 _987 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _983;\n        vec2 param_51 = _987;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _983;\n        vec2 param_57 = _987;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1026 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _983;\n        vec2 param_61 = _987;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1037 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1026.xy, _1026.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1037.xy, _1037.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1095 = fa_tex_fix(param_69, param_70);\n    vec4 _1936 = mrt;\n    _1936.x = _1095.x;\n    _1936.y = _1095.y;\n    _1936.z = _1095.z;\n    mrt = _1936;\n    vec2 _1121 = dFdx(i.uv);\n    vec2 _1125 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1121;\n        vec2 param_74 = _1125;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1121;\n        vec2 param_80 = _1125;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1164 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1121;\n        vec2 param_84 = _1125;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1175 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1164.xy, _1164.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1175.xy, _1175.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1235 = fa_tex_fix(param_92, param_93);\n    vec2 _1247 = dFdx(i.uv);\n    vec2 _1251 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1247;\n        vec2 param_97 = _1251;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1247;\n        vec2 param_103 = _1251;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1290 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1247;\n        vec2 param_107 = _1251;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1301 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1290.xy, _1290.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1301.xy, _1301.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1365 = fa_tex_fix(param_115, param_116);\n    float _1866 = fa_mesh_fs_params[20].x;\n    float _1867 = fa_mesh_fs_params[20].y;\n    float _1870 = fa_mesh_fs_params[20].z;\n    float _1869 = fa_mesh_fs_params[21].w;\n    float _1872 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1866 *= _1235.y;\n            _1867 *= _1235.z;\n            _1869 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1870 *= mrt.x;\n            _1872 *= mrt.w;\n        }\n    }\n    return Surface(_809.xyz, _809.w, _1861, clamp(fa_mesh_fs_params[5].x * _1095.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1095.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1235.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1365), _1866, _1867, fa_mesh_fs_params[21].xyz, _1869, _1870, fa_mesh_fs_params[20].w, _1872, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1884);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_shadow_hash3(inout vec3 p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += vec3(dot(p, p.zyx + vec3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    vec3 _1524 = dFdx(fa_hash_pos);\n    vec3 _1527 = dFdy(fa_hash_pos);\n    float _1532 = log2(max(max(length(_1524), length(_1527)), 9.9999999747524270787835121154785e-07));\n    float _1535 = fract(_1532);\n    vec3 _1544 = fa_hash_pos * exp2(-floor(_1532));\n    vec3 param = floor(_1544 + vec3(0.37000000476837158203125));\n    float _1550 = fa_shadow_hash3(param);\n    vec3 param_1 = floor((_1544 * 0.5) + vec3(0.37000000476837158203125));\n    float _1559 = fa_shadow_hash3(param_1);\n    float _1561 = mix(_1550, _1559, _1535);\n    float _1568 = clamp(min(_1535, 1.0 - _1535), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_1561 < _1568)\n    {\n        return (_1561 * _1561) / ((2.0 * _1568) * (1.0 - _1568));\n    }\n    float _1586 = 1.0 - _1568;\n    if (_1561 < _1586)\n    {\n        return (_1561 - (0.5 * _1568)) / _1586;\n    }\n    float _1599 = 1.0 - _1561;\n    return 1.0 - ((_1599 * _1599) / ((2.0 * _1568) * _1586));\n}\n\nvoid main()\n{\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _1732 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1732 = -_1732;\n    }\n    bool _1648 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1658;\n    if (_1648)\n    {\n        _1658 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1658 = _1648;\n    }\n    vec4 _1659;\n    if (_1658)\n    {\n        _1659 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1659 = fa_mesh_fs_params[0];\n    }\n    vec3 _1672 = normalize(_1659.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _1732, fa_world_tangent, fa_uv, fa_vertex_color, _1672, gl_FrontFacing);\n    Surface _1677 = fa_standard_surface(param);\n    float _1755 = _1677.alpha;\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1732, fa_world_tangent, fa_uv, fa_vertex_color, _1672, gl_FrontFacing);\n    Surface param_2 = _1677;\n    surface(param_1, param_2);\n    _1755 = param_2.alpha;\n    float threshold = fa_material[0].x;\n    float _1691 = fa_shadow_threshold();\n    if (fa_mesh_fs_params[22].w > 1.5)\n    {\n        threshold += ((((_1691 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * min(fa_material[0].x, 1.0 - fa_material[0].x));\n    }\n    if (_1755 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_1687",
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
              "slot": 24,
              "stage": "fragment",
              "name": "fa_light_tex",
              "multisampled": false,
              "type": "2d",
              "sample_type": "unfilterable_float"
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
          }
        ]
      }
    },
    "shadow_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _81 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_81 >> 16) & 255), float((_81 >> 8) & 255), float(_81 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _261 = int(fa_skin[0].y);\n    return (_261 == (-2)) ? fa_anim_header : _261;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _271 = fa_morph_header();\n    if (_271 < 0)\n    {\n        return;\n    }\n    int param = _271;\n    vec4 _280 = fa_pal_texel(param);\n    int _286 = min(int(_280.x), 64);\n    int _290 = int(_280.y);\n    int _295 = max(int(_280.z), 1);\n    int _299 = int(_280.w);\n    int _302 = _299 & 1;\n    int _303 = 1 + _302;\n    int _307 = _303 + ((_299 >> 1) & 1);\n    if (gl_VertexID >= _290)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _347;\n    for (int i = 0; i < _286; i++)\n    {\n        int param_1 = (_271 + 1) + (i >> 1);\n        vec4 _342 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _347 = _342.xy;\n        }\n        else\n        {\n            _347 = _342.zw;\n        }\n        int _365 = ((int(_347.x) * _290) + gl_VertexID) * _307;\n        int param_2 = _365;\n        int param_3 = _295;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _347.y);\n        if (shading)\n        {\n            if (_302 != 0)\n            {\n                int param_4 = _365 + 1;\n                int param_5 = _295;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _347.y);\n            }\n            if ((_299 & 2) != 0)\n            {\n                int param_6 = _365 + _303;\n                int param_7 = _295;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _347.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _424 = tangent;\n    vec3 _426 = _424.xyz + dt;\n    tangent.x = _426.x;\n    tangent.y = _426.y;\n    tangent.z = _426.z;\n    bool _440;\n    if (shading)\n    {\n        _440 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _440 = shading;\n    }\n    if (_440)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_299 & 2) != 0)\n        {\n            vec4 _456 = tangent;\n            vec4 _458 = tangent;\n            vec4 _463 = tangent;\n            vec3 _465 = _463.xyz * inversesqrt(max(dot(_456.xyz, _458.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _465.x;\n            tangent.y = _465.y;\n            tangent.z = _465.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _131 = cross(model[1].xyz, model[2].xyz);\n    float _136 = (dot(model[0].xyz, _131) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_131 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _136, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _136), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _580 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _627 = _580.world_pos;\n    fa_world_pos = _627;\n    fa_world_normal = _580.world_normal;\n    fa_world_tangent = _580.world_tangent;\n    fa_uv = _580.uv;\n    fa_vertex_color = _580.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_627, 1.0);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_1687",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _234 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _234) & 65535u);\n    return float((weights[i >> 1] >> _234) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _282 = int(fa_skin[1].x);\n    if (_282 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _299 = uintBitsToFloat(weights[i]);\n            int _312 = base + ((int(joints[i]) + ((_299 < 0.0) ? 256 : 0)) * 3);\n            float _315 = abs(_299);\n            int param = _312;\n            r0 += (fa_pal_texel(param) * _315);\n            int param_1 = _312 + 1;\n            r1 += (fa_pal_texel(param_1) * _315);\n            int param_2 = _312 + 2;\n            r2 += (fa_pal_texel(param_2) * _315);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _282)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _366 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_366 == 0.0)\n            {\n                break;\n            }\n            int _377 = base + (param_6 * 3);\n            total += _366;\n            int param_7 = _377;\n            r0 += (fa_pal_texel(param_7) * _366);\n            int param_8 = _377 + 1;\n            r1 += (fa_pal_texel(param_8) * _366);\n            int param_9 = _377 + 2;\n            r2 += (fa_pal_texel(param_9) * _366);\n        }\n        if ((_282 < 8) && (total > 0.0))\n        {\n            vec4 _415 = vec4(total);\n            r0 /= _415;\n            r1 /= _415;\n            r2 /= _415;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _71 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_71 >> 16) & 255), float((_71 >> 8) & 255), float(_71 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _121 = cross(model[1].xyz, model[2].xyz);\n    float _126 = (dot(model[0].xyz, _121) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_121 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _126, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _126), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _543 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _543;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _566 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _613 = _566.world_pos;\n    fa_world_pos = _613;\n    fa_world_normal = _566.world_normal;\n    fa_world_tangent = _566.world_tangent;\n    fa_uv = _566.uv;\n    fa_vertex_color = _566.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_613, 1.0);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_1687",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
          }
        ]
      },
      "fsFrom": "shadow"
    },
    "shadow_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _260 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _260) & 65535u);\n    return float((weights[i >> 1] >> _260) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _308 = int(fa_skin[1].x);\n    if (_308 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _325 = uintBitsToFloat(weights[i]);\n            int _338 = base + ((int(joints[i]) + ((_325 < 0.0) ? 256 : 0)) * 3);\n            float _341 = abs(_325);\n            int param = _338;\n            r0 += (fa_pal_texel(param) * _341);\n            int param_1 = _338 + 1;\n            r1 += (fa_pal_texel(param_1) * _341);\n            int param_2 = _338 + 2;\n            r2 += (fa_pal_texel(param_2) * _341);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _308)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _392 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_392 == 0.0)\n            {\n                break;\n            }\n            int _403 = base + (param_6 * 3);\n            total += _392;\n            int param_7 = _403;\n            r0 += (fa_pal_texel(param_7) * _392);\n            int param_8 = _403 + 1;\n            r1 += (fa_pal_texel(param_8) * _392);\n            int param_9 = _403 + 2;\n            r2 += (fa_pal_texel(param_9) * _392);\n        }\n        if ((_308 < 8) && (total > 0.0))\n        {\n            vec4 _441 = vec4(total);\n            r0 /= _441;\n            r1 /= _441;\n            r2 /= _441;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _97 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_97 >> 16) & 255), float((_97 >> 8) & 255), float(_97 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_header()\n{\n    int _520 = int(fa_skin[0].y);\n    return (_520 == (-2)) ? fa_anim_header : _520;\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _530 = fa_morph_header();\n    if (_530 < 0)\n    {\n        return;\n    }\n    int param = _530;\n    vec4 _539 = fa_pal_texel(param);\n    int _545 = min(int(_539.x), 64);\n    int _549 = int(_539.y);\n    int _554 = max(int(_539.z), 1);\n    int _558 = int(_539.w);\n    int _561 = _558 & 1;\n    int _562 = 1 + _561;\n    int _566 = _562 + ((_558 >> 1) & 1);\n    if (gl_VertexID >= _549)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _606;\n    for (int i = 0; i < _545; i++)\n    {\n        int param_1 = (_530 + 1) + (i >> 1);\n        vec4 _601 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _606 = _601.xy;\n        }\n        else\n        {\n            _606 = _601.zw;\n        }\n        int _624 = ((int(_606.x) * _549) + gl_VertexID) * _566;\n        int param_2 = _624;\n        int param_3 = _554;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _606.y);\n        if (shading)\n        {\n            if (_561 != 0)\n            {\n                int param_4 = _624 + 1;\n                int param_5 = _554;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _606.y);\n            }\n            if ((_558 & 2) != 0)\n            {\n                int param_6 = _624 + _562;\n                int param_7 = _554;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _606.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _683 = tangent;\n    vec3 _685 = _683.xyz + dt;\n    tangent.x = _685.x;\n    tangent.y = _685.y;\n    tangent.z = _685.z;\n    bool _699;\n    if (shading)\n    {\n        _699 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _699 = shading;\n    }\n    if (_699)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_558 & 2) != 0)\n        {\n            vec4 _715 = tangent;\n            vec4 _717 = tangent;\n            vec4 _722 = tangent;\n            vec3 _724 = _722.xyz * inversesqrt(max(dot(_715.xyz, _717.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _724.x;\n            tangent.y = _724.y;\n            tangent.z = _724.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _147 = cross(model[1].xyz, model[2].xyz);\n    float _152 = (dot(model[0].xyz, _147) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_147 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _152, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _152), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _810 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _810;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _849 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _896 = _849.world_pos;\n    fa_world_pos = _896;\n    fa_world_normal = _849.world_normal;\n    fa_world_tangent = _849.world_tangent;\n    fa_uv = _849.uv;\n    fa_vertex_color = _849.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_896, 1.0);\n}\n\n",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_681",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 72,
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
            "inst_name": "_1687",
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
            "slot": 1,
            "stage": "fragment",
            "name": "fa_shadow_smp",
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
          }
        ]
      },
      "fsFrom": "shadow"
    }
  }
}
