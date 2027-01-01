{
  "format": "factoria.shader/1",
  "engine": "0.86.0",
  "template": "25d57d17909e43ba030597c2dd2fe8fbe938a6d646e5b6356b4a837676b9a541",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7033[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _10735;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _10735 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _10735 = uv;\n    }\n    return _10735;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _1987 = fa_mesh_fs_params[19].x < 0.0;\n    bool _1994;\n    if (!_1987)\n    {\n        _1994 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _1994 = _1987;\n    }\n    bool _2002;\n    if (!_1994)\n    {\n        _2002 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2002 = _1994;\n    }\n    bool _2009;\n    if (!_2002)\n    {\n        _2009 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2009 = _2002;\n    }\n    bool _2016;\n    if (!_2009)\n    {\n        _2016 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2016 = _2009;\n    }\n    if (_2016)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2026 = vec4(world_pos, 1.0);\n    float _2032 = dot(fa_mesh_fs_params[16], _2026);\n    if (!(_2032 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2054 = vec2(dot(fa_mesh_fs_params[14], _2026), dot(fa_mesh_fs_params[15], _2026)) / vec2(_2032);\n    int _2058 = int(fa_mesh_fs_params[18].x);\n    int _2062 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2062) + clamp(int(floor(((_2054.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2062 - 1)) * _2058)) + clamp(int(floor(((_2054.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2058 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2138 = fa_cluster_texel(param);\n    return ivec2(int(_2138.x), int(_2138.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9037 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9040 = fwidth(_9037);\n    bool _9043 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9050;\n    if (!_9043)\n    {\n        _9050 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9050 = _9043;\n    }\n    if (_9050)\n    {\n        fa_rt_slope = min(1.5 * _9040, 0.100000001490116119384765625 * _9037);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9065 = fa_cluster_lookup(param);\n    fa_cl_slot = _9065.x;\n    fa_cl_local = _9065.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10300;\n    if (info.x < 0.0)\n    {\n        _10300 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10300 = info.x;\n    }\n    int _10311 = int(_10300);\n    int param = _10311 + (level >> 1);\n    vec4 _10318 = fa_vt_texel(param);\n    vec2 _10323;\n    if ((level & 1) == 0)\n    {\n        _10323 = _10318.xy;\n    }\n    else\n    {\n        _10323 = _10318.zw;\n    }\n    vec2 _10341 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10344 = fract(uv);\n    vec2 _10358 = min(floor((_10344 * _10341) * vec2(0.0078125)), ceil(_10341 * vec2(0.0078125)) - vec2(1.0));\n    int _10374 = (int(_10323.x) + (int(_10358.y) * int(_10323.y))) + int(_10358.x);\n    int param_1 = (_10311 + 8) + (_10374 >> 2);\n    vec4 _10382 = fa_vt_texel(param_1);\n    int _10385 = _10374 & 3;\n    float _10389;\n    if (_10385 == 0)\n    {\n        _10389 = _10382.x;\n    }\n    else\n    {\n        float _10397;\n        if (_10385 == 1)\n        {\n            _10397 = _10382.y;\n        }\n        else\n        {\n            float _10405;\n            if (_10385 == 2)\n            {\n                _10405 = _10382.z;\n            }\n            else\n            {\n                _10405 = _10382.w;\n            }\n            _10397 = _10405;\n        }\n        _10389 = _10397;\n    }\n    float _10419 = max(_10389 - 1.0, 0.0);\n    float _10424 = floor(_10419 * 0.000244140625);\n    float _10429 = _10419 - (_10424 * 4096.0);\n    float _10433 = floor(_10429 * 0.015625);\n    vec2 _10449 = max(floor(info.yz * exp2(-_10424)), vec2(1.0));\n    return vec4((((vec2(_10429 - (_10433 * 64.0), _10433) * 136.0) + vec2(4.0)) + clamp((_10344 * _10449) - (min(floor(_10358 * exp2(float(level) - _10424)), ceil(_10449 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10449 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10502 = dx * info.yz;\n    vec2 _10507 = dy * info.yz;\n    float _10511 = dot(_10502, _10502);\n    float _10515 = dot(_10507, _10507);\n    float _10536 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10545 = clamp((0.5 * log2(max(max(min(_10511, _10515), max(_10511, _10515) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10536);\n    float _10548 = floor(_10545);\n    weight = _10545 - _10548;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10548);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10548 + 1.0, _10536));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10575 = dx * tap.zw;\n    vec2 _10580 = dy * tap.zw;\n    float _10588 = max(length(_10575), length(_10580)) * side;\n    float _10592;\n    if (_10588 > 4.0)\n    {\n        _10592 = 4.0 / _10588;\n    }\n    else\n    {\n        _10592 = 1.0;\n    }\n    return vec4(_10575 * _10592, _10580 * _10592);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _10634 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _10640 = min(_10634, vec2(128.0) - _10634);\n    vec3 _10653 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _10661 = bvec3(min(_10640.x, _10640.y) < 2.0);\n    return vec4(vec3(_10661.x ? vec3(0.0).x : _10653.x, _10661.y ? vec3(0.0).y : _10653.y, _10661.z ? vec3(0.0).z : _10653.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _10719 = fa_linear_to_srgb(param);\n        c = _10719;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _10727 = fa_srgb_to_linear(param_1);\n            c = _10727;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _781;\n    if (i.front_facing)\n    {\n        _781 = i.world_normal;\n    }\n    else\n    {\n        _781 = -i.world_normal;\n    }\n    vec3 _805 = normalize(i.world_tangent.xyz - (_781 * dot(_781, i.world_tangent.xyz)));\n    vec3 _832 = normalize(((_805 * m.x) + ((cross(_781, _805) * i.world_tangent.w) * m.y)) + (_781 * m.z));\n    vec3 _835;\n    if (i.front_facing)\n    {\n        _835 = _832;\n    }\n    else\n    {\n        _835 = -_832;\n    }\n    return _835;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _10864 = dFdx(i.uv);\n    vec2 _10868 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _10864;\n        vec2 param_3 = _10868;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _10864;\n        vec2 param_9 = _10868;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _10908 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _10864;\n        vec2 param_13 = _10868;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _10919 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _10908.xy, _10908.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _10919.xy, _10919.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _10978 = fa_tex_fix(param_21, param_22);\n    vec4 _16998 = base_t;\n    _16998.x = _10978.x;\n    _16998.y = _10978.y;\n    _16998.z = _10978.z;\n    base_t = _16998;\n    vec4 _10992 = (_16998 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _16650 = i.world_normal;\n    vec2 _16673 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11012 = dFdx(i.uv);\n        vec2 _11016 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11012;\n            vec2 param_26 = _11016;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11012;\n            vec2 param_32 = _11016;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11055 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11012;\n            vec2 param_36 = _11016;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11066 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11055.xy, _11055.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11066.xy, _11066.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11125 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11125 * 2.0) - vec3(1.0);\n        bool _11132 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11139;\n        if (_11132)\n        {\n            _11139 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11139 = _11132;\n        }\n        if (_11139)\n        {\n            _16673 = m.xy;\n        }\n        else\n        {\n            vec3 _11148 = m;\n            vec2 _11150 = _11148.xy * fa_mesh_fs_params[6].x;\n            vec3 _17007 = _11148;\n            _17007.x = _11150.x;\n            _17007.y = _11150.y;\n            m = _17007;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _17007;\n            _16650 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11164 = dFdx(i.uv);\n    vec2 _11168 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11164;\n        vec2 param_51 = _11168;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11164;\n        vec2 param_57 = _11168;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11207 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11164;\n        vec2 param_61 = _11168;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11218 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11207.xy, _11207.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11218.xy, _11218.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11276 = fa_tex_fix(param_69, param_70);\n    vec4 _17011 = mrt;\n    _17011.x = _11276.x;\n    _17011.y = _11276.y;\n    _17011.z = _11276.z;\n    mrt = _17011;\n    vec2 _11300 = dFdx(i.uv);\n    vec2 _11304 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11300;\n        vec2 param_74 = _11304;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11300;\n        vec2 param_80 = _11304;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11343 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11300;\n        vec2 param_84 = _11304;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11354 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11343.xy, _11343.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11354.xy, _11354.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11413 = fa_tex_fix(param_92, param_93);\n    vec2 _11425 = dFdx(i.uv);\n    vec2 _11429 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11425;\n        vec2 param_97 = _11429;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11425;\n        vec2 param_103 = _11429;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11468 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11425;\n        vec2 param_107 = _11429;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11479 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11468.xy, _11468.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11479.xy, _11479.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11549 = fa_tex_fix(param_115, param_116);\n    float _16655 = fa_mesh_fs_params[20].x;\n    float _16656 = fa_mesh_fs_params[20].y;\n    float _16659 = fa_mesh_fs_params[20].z;\n    float _16658 = fa_mesh_fs_params[21].w;\n    float _16661 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _16655 *= _11413.y;\n            _16656 *= _11413.z;\n            _16658 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _16659 *= mrt.x;\n            _16661 *= mrt.w;\n        }\n    }\n    return Surface(_10992.xyz, _10992.w, _16650, clamp(fa_mesh_fs_params[5].x * _11276.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11276.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11413.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11549), _16655, _16656, fa_mesh_fs_params[21].xyz, _16658, _16659, fa_mesh_fs_params[20].w, _16661, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _16673);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14442 = fa_light_texel(param);\n    vec2 _14447;\n    if ((level & 1) == 0)\n    {\n        _14447 = _14442.xy;\n    }\n    else\n    {\n        _14447 = _14442.zw;\n    }\n    vec2 _14465 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14479 = min(floor((uv * _14465) * vec2(0.0078125)), ceil(_14465 * vec2(0.0078125)) - vec2(1.0));\n    int _14495 = (int(_14447.x) + (int(_14479.y) * int(_14447.y))) + int(_14479.x);\n    int param_1 = (base_levels + 8) + (_14495 >> 2);\n    vec4 _14503 = fa_light_texel(param_1);\n    int _14506 = _14495 & 3;\n    float _14510;\n    if (_14506 == 0)\n    {\n        _14510 = _14503.x;\n    }\n    else\n    {\n        float _14518;\n        if (_14506 == 1)\n        {\n            _14518 = _14503.y;\n        }\n        else\n        {\n            float _14526;\n            if (_14506 == 2)\n            {\n                _14526 = _14503.z;\n            }\n            else\n            {\n                _14526 = _14503.w;\n            }\n            _14518 = _14526;\n        }\n        _14510 = _14518;\n    }\n    float _14540 = max(_14510 - 1.0, 0.0);\n    float _14544 = floor(_14540 * 0.000244140625);\n    float _14549 = _14540 - (_14544 * 4096.0);\n    float _14553 = floor(_14549 * 0.015625);\n    vec2 _14569 = max(floor(g0.yz * exp2(-_14544)), vec2(1.0));\n    return vec4(((vec2(_14549 - (_14553 * 64.0), _14553) * 136.0) + vec2(4.0)) + clamp((uv * _14569) - (min(floor(_14479 * exp2(float(level) - _14544)), ceil(_14569 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _14569);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _14616 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _14616 - 1;\n    vec4 _14621 = fa_light_texel(param);\n    int param_1 = _14616;\n    vec4 _14626 = fa_light_texel(param_1);\n    int param_2 = _14616 + 1;\n    vec4 _14631 = fa_light_texel(param_2);\n    int param_3 = _14616 + 2;\n    vec4 _14636 = fa_light_texel(param_3);\n    int param_4 = _14616 + 3;\n    vec4 _14641 = fa_light_texel(param_4);\n    int param_5 = _14616 + 4;\n    vec4 _14646 = fa_light_texel(param_5);\n    vec4 _14652 = vec4(world, 1.0);\n    float _14659 = dot(_14626, _14652);\n    vec3 _14666 = dFdx(world);\n    vec3 _14669 = dFdy(world);\n    vec2 _14674 = _14641.xy;\n    vec2 _14677 = (vec3(dot(_14621, _14652), _14659, dot(_14631, _14652)).xz * _14674) + vec2(0.5);\n    bool _14681 = any(lessThan(_14677, vec2(0.0)));\n    bool _14688;\n    if (!_14681)\n    {\n        _14688 = any(greaterThan(_14677, vec2(1.0)));\n    }\n    else\n    {\n        _14688 = _14681;\n    }\n    if (_14688)\n    {\n        return;\n    }\n    vec3 _14694 = _14621.xyz;\n    vec3 _14698 = _14631.xyz;\n    vec2 _14706 = _14636.yz;\n    vec2 _14707 = (vec2(dot(_14694, _14666), dot(_14698, _14666)) * _14674) * _14706;\n    vec2 _14723 = (vec2(dot(_14694, _14669), dot(_14698, _14669)) * _14674) * _14706;\n    float _14727 = dot(_14707, _14707);\n    float _14731 = dot(_14723, _14723);\n    vec4 param_6 = _14636;\n    int param_7 = int(_14636.x + 0.5);\n    vec2 param_8 = _14677;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_14727, _14731), max(_14727, _14731) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _14641.z - 1.0));\n    vec4 _14764 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _14769 = _14764.xy - vec2(0.5);\n    vec2 _14772 = floor(_14769);\n    ivec2 _14773 = ivec2(_14772);\n    vec2 _14784 = _14769 - _14772;\n    vec4 _14791 = texelFetch(fa_emissive_tex_fa_smp, _14773, 0);\n    vec4 _14799 = texelFetch(fa_emissive_tex_fa_smp, _14773 + ivec2(1, 0), 0);\n    vec4 _14807 = texelFetch(fa_emissive_tex_fa_smp, _14773 + ivec2(0, 1), 0);\n    vec4 _14815 = texelFetch(fa_emissive_tex_fa_smp, _14773 + ivec2(1), 0);\n    ivec2 _14822 = _14773 + ivec2(int(_14636.w + 0.5), 0);\n    vec4 _14824 = texelFetch(fa_emissive_tex_fa_smp, _14822, 0);\n    vec4 _14834 = texelFetch(fa_emissive_tex_fa_smp, _14822 + ivec2(1, 0), 0);\n    vec4 _14844 = texelFetch(fa_emissive_tex_fa_smp, _14822 + ivec2(0, 1), 0);\n    vec4 _14854 = texelFetch(fa_emissive_tex_fa_smp, _14822 + ivec2(1), 0);\n    float _14865 = ((_14791.w * 65280.0) + (_14824.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14874 = ((_14799.w * 65280.0) + (_14834.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14883 = ((_14807.w * 65280.0) + (_14844.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14892 = ((_14815.w * 65280.0) + (_14854.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _14899 = _14784.x;\n    float _14907 = _14784.y;\n    float _14910 = _14646.y;\n    float _14925 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_14659 - (_14646.x + (mix(mix(_14865, _14874, _14899), mix(_14883, _14892, _14899), _14907) * _14910))) * _14646.z);\n    if (_14925 <= 0.0)\n    {\n        return;\n    }\n    vec4 _14936 = vec4(_14899);\n    vec4 _14946 = vec4(_14907);\n    vec4 _14947 = mix(mix(_14791, _14799, _14936), mix(_14807, _14815, _14936), _14946);\n    vec4 _14964 = mix(mix(_14824, _14834, _14936), mix(_14844, _14854, _14936), _14946);\n    vec2 _14974 = vec2(1.0) / max(_14674 * _14764.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15012 = (_14964.xy * 2.0) - vec2(1.0);\n    vec3 _15032 = (normalize(vec3(-((mix(_14874 - _14865, _14892 - _14883, _14907) * _14910) / _14974.x), 1.0, -((mix(_14883 - _14865, _14892 - _14874, _14899) * _14910) / _14974.y))) * sqrt(max(1.0 - dot(_15012, _15012), 0.0))) + vec3(_15012.x, 0.0, _15012.y);\n    vec3 _15057;\n    if (_14641.w > 0.5)\n    {\n        vec3 param_10 = _14947.xyz;\n        float param_11 = 1.0;\n        vec3 _15064 = fa_tex_fix(param_10, param_11);\n        _15057 = _15064;\n    }\n    else\n    {\n        _15057 = _14947.xyz;\n    }\n    vec3 _15070 = vec3(_14925);\n    s.albedo = mix(s.albedo, _15057, _15070);\n    s.normal = normalize(mix(s.normal, normalize(((_14694 * _15032.x) + (_14626.xyz * _15032.y)) + (_14698 * _15032.z)), _15070));\n    s.roughness = mix(s.roughness, _14964.z, _14925);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2218 = rect.zw - rect.xy;\n    vec2 _2222 = _2218 * atlas;\n    vec2 _2226 = ddx * _2222;\n    vec2 _2230 = ddy * _2222;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2218), clamp(0.5 * log2(max(max(dot(_2226, _2226), dot(_2230, _2230)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2263 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2270;\n    if (!_2263)\n    {\n        _2270 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2270 = _2263;\n    }\n    if (_2270)\n    {\n        return;\n    }\n    vec3 _2276 = dFdx(world_pos);\n    vec3 _2279 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2283 = fa_cluster_texel(param);\n    int _2287 = int(_2283.w);\n    if (_2287 < 1)\n    {\n        return;\n    }\n    int _2297 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2297;\n    vec4 _2301 = fa_light_texel(param_1);\n    vec2 _2304 = _2301.yz;\n    int _2308 = int(_2301.w);\n    int param_2 = _2297 + 1;\n    vec4 _2313 = fa_light_texel(param_2);\n    float _2314 = _2313.x;\n    int _2320 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2324 = int(_2283.z);\n    vec3 _2589;\n    for (int k = 0; k < _2287; k++)\n    {\n        int _2337 = _2324 + k;\n        int param_3 = _2308 + (_2337 >> 2);\n        int _2354 = (_2297 + 2) + (int(fa_light_texel(param_3)[_2337 & 3]) * 7);\n        int param_4 = _2354 + 6;\n        vec4 _2359 = fa_light_texel(param_4);\n        if (((int(_2359.w + 0.5) >> _2320) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2354;\n        vec4 _2374 = fa_light_texel(param_5);\n        int param_6 = _2354 + 1;\n        vec4 _2379 = fa_light_texel(param_6);\n        int param_7 = _2354 + 2;\n        vec4 _2384 = fa_light_texel(param_7);\n        vec3 _2387 = _2374.xyz;\n        float _2392 = dot(_2387, world_pos) + _2374.w;\n        vec3 _2394 = _2379.xyz;\n        float _2399 = dot(_2394, world_pos) + _2379.w;\n        vec3 _2401 = _2384.xyz;\n        float _2406 = dot(_2401, world_pos) + _2384.w;\n        bool _2411 = abs(_2392) > 0.5;\n        bool _2419;\n        if (!_2411)\n        {\n            _2419 = abs(_2399) > 0.5;\n        }\n        else\n        {\n            _2419 = _2411;\n        }\n        bool _2427;\n        if (!_2419)\n        {\n            _2427 = abs(_2406) > 0.5;\n        }\n        else\n        {\n            _2427 = _2419;\n        }\n        if (_2427)\n        {\n            continue;\n        }\n        float _2442 = clamp(dot(geo_normal, normalize(_2401)) * _2359.z, 0.0, 1.0);\n        if (_2442 <= 0.0)\n        {\n            continue;\n        }\n        float _2462 = (clamp((0.5 - abs(_2406)) * 10.0, 0.0, 1.0) * _2442) * _2359.x;\n        vec2 _2470 = vec2(_2392 + 0.5, 0.5 - _2399);\n        vec2 _2480 = vec2(dot(_2387, _2276), dot(_2394, _2276));\n        vec2 _2490 = vec2(dot(_2387, _2279), dot(_2394, _2279));\n        int param_8 = _2354 + 5;\n        vec4 _2495 = fa_light_texel(param_8);\n        int param_9 = _2354 + 3;\n        vec4 _2500 = fa_light_texel(param_9);\n        int param_10 = _2354 + 4;\n        vec4 _2505 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2495.xyz;\n        bool _2515 = _2500.z > _2500.x;\n        if (_2515)\n        {\n            vec4 param_11 = _2500;\n            vec2 param_12 = _2470;\n            vec2 param_13 = _2304;\n            vec2 param_14 = _2480;\n            vec2 param_15 = _2490;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2314 > 0.5) && (_2314 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2541 = fa_dc_to_linear(param_16);\n                vec4 _16751 = tx;\n                _16751.x = _2541.x;\n                _16751.y = _2541.y;\n                _16751.z = _2541.z;\n                tx = _16751;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2462 * tex_a) * _2495.w, 0.0, 1.0)));\n        if (_2505.z > _2505.x)\n        {\n            vec4 param_17 = _2505;\n            vec2 param_18 = _2470;\n            vec2 param_19 = _2304;\n            vec2 param_20 = _2480;\n            vec2 param_21 = _2490;\n            vec4 _2585 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2314 > 1.5)\n            {\n                vec3 param_22 = _2585.xyz;\n                vec3 _2595 = fa_dc_to_srgb(param_22);\n                _2589 = _2595;\n            }\n            else\n            {\n                _2589 = _2585.xyz;\n            }\n            vec3 _2604 = (_2589 * 2.0) - vec3(1.0);\n            vec2 _2609 = _2604.xy * _2359.y;\n            vec3 _2631 = (normalize(_2387) * _2609.x) + (normalize(_2394) * _2609.y);\n            vec3 _2634 = normalize(normal);\n            normal = normalize(mix(_2634, normalize((_2634 * max(_2604.z, 0.0500000007450580596923828125)) + (_2631 - (_2634 * dot(_2634, _2631)))), vec3(clamp(_2462 * (_2515 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _11878 = ix < org.x;\n    bool _11887;\n    if (!_11878)\n    {\n        _11887 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _11887 = _11878;\n    }\n    bool _11895;\n    if (!_11887)\n    {\n        _11895 = iz < org.y;\n    }\n    else\n    {\n        _11895 = _11887;\n    }\n    bool _11904;\n    if (!_11895)\n    {\n        _11904 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _11904 = _11895;\n    }\n    if (_11904)\n    {\n        return 0.0;\n    }\n    int _11914 = ((ix & 31) * 32) + (iz & 31);\n    int _11919 = base + (_11914 >> 2);\n    vec4 _11930 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_11919 & 1023, _11919 >> 10), 0);\n    int _11933 = _11914 & 3;\n    float _11937;\n    if (_11933 == 0)\n    {\n        _11937 = _11930.x;\n    }\n    else\n    {\n        float _11945;\n        if (_11933 == 1)\n        {\n            _11945 = _11930.y;\n        }\n        else\n        {\n            float _11953;\n            if (_11933 == 2)\n            {\n                _11953 = _11930.z;\n            }\n            else\n            {\n                _11953 = _11930.w;\n            }\n            _11945 = _11953;\n        }\n        _11937 = _11945;\n    }\n    return float(y < (_11937 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _11983 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _11988 = _11983.xz - vec2(0.5);\n    vec2 _11991 = floor(_11988);\n    vec2 _11995 = _11988 - _11991;\n    int _11999 = int(_11991.x);\n    int _12003 = int(_11991.y);\n    int _12007 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12015 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _11999;\n    int param_1 = _12003;\n    float _12023 = _11983.y;\n    float param_2 = _12023;\n    int param_3 = _12007;\n    ivec2 param_4 = _12015;\n    int _12031 = _11999 + 1;\n    int param_5 = _12031;\n    int param_6 = _12003;\n    float param_7 = _12023;\n    int param_8 = _12007;\n    ivec2 param_9 = _12015;\n    int _12045 = _12003 + 1;\n    int param_10 = _11999;\n    int param_11 = _12045;\n    float param_12 = _12023;\n    int param_13 = _12007;\n    ivec2 param_14 = _12015;\n    int param_15 = _12031;\n    int param_16 = _12045;\n    float param_17 = _12023;\n    int param_18 = _12007;\n    ivec2 param_19 = _12015;\n    float _12075 = _11995.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12075), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12075), _11995.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _11665 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _11675 = _11665 + vec3(dot(_11665, _11665.yzx + vec3(33.3300018310546875)));\n    return fract((_11675.x + _11675.y) * _11675.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _11689 = floor(p);\n    vec2 _11692 = fract(p);\n    vec2 _11700 = (_11692 * _11692) * (vec2(3.0) - (_11692 * 2.0));\n    vec2 _11705 = mod(_11689, vec2(period));\n    vec2 _11712 = mod(_11689 + vec2(1.0), vec2(period));\n    vec2 param = _11705;\n    vec2 param_1 = vec2(_11712.x, _11705.y);\n    float _11724 = _11700.x;\n    vec2 param_2 = vec2(_11705.x, _11712.y);\n    vec2 param_3 = _11712;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _11724), mix(fa_hash21(param_2), fa_hash21(param_3), _11724), _11700.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _11767 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_11767 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _11775 = xz * 3.0;\n    vec2 _11781 = mod(floor(_11775), vec2(3840.0));\n    vec2 param = _11781 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _11799 = fract(_11775) - vec2(0.5);\n    vec2 param_1 = _11781 + vec2(3.0);\n    vec2 param_2 = _11781 + vec2(29.0);\n    vec2 _11817 = _11799 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _11781 + vec2(17.0);\n    float _11829 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _11832 = length(_11817);\n    float _11837 = _11832 - (_11829 * 0.3499999940395355224609375);\n    return (_11817 / vec2(max(_11832, 9.9999997473787516355514526367188e-05))) * ((sin(_11837 * 70.0) * (((1.0 - _11829) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_11837)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_11799.x), abs(_11799.y))))) * _11767);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12091 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12091;\n    float _12095 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12095;\n    float _12099 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12099;\n    if (((_12091 <= 0.0) && (_12095 <= 0.0)) && (_12099 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12117 = 1.0 - fa_shelter(param);\n    float _12119 = wet;\n    float _12120 = _12119 * _12117;\n    wet = _12120;\n    float _12122 = snow;\n    float _12123 = _12122 * _12117;\n    snow = _12123;\n    float _12125 = pud;\n    float _12126 = _12125 * _12117;\n    pud = _12126;\n    if (((_12120 <= 0.0) && (_12123 <= 0.0)) && (_12126 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12141 = s.normal;\n    float _12145 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12141).y);\n    float _12148 = s.metallic;\n    float _12150 = 1.0 - clamp(_12148, 0.0, 1.0);\n    float _12154 = 1.0 - _12145;\n    float _12155 = wet * _12154;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12155) * _12150));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12155);\n    float _12178 = (0.300000011920928955078125 * _12155) * _12150;\n    if (_12178 > s.clearcoat)\n    {\n        s.clearcoat = _12178;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12191;\n    if (pud > 0.0)\n    {\n        _12191 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12191 = 0.0;\n    }\n    if (_12191 > 0.0)\n    {\n        vec2 _12209 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12209 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12209 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12242 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12191) * _12154;\n        if (_12242 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12242));\n            float _12257 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12257 > 0.0)\n            {\n                vec2 param_5 = _12209;\n                float param_6 = _12257;\n                float param_7 = fa_footprint;\n                vec2 _12269 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12269.x, 0.0, _12269.y) * _12242);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12242));\n            s.metallic *= (1.0 - _12242);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12242);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12242);\n            s.clearcoat = max(s.clearcoat, _12242);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12145 * 0.949999988079071044921875));\n    s.metallic *= _12154;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12145);\n    s.clearcoat *= _12154;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _865;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _865 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _865 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_865, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _893 = fa_dither_noise();\n        bool _896;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _896 = _893 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _896 = _893 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_896)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _12970 = float(3 << rootLevel);\n    float span = _12970;\n    vec3 _12976 = floor(rel / vec3(_12970));\n    bool _12979 = any(lessThan(_12976, vec3(0.0)));\n    bool _12987;\n    if (!_12979)\n    {\n        _12987 = any(greaterThanEqual(_12976, dims));\n    }\n    else\n    {\n        _12987 = _12979;\n    }\n    if (_12987)\n    {\n        return 0;\n    }\n    int _13007 = int((_12976.x + (dims.x * (_12976.y + (dims.y * _12976.z)))) + 0.5);\n    int param = base + (_13007 / 4);\n    int code = int(fa_light_texel(param)[_13007 & 3]);\n    vec3 org = _12976 * span;\n    int _13025 = rootLevel + 2;\n    for (int k = 0; (k < _13025) && (code > 0); k++)\n    {\n        float _13038 = span;\n        float _13039 = _13038 * 0.5;\n        span = _13039;\n        vec3 _13041 = org;\n        vec3 _13046 = step(_13041 + vec3(_13039), rel);\n        org = _13041 + (_13046 * _13039);\n        int _13064 = int(((_13046.x + (2.0 * _13046.y)) + (4.0 * _13046.z)) + 0.5);\n        int param_1 = (base + code) + (_13064 / 4);\n        code = int(fa_light_texel(param_1)[_13064 & 3]);\n    }\n    int _13081;\n    if (code < 0)\n    {\n        _13081 = -code;\n    }\n    else\n    {\n        _13081 = 0;\n    }\n    return _13081;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6139 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6142 = _6139.x;\n    float _6144 = _6139.z;\n    vec2 e = vec2(_6142, _6144);\n    if (_6139.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6144)) * ((_6142 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6142)) * ((_6144 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13096 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13104 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13112 = fa_light_texel(param_2);\n    float _13116 = max(_13096.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13124 = (fa_world_pos - _13096.xyz) / vec3(_13116);\n    int _13131 = region + int(_13112.x + 0.5);\n    int param_3 = _13131;\n    vec3 param_4 = _13124;\n    vec3 param_5 = _13104.xyz;\n    int param_6 = int(_13104.w + 0.5);\n    int _13145 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13145 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13159 = _13124 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13163 = _13131 + _13145;\n    int param_7 = _13163;\n    vec4 _13165 = fa_light_texel(param_7);\n    bool _13169 = _13165.x < 0.0;\n    int _13172;\n    if (_13169)\n    {\n        _13172 = min(int(_13165.y + 0.5), 8);\n    }\n    else\n    {\n        _13172 = 1;\n    }\n    float _13186 = 0.3257350027561187744140625 * n.y;\n    float _13190 = 0.3257350027561187744140625 * n.z;\n    float _13194 = 0.3257350027561187744140625 * n.x;\n    float _13201 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13208 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13217 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13224 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13237 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13247 = 8 + int(_13112.w);\n    int _13259;\n    float _13415;\n    float _13428;\n    float _13442;\n    for (int i = 0; i < _13172; i++)\n    {\n        if (_13169)\n        {\n            int param_8 = (_13163 + 1) + (i / 4);\n            _13259 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13259 = _13145;\n        }\n        vec4 brick = _13165;\n        if (_13169)\n        {\n            int param_9 = _13131 + _13259;\n            brick = fa_light_texel(param_9);\n        }\n        int _13292 = int(brick.x + 0.5);\n        int _13295 = _13292 & 15;\n        float _13299 = float(1 << _13295);\n        bool _13302 = !_13169;\n        bool _13308;\n        if (_13302)\n        {\n            _13308 = (_13292 & 16) != 0;\n        }\n        else\n        {\n            _13308 = _13302;\n        }\n        bool _13312 = (_13292 & 32) != 0;\n        vec3 spot = _13124;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13169)\n        {\n            vec3 _13321 = spot;\n            vec3 _13330 = clamp(_13321, brick.yzw, brick.yzw + vec3(3.0 * _13299));\n            float _13337 = 1.0 - (length(_13321 - _13330) / _13299);\n            within = _13337;\n            spot = _13330;\n            if (!(_13337 > 0.0))\n            {\n                continue;\n            }\n            float _13347 = 1.0 - within;\n            pull = within / max(_13347 * _13347, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13116 * _13299;\n            info.x = float(_13295);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13374 = (spot - brick.yzw) / vec3(_13299);\n        vec3 _13377 = floor(_13374);\n        vec3 _13378 = clamp(_13377, vec3(0.0), vec3(2.0));\n        vec3 _13383 = clamp(_13374 - _13378, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13247; k++)\n        {\n            float _13401 = float(k & 1);\n            float _13405 = float((k >> 1) & 1);\n            float _13409 = float((k >> 2) & 1);\n            if (_13401 > 0.5)\n            {\n                _13415 = _13383.x;\n            }\n            else\n            {\n                _13415 = 1.0 - _13383.x;\n            }\n            if (_13405 > 0.5)\n            {\n                _13428 = _13383.y;\n            }\n            else\n            {\n                _13428 = 1.0 - _13383.y;\n            }\n            if (_13409 > 0.5)\n            {\n                _13442 = _13383.z;\n            }\n            else\n            {\n                _13442 = 1.0 - _13383.z;\n            }\n            float w = (_13415 * _13428) * _13442;\n            vec3 _13456 = _13378 + vec3(_13401, _13405, _13409);\n            int _13469 = int(((_13456.x + (4.0 * _13456.y)) + (16.0 * _13456.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13131 + _13259) + 1) + (_13469 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13489 = int(blocks[_13469 & 3]);\n            if (_13489 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13489 < 0))\n            {\n                continue;\n            }\n            vec2 _13516 = vec2(float(_13489 % 102) * 10.0, 1024.0 + (float(_13489 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13312)\n            {\n                vec2 param_11 = _13516 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13539 = ((_13159 - (brick.yzw + (_13456 * _13299))) * _13116) - moved;\n            float _13542 = length(_13539);\n            if (_13542 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13551 = _13539 / vec3(_13542);\n                float _13558 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13551, n)) * 0.5);\n                w *= (_13558 * _13558);\n                if (!_13308)\n                {\n                    vec3 param_12 = _13551;\n                    vec2 param_13 = (_13516 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13579 = fa_gi_fetch(param_13);\n                    float _13586 = min(_13542 / _13112.y, 1.0);\n                    float _13589 = _13579.x;\n                    if (_13586 > _13589)\n                    {\n                        float _13602 = max(_13579.y - (_13589 * _13589), 0.0);\n                        float _13607 = _13586 - _13589;\n                        float _13616 = _13602 / max(_13602 + (_13607 * _13607), 9.9999999600419720025001879548654e-13);\n                        w *= ((_13616 * _13616) * _13616);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13516 + vec2(0.5, 10.5);\n            vec4 _13636 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13516 + vec2(1.5, 10.5);\n            vec4 _13641 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13516 + vec2(2.5, 10.5);\n            vec4 _13646 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13516 + vec2(3.5, 10.5);\n            vec4 _13651 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13516 + vec2(4.5, 10.5);\n            vec4 _13656 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13516 + vec2(5.5, 10.5);\n            vec4 _13661 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13516 + vec2(6.5, 10.5);\n            here += ((((((((((_13636.xyz * 0.2820948064327239990234375) + (vec3(_13636.w, _13641.xy) * _13186)) + (vec3(_13641.zw, _13646.x) * _13190)) + (_13646.yzw * _13194)) + (_13651.xyz * _13201)) + (vec3(_13651.w, _13656.xy) * _13208)) + (vec3(_13656.zw, _13661.x) * _13217)) + (_13661.yzw * _13224)) + (fa_gi_fetch(param_20).xyz * _13237)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _13752 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_13752 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_13752 / total));\n        weights += _13752;\n        if (_13302 || (_13752 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13377, vec3(1.0)), 2.0);\n        }\n        if (_13169 && (_13752 > strongest))\n        {\n            strongest = _13752;\n            spacing = _13116 * _13299;\n            info.x = float(_13295);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13112.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _13826 = !moving;\n    bool _13833;\n    if (_13826)\n    {\n        _13833 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _13833 = _13826;\n    }\n    if (_13833)\n    {\n        return;\n    }\n    vec4 _13838 = slot;\n    float _13840 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _13838;\n    spacing = _13840;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _13849 = left * layer.w;\n    bool _13852 = !(left > 0.001000000047497451305389404296875);\n    bool _13859;\n    if (!_13852)\n    {\n        _13859 = !(_13849 > 0.0);\n    }\n    else\n    {\n        _13859 = _13852;\n    }\n    if (_13859)\n    {\n        return;\n    }\n    acc += (layer.xyz * _13849);\n    left -= _13849;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _13877 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _13882 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _13882) && (i < 8); i++)\n    {\n        int param = _13877;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _13924 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _13924;\n        if (!(_13924.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_13882 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _6959 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _6967 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _6970 = int(_6959);\n    int _6973 = int(_6967);\n    float _6983 = _6967 - float(_6973);\n    int _7037 = (_6970 * 9) + _6973;\n    int _7057 = ((_6970 + 1) * 9) + _6973;\n    return mix(mix(_7033[_7037], _7033[_7037 + 1], _6983), mix(_7033[_7057], _7033[_7057 + 1], _6983), _6959 - float(_6970));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _16559 = false;\n    float _16560 = 1.0;\n    float _16561 = 1.0;\n    float _16562 = 1.0;\n    float _16563 = 0.0;\n    float _16564 = 0.0;\n    float _16565 = 0.0;\n    float _16566 = 0.0;\n    float _16568 = 1.0;\n    bool _16569 = false;\n    vec3 _16570 = vec3(0.0);\n    float _16571 = 1.0;\n    float _16572 = 1.0;\n    float _16573 = 1.0;\n    float _16574 = 0.0;\n    float _16575 = 0.0;\n    vec3 _16576 = vec3(1.0, 0.0, 0.0);\n    vec3 _16577 = vec3(0.0, 0.0, 1.0);\n    float _16578 = 1.0;\n    float _16579 = 1.0;\n    bool _16580 = false;\n    float _16581 = 0.0;\n    vec3 _16582 = vec3(1.0, 0.0, 0.0);\n    float _16583 = 0.0;\n    float _16584 = 0.0;\n    vec3 _16585 = vec3(1.0);\n    float _16586 = 0.0;\n    float _7116 = clamp(s.specular, 0.0, 1.0);\n    float _7120 = clamp(s.ior, 1.0, 3.0);\n    bool _7125 = (_7116 != 1.0) || (_7120 != 1.5);\n    bool _7133;\n    if (!_7125)\n    {\n        _7133 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7133 = _7125;\n    }\n    if (_7133)\n    {\n        float _7141 = (_7120 - 1.0) / (_7120 + 1.0);\n        f0 = mix(min(vec3(_7141 * _7141) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7116, s.albedo, vec3(metallic));\n        _16560 = mix(_7116, 1.0, metallic);\n        _16559 = true;\n    }\n    float _7168 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7168 > 0.0)\n    {\n        float _7176 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _16563 = _7168;\n        _16564 = _7176;\n        float _7183 = _7176 * _7176;\n        _16565 = _7183;\n        _16566 = _7183 * _7183;\n        float _7195 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _16568 = _7195;\n        _16561 = 1.0 - (_7168 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7195, 0.0, 1.0), 5.0))));\n        _16559 = true;\n    }\n    vec3 _7214 = max(s.sheen_color, vec3(0.0));\n    float _7223 = max(_7214.x, max(_7214.y, _7214.z));\n    if (_7223 > 0.0)\n    {\n        float _7231 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _16569 = true;\n        _16570 = _7214;\n        _16571 = _7231;\n        _16572 = _7231 * _7231;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7231;\n        float _7248 = fa_sheen_albedo(param, param_1);\n        _16574 = _7248;\n        _16573 = 1.0 - min(_7223 * _7248, 1.0);\n        _16559 = true;\n    }\n    _16562 = _16561 * _16573;\n    float _7267 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7267 != 0.0)\n    {\n        vec3 _7282 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7282;\n        if (dot(_7282, _7282) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7294 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7294.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7294.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7294.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7298 = t;\n        vec3 _7299 = normalize(_7298);\n        t = _7299;\n        vec3 _7324 = normalize((_7299 * cos(s.anisotropy_rotation)) + ((cross(n, _7299) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _16576 = _7324;\n        _16577 = cross(n, _7324);\n        float _7334 = roughness * roughness;\n        float _7340 = mix(_7334, 1.0, _7267 * _7267);\n        bool _7342 = _7267 > 0.0;\n        _16578 = _7342 ? _7340 : _7334;\n        _16579 = _7342 ? _7334 : _7340;\n        _16575 = _7267;\n        _16559 = true;\n    }\n    float _7359 = clamp(s.hair, 0.0, 1.0);\n    if (_7359 > 0.0)\n    {\n        vec3 _7374 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7374;\n        if (dot(_7374, _7374) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7385 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7385.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7385.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7385.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7389 = t_1;\n        vec3 _7390 = normalize(_7389);\n        t_1 = _7390;\n        vec3 _7399 = cross(n, _7390) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _16582 = normalize((t_1 * s.hair_flow.x) + (_7399 * s.hair_flow.y));\n        }\n        else\n        {\n            _16582 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7399 * sin(s.anisotropy_rotation)));\n        }\n        _16580 = true;\n        _16581 = _7359;\n        _16583 = clamp(s.hair_shift, -1.0, 1.0);\n        _16584 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _16585 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _16586 = clamp(s.hair_wrap, 0.0, 1.0) * _7359;\n        _16559 = true;\n    }\n    return FaLayers(_16559, _16560, _16561, _16562, _16563, _16564, _16565, _16566, i.world_normal, _16568, _16569, _16570, _16571, _16572, _16573, _16574, _16575, _16576, _16577, _16578, _16579, _16580, _16581, _16582, _16583, _16584, _16585, _16586);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6119 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6119;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _6771 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _6776 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_6771 > 0.0005000000237487256526947021484375)\n    {\n        if (_6776)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _6771;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _6771;\n        }\n    }\n    bool _6826 = fa_mesh_fs_params[42].w > 0.0;\n    if (_6826)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _6857 = fa_mesh_fs_params[47].w > 0.0;\n    if (_6857)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_6776 || _6826) || _6857)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12357 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12362 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12367 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12372 = fa_light_texel(param_3);\n    bool _12375 = _12372.z < 0.5;\n    bool _12383;\n    if (!_12375)\n    {\n        _12383 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12383 = _12375;\n    }\n    if (_12383)\n    {\n        return vec3(0.0);\n    }\n    float _12390 = max(_12357.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12393 = _12362.xyz;\n    vec3 _12397 = _12357.xyz;\n    vec3 _12401 = (fa_world_pos - _12397) / vec3(_12390);\n    vec3 _12410 = min(_12401 + vec3(0.5), (_12393 - vec3(0.5)) - _12401);\n    float _12419 = min(_12410.x, min(_12410.y, _12410.z));\n    if (!(_12419 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12434 = _12393 - vec3(1.0);\n    vec3 _12435 = clamp(_12401, vec3(0.0), _12434);\n    vec3 _12443 = min(floor(_12435), max(_12393 - vec3(2.0), vec3(0.0)));\n    vec3 _12447 = _12435 - _12443;\n    vec3 _12458 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12390));\n    int _12463 = int(_12367.y + 0.5);\n    float _12468 = 0.3257350027561187744140625 * n.y;\n    float _12472 = 0.3257350027561187744140625 * n.z;\n    float _12476 = 0.3257350027561187744140625 * n.x;\n    float _12483 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12490 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12499 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12506 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12519 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12526 = 8 + int(_12372.w);\n    float _12553;\n    float _12566;\n    float _12580;\n    for (int k = 0; k < _12526; k++)\n    {\n        float _12539 = float(k & 1);\n        float _12543 = float((k >> 1) & 1);\n        float _12547 = float((k >> 2) & 1);\n        if (_12539 > 0.5)\n        {\n            _12553 = _12447.x;\n        }\n        else\n        {\n            _12553 = 1.0 - _12447.x;\n        }\n        if (_12543 > 0.5)\n        {\n            _12566 = _12447.y;\n        }\n        else\n        {\n            _12566 = 1.0 - _12447.y;\n        }\n        if (_12547 > 0.5)\n        {\n            _12580 = _12447.z;\n        }\n        else\n        {\n            _12580 = 1.0 - _12447.z;\n        }\n        float _12590 = (_12553 * _12566) * _12580;\n        if (!(_12590 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12603 = min(_12443 + vec3(_12539, _12543, _12547), _12434);\n        int _12623 = int(((_12367.x + _12603.x) + (_12362.x * (_12603.y + (_12362.y * _12603.z)))) + 0.5);\n        vec2 _12637 = vec2(float(_12623 % _12463) * 10.0, 1024.0 + (float(_12623 / _12463) * 11.0));\n        vec2 param_4 = _12637 + vec2(9.5, 10.5);\n        vec4 _12645 = fa_gi_fetch(param_4);\n        bool _12648 = _12645.y < 0.5;\n        bool _12657;\n        if (!_12648)\n        {\n            _12657 = _12645.x > _12372.y;\n        }\n        else\n        {\n            _12657 = _12648;\n        }\n        if (_12657)\n        {\n            continue;\n        }\n        vec3 _12669 = _12458 - (_12397 + (_12603 * _12390));\n        float _12672 = length(_12669);\n        vec3 _12678 = _12669 / vec3(max(_12672, 9.9999997473787516355514526367188e-05));\n        float _12688 = max(9.9999997473787516355514526367188e-05, (dot(-_12678, n) + 1.0) * 0.5);\n        float w = _12590 * (_12688 * _12688);\n        vec3 param_5 = _12678;\n        vec2 param_6 = (_12637 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _12707 = fa_gi_fetch(param_6);\n        float _12714 = _12672 / max(_12367.z, 9.9999997473787516355514526367188e-05);\n        float _12717 = _12707.x;\n        if (_12714 > _12717)\n        {\n            float _12730 = max(_12707.y - (_12717 * _12717), 0.0);\n            float _12735 = _12714 - _12717;\n            float _12744 = _12730 / max(_12730 + (_12735 * _12735), 9.9999999600419720025001879548654e-13);\n            w *= ((_12744 * _12744) * _12744);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _12637 + vec2(0.5, 10.5);\n        vec2 param_8 = _12637 + vec2(1.5, 10.5);\n        vec2 param_9 = _12637 + vec2(2.5, 10.5);\n        vec2 param_10 = _12637 + vec2(3.5, 10.5);\n        vec2 param_11 = _12637 + vec2(4.5, 10.5);\n        vec2 param_12 = _12637 + vec2(5.5, 10.5);\n        vec2 param_13 = _12637 + vec2(6.5, 10.5);\n        vec2 param_14 = _12637 + vec2(7.5, 10.5);\n        vec2 param_15 = _12637 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12468)) + (fa_gi_fetch(param_9).xyz * _12472)) + (fa_gi_fetch(param_10).xyz * _12476)) + (fa_gi_fetch(param_11).xyz * _12483)) + (fa_gi_fetch(param_12).xyz * _12490)) + (fa_gi_fetch(param_13).xyz * _12499)) + (fa_gi_fetch(param_14).xyz * _12506)) + (fa_gi_fetch(param_15).xyz * _12519)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12419 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _12867;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _12867 = _12372.x;\n    }\n    else\n    {\n        _12867 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12367.w * _12867);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _12887 = fa_mesh_fs_params[71].x > 0.0;\n    bool _12895;\n    if (_12887)\n    {\n        _12895 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _12895 = _12887;\n    }\n    vec4 _12896;\n    if (_12895)\n    {\n        _12896 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _12896 = fa_mesh_fs_params[0];\n    }\n    vec3 _12908 = normalize(_12896.xyz - fa_world_pos);\n    int _12913 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _12918 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _12918) && (k < 8); k++)\n    {\n        int param = _12913 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _12908;\n        vec3 _12943 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _12948 = param_3 * left;\n        acc += (_12943 * _12948);\n        left -= _12948;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14261 = 1.0 - fa_pv_cover;\n    float left = _14261;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14261 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14276 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14276;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14317 = vec4(fa_world_pos, 1.0);\n        vec2 _14336 = vec2(dot(fa_mesh_fs_params[26], _14317), dot(fa_mesh_fs_params[27], _14317)) / vec2(max(dot(fa_mesh_fs_params[28], _14317), 9.9999997473787516355514526367188e-05));\n        float _14345;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14345 = (_14336.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14345 = 0.5 - (_14336.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14336.x * 0.5) + 0.5, _14345) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _8967;\n    if (fa_lm.z > 0.5)\n    {\n        _8967 = 0.0;\n    }\n    else\n    {\n        _8967 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _8983 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_8967 >= 1.0) && (!_8983))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _8998 = fa_light_texel(param_1);\n    bool _9013;\n    if (_8983)\n    {\n        _9013 = (int(_8998.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9013 = _8983;\n    }\n    if (_9013)\n    {\n        return 0.0;\n    }\n    bool _9018 = _8967 < 1.0;\n    bool _9024;\n    if (_9018)\n    {\n        _9024 = _8998.w > 0.5;\n    }\n    else\n    {\n        _9024 = _9018;\n    }\n    return _9024 ? _8967 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9286 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9292;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9292 = normalize(_9286);\n    }\n    else\n    {\n        _9292 = normalize(_9286 - world_pos);\n    }\n    vec3 _9307;\n    if (dot(gn, _9292) < 0.0)\n    {\n        _9307 = -gn;\n    }\n    else\n    {\n        _9307 = gn;\n    }\n    return _9307;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1220 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1233 = (c - (ru * hx)) - p;\n        vec3 _1239 = ru * (2.0 * hx);\n        float _1245 = max(dot(_1239, _1239), 9.9999999392252902907785028219223e-09);\n        float _1249 = dot(_1233, _1239);\n        float t = clamp((-_1249) / _1245, 0.0, 1.0);\n        if (_1220)\n        {\n            float _1264 = dot(r, _1239);\n            float _1270 = _1245 - (_1264 * _1264);\n            if (abs(_1270) > (9.9999997473787516355514526367188e-06 * _1245))\n            {\n                t = clamp(((dot(r, _1233) * _1264) - _1249) / _1270, 0.0, 1.0);\n            }\n        }\n        return (p + _1233) + (_1239 * t);\n    }\n    vec3 q = p;\n    float _1302 = dot(r, axis);\n    bool _1310;\n    if (_1220)\n    {\n        _1310 = abs(_1302) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1310 = _1220;\n    }\n    if (_1310)\n    {\n        float _1320 = dot(c - p, axis) / _1302;\n        if (_1320 > 0.0)\n        {\n            q = p + (r * _1320);\n        }\n    }\n    vec3 _1333 = q - c;\n    vec2 xy = vec2(dot(_1333, ru), dot(_1333, uu));\n    if (shape > 0.5)\n    {\n        float _1348 = length(xy);\n        if (_1348 > hx)\n        {\n            xy *= (hx / _1348);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _913 = abs(d);\n    float _915 = _913.x;\n    float _917 = _913.y;\n    bool _918 = _915 >= _917;\n    bool _926;\n    if (_918)\n    {\n        _926 = _915 >= _913.z;\n    }\n    else\n    {\n        _926 = _918;\n    }\n    int _927;\n    if (_926)\n    {\n        _927 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _940;\n        if (_917 >= _913.z)\n        {\n            _940 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _940 = (d.z > 0.0) ? 4 : 5;\n        }\n        _927 = _940;\n    }\n    return _927;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1139 = dot(d, right);\n    float _1143 = dot(d, up);\n    float _1154;\n    if (((_1139 * _1139) + (_1143 * _1143)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1154 = atan(_1143, _1139) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1154 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1154 - floor(_1154)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1386 = fa_light_base(param);\n    bool _1390 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1386;\n    vec4 _1394 = fa_light_texel(param_1);\n    int param_2 = _1386 + 1;\n    vec4 _1399 = fa_light_texel(param_2);\n    float _1402 = _1399.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1412 = _1390 && (_1402 > 2.5);\n    fa_light_is_area = _1412;\n    bool _1414 = _1402 < 0.5;\n    vec3 l;\n    if (_1414)\n    {\n        l = normalize(_1394.xyz);\n        if (_1390)\n        {\n            int param_3 = _1386 + 6;\n            vec4 _1428 = fa_light_texel(param_3);\n            if (_1428.z > 0.5)\n            {\n                int param_4 = _1386 + 4;\n                vec4 _1438 = fa_light_texel(param_4);\n                int param_5 = _1386 + 5;\n                vec4 _1443 = fa_light_texel(param_5);\n                vec2 param_6 = _1428.xy;\n                vec2 param_7 = fract(vec2(dot(world_pos, _1438.xyz) * _1438.w, (-dot(world_pos, _1443.xyz)) * _1443.w) + vec2(0.5));\n                fa_light_tint = fa_cookie_sample(param_6, param_7);\n            }\n        }\n    }\n    else\n    {\n        vec3 _1473 = _1394.xyz;\n        vec3 _1475 = _1473 - world_pos;\n        vec3 to_light = _1475;\n        float _1478 = length(_1475);\n        float reach = _1478;\n        bool front = true;\n        if (_1412)\n        {\n            int param_8 = _1386 + 7;\n            reach = max(_1478 - fa_light_texel(param_8).w, 0.0);\n            int param_9 = _1386 + 4;\n            vec4 _1502 = fa_light_texel(param_9);\n            int param_10 = _1386 + 5;\n            vec4 _1507 = fa_light_texel(param_10);\n            int param_11 = _1386 + 6;\n            vec4 _1512 = fa_light_texel(param_11);\n            float _1513 = _1512.w;\n            int param_12 = _1386 + 2;\n            vec3 _1520 = normalize(fa_light_texel(param_12).xyz);\n            bool _1522 = _1513 > 1.5;\n            bool _1530;\n            if (!_1522)\n            {\n                _1530 = dot(_1520, to_light) < 0.0;\n            }\n            else\n            {\n                _1530 = _1522;\n            }\n            front = _1530;\n            vec3 r = vec3(0.0);\n            bool _1535 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1543;\n            if (_1535)\n            {\n                _1543 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1543 = _1535;\n            }\n            vec4 _1544;\n            if (_1543)\n            {\n                _1544 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1544 = fa_mesh_fs_params[0];\n            }\n            vec3 _1557 = _1544.xyz - world_pos;\n            bool _1561 = dot(n, n) > 0.5;\n            bool _1569;\n            if (_1561)\n            {\n                _1569 = dot(_1557, _1557) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1569 = _1561;\n            }\n            if (_1569)\n            {\n                r = reflect(-normalize(_1557), normalize(n));\n            }\n            vec3 param_13 = _1473;\n            vec3 param_14 = _1520;\n            vec3 param_15 = _1502.xyz;\n            vec3 param_16 = _1507.xyz;\n            float param_17 = _1502.w;\n            float param_18 = _1507.w;\n            float param_19 = _1513;\n            vec3 param_20 = world_pos;\n            vec3 param_21 = r;\n            to_light = fa_area_point(param_13, param_14, param_15, param_16, param_17, param_18, param_19, param_20, param_21) - world_pos;\n        }\n        float _1605 = length(to_light);\n        dist = _1605;\n        l = to_light / vec3(max(_1605, 9.9999997473787516355514526367188e-05));\n        float _1619 = reach / max(_1394.w, 0.001000000047497451305389404296875);\n        float _1625 = clamp(1.0 - (_1619 * _1619), 0.0, 1.0);\n        float _1627;\n        if (front)\n        {\n            _1627 = _1625 * _1625;\n        }\n        else\n        {\n            _1627 = 0.0;\n        }\n        atten = _1627;\n        bool _1638 = _1402 < 2.5;\n        if ((_1402 > 1.5) && _1638)\n        {\n            int param_22 = _1386 + 2;\n            vec4 _1646 = fa_light_texel(param_22);\n            float _1656 = _1646.w;\n            int param_23 = _1386 + 3;\n            vec4 _1661 = fa_light_texel(param_23);\n            float _1662 = _1661.x;\n            float cos_inner = _1662;\n            if (_1662 > 1.5)\n            {\n                cos_inner = mix(_1656, 1.0, 0.25);\n            }\n            atten *= smoothstep(_1656, cos_inner, dot(-l, normalize(_1646.xyz)));\n        }\n        if (_1390 && (_1402 < 1.5))\n        {\n            int param_24 = _1386 + 6;\n            vec4 _1686 = fa_light_texel(param_24);\n            if (_1686.z > 0.5)\n            {\n                vec3 _1694 = -to_light;\n                int param_25 = _1386 + 4;\n                int param_26 = _1386 + 5;\n                vec3 _1708 = fa_light_texel(param_25).xyz;\n                vec3 _1712 = fa_light_texel(param_26).xyz;\n                vec3 _1721 = vec3(dot(_1694, _1708), dot(_1694, _1712), dot(_1694, cross(_1708, _1712)));\n                vec3 param_27 = _1721;\n                int _1725 = fa_cube_face(param_27);\n                int param_28 = _1725;\n                vec3 param_29;\n                vec3 param_30;\n                fa_cube_face_basis(param_28, param_29, param_30);\n                vec2 _1752 = vec2(dot(_1721, cross(param_29, param_30)), dot(_1721, param_30)) / vec2(max(dot(_1721, param_29), 9.9999997473787516355514526367188e-05));\n                int _1756 = _1725 / 3;\n                vec2 param_31 = _1686.xy + (vec2(float(_1725 - (_1756 * 3)), float(_1756)) * 256.0);\n                vec2 param_32 = vec2(0.5 + (0.5 * _1752.x), 0.5 - (0.5 * _1752.y));\n                fa_light_tint = fa_cookie_sample(param_31, param_32);\n            }\n            int param_33 = _1386 + 7;\n            vec4 _1786 = fa_light_texel(param_33);\n            if (_1786.z > 0.5)\n            {\n                int param_34 = _1386 + 2;\n                int param_35 = _1386 + 4;\n                int param_36 = _1386 + 5;\n                vec2 param_37 = _1786.xy;\n                vec3 param_38 = -l;\n                vec3 param_39 = normalize(fa_light_texel(param_34).xyz);\n                vec3 param_40 = fa_light_texel(param_35).xyz;\n                vec3 param_41 = fa_light_texel(param_36).xyz;\n                atten *= fa_ies_sample(param_37, param_38, param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            if (_1390 && _1638)\n            {\n                int param_42 = _1386 + 6;\n                vec4 _1833 = fa_light_texel(param_42);\n                int param_43 = _1386 + 7;\n                vec4 _1838 = fa_light_texel(param_43);\n                bool _1841 = _1833.z > 0.5;\n                bool _1848;\n                if (!_1841)\n                {\n                    _1848 = _1838.z > 0.5;\n                }\n                else\n                {\n                    _1848 = _1841;\n                }\n                if (_1848)\n                {\n                    int param_44 = _1386 + 2;\n                    vec4 _1855 = fa_light_texel(param_44);\n                    vec3 _1859 = normalize(_1855.xyz);\n                    int param_45 = _1386 + 4;\n                    vec4 _1864 = fa_light_texel(param_45);\n                    int param_46 = _1386 + 5;\n                    vec4 _1869 = fa_light_texel(param_46);\n                    if (_1841)\n                    {\n                        vec3 _1877 = -to_light;\n                        float _1884 = _1855.w;\n                        float _1900 = 0.5 / max(dot(_1877, _1859) * (sqrt(max(1.0 - (_1884 * _1884), 0.0)) / max(_1884, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_47 = _1833.xy;\n                        vec2 param_48 = vec2(0.5 + (dot(_1877, _1864.xyz) * _1900), 0.5 - (dot(_1877, _1869.xyz) * _1900));\n                        fa_light_tint = fa_cookie_sample(param_47, param_48);\n                    }\n                    if (_1838.z > 0.5)\n                    {\n                        vec2 param_49 = _1838.xy;\n                        vec3 param_50 = -l;\n                        vec3 param_51 = _1859;\n                        vec3 param_52 = _1864.xyz;\n                        vec3 param_53 = _1869.xyz;\n                        atten *= fa_ies_sample(param_49, param_50, param_51, param_52, param_53);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _16547 = _1399.xyz * atten;\n    if (_1390)\n    {\n        _16547 *= fa_light_tint;\n    }\n    int _1969;\n    if (_1414)\n    {\n        _1969 = 0;\n    }\n    else\n    {\n        _1969 = ((_1402 > 1.5) && (_1402 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _16547, atten, 1.0, dist, _1969);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _2709;\n    if (i == 0)\n    {\n        _2709 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _2727;\n        if (i == 1)\n        {\n            _2727 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _2735;\n            if (i == 2)\n            {\n                _2735 = fa_shadows[24].z;\n            }\n            else\n            {\n                _2735 = fa_shadows[24].w;\n            }\n            _2727 = _2735;\n        }\n        _2709 = _2727;\n    }\n    return _2709;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3177 = fa_vsm_texel(param);\n    int _3180 = entry & 3;\n    float _3183;\n    if (_3180 == 0)\n    {\n        _3183 = _3177.x;\n    }\n    else\n    {\n        float _3191;\n        if (_3180 == 1)\n        {\n            _3191 = _3177.y;\n        }\n        else\n        {\n            float _3199;\n            if (_3180 == 2)\n            {\n                _3199 = _3177.z;\n            }\n            else\n            {\n                _3199 = _3177.w;\n            }\n            _3191 = _3199;\n        }\n        _3183 = _3191;\n    }\n    return _3183;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3226 = 0.125 * exp2(float(level));\n    float _3232 = exp2(float(got - level));\n    float _3255 = _3226 * _3232;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3226)) + vec2(0.5))) / vec2(_3232)) * _3255), _3255, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3274 = 0.125 * exp2(float(level));\n    vec2 _3283 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3274));\n    float _3285 = _3283.x;\n    bool _3286 = _3285 < 0.0;\n    bool _3293;\n    if (!_3286)\n    {\n        _3293 = _3283.y < 0.0;\n    }\n    else\n    {\n        _3293 = _3286;\n    }\n    bool _3300;\n    if (!_3293)\n    {\n        _3300 = _3285 >= 64.0;\n    }\n    else\n    {\n        _3300 = _3293;\n    }\n    bool _3307;\n    if (!_3300)\n    {\n        _3307 = _3283.y >= 64.0;\n    }\n    else\n    {\n        _3307 = _3300;\n    }\n    if (_3307)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3323 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3283)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3323.y * 64) + _3323.x;\n    float _3335 = fa_vsm_entry(param, param_1);\n    if (_3335 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3347 = (int(_3335 + 0.5) >> 14) & 15;\n    if (_3347 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3347;\n        vec2 param_4 = _3283;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3335);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3283 * _3274), _3274, _3335);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3384 = int(found.w + 0.5);\n    int _3392 = (_3384 & 16383) - 1;\n    int _3398 = int(fa_shadows[44].w + 0.5);\n    float _3402 = found.z * 0.0078125;\n    float _3407;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3407 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3407 = found.z * 0.01171875;\n    }\n    float _3420 = _3407 * b.z;\n    int _3446 = _3392 / _3398;\n    vec2 _3457 = vec2(float(_3392 - (_3446 * _3398)), float(_3446)) * 136.0;\n    uv = ((_3457 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3420)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3457 + vec2(0.5)) / fa_shadows[46].xy, (_3457 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3491 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3496;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3496 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3496 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3420)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3496 * (1.0 + (0.5 * b.w))) / _3491), _3402, _3491, ((_3402 * min(b.w, 3.0)) * 0.5) / _3491);\n    fa_vsm_fresh = float(_3384 >> 18);\n    return (_3384 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3024 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3029 = clamp(dot(n, l), 0.0, 1.0);\n    float _3035 = sqrt(1.0 - (_3029 * _3029));\n    float _3043 = min(_3035 / max(_3029, 0.20000000298023223876953125), 4.0);\n    float _3048;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3048 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3048 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3073 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3048 * _3035)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3073.xy;\n    z = vec4(0.0);\n    float _3081 = _3073.x;\n    bool _3084 = _3081 < rect.x;\n    bool _3093;\n    if (!_3084)\n    {\n        _3093 = _3081 > rect.z;\n    }\n    else\n    {\n        _3093 = _3084;\n    }\n    bool _3102;\n    if (!_3093)\n    {\n        _3102 = _3073.y < rect.y;\n    }\n    else\n    {\n        _3102 = _3093;\n    }\n    bool _3111;\n    if (!_3102)\n    {\n        _3111 = _3073.y > rect.w;\n    }\n    else\n    {\n        _3111 = _3102;\n    }\n    bool _3118;\n    if (!_3111)\n    {\n        _3118 = _3073.z > 1.0;\n    }\n    else\n    {\n        _3118 = _3111;\n    }\n    if (_3118)\n    {\n        return false;\n    }\n    float _3127;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3127 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3127 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3073.z - ((_3127 * (1.0 + (0.5 * _3043))) / _3024), fa_shadows[ci * 1 + 20].x, _3024, ((fa_shadows[ci * 1 + 20].x * min(_3043, 3.0)) * 0.5) / _3024);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _2768 = fa_shadow_depth(param, param_1);\n    float _2772;\n    if (conv.x < 0.5)\n    {\n        _2772 = _2768;\n    }\n    else\n    {\n        _2772 = (conv.y * conv.z) / (conv.z - (_2768 * (conv.z - conv.y)));\n    }\n    return _2772;\n}\n\nfloat fa_shadow_noise()\n{\n    float _2673;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _2673 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _2673 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_2673, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _2818 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _2824 = vec2(cos(_2818), sin(_2818));\n    vec2 dir = _2824;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _2833;\n        if (k < 0.0)\n        {\n            _2833 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _2833 = k;\n        }\n        float _2855 = clamp((_2833 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _2873 = sqrt((float(i) + 0.5) * 0.0625) * _2855;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _2873));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _2887 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_2887 < (zr - (_2873 * plane)))\n            {\n                sum += _2887;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _2915 = sum / cnt;\n        float _2925;\n        if (k < 0.0)\n        {\n            _2925 = (-k) / max(_2915, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _2925 = k;\n        }\n        fa_shadow_want = ((max(zr - _2915, 0.0) * unit) * _2925) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _2824;\n    }\n    float lit = 0.0;\n    int _2959 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _2959; i_1++)\n    {\n        float _2978 = sqrt((float(i_1) + 0.5) / float(_2959)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _2978));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_2978 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_2959);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4480 = int(fa_shadows[25].x + 0.5);\n    if (_4480 < 1)\n    {\n        return 1.0;\n    }\n    bool _4489 = fa_shadows[29].y > 0.5;\n    float _4499 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4502;\n    if (_4489)\n    {\n        _4502 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4480 - 1;\n        _4502 = fa_shadow_split_at(param);\n    }\n    if (_4499 > _4502)\n    {\n        return 1.0;\n    }\n    int _4524 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4489)\n    {\n        int _4541 = int(fa_shadows[45].w + 0.5);\n        float _4556 = log2(max(((fa_shadows[45].x * _4499) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4561 = clamp(int(floor(_4556)), 0, _4541);\n        own = _4561;\n        if (((fa_shadows[25].y > 0.0) && (_4556 > 0.0)) && (_4561 < _4541))\n        {\n            t = clamp((fract(_4556) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4586 = (_4524 == 2) && (own < _4541);\n        wide = _4586;\n        int _4588;\n        if (_4586)\n        {\n            _4588 = min((own + 2), _4541);\n        }\n        else\n        {\n            _4588 = own;\n        }\n        m = _4588;\n        end = _4541 + 1;\n        tries = _4541 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4604 = _4480 > 1;\n        bool _4611;\n        if (_4604)\n        {\n            _4611 = _4499 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4611 = _4604;\n        }\n        if (_4611)\n        {\n            m = 1;\n        }\n        bool _4615 = _4480 > 2;\n        bool _4622;\n        if (_4615)\n        {\n            _4622 = _4499 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4622 = _4615;\n        }\n        if (_4622)\n        {\n            m = 2;\n        }\n        bool _4626 = _4480 > 3;\n        bool _4633;\n        if (_4626)\n        {\n            _4633 = _4499 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4633 = _4626;\n        }\n        if (_4633)\n        {\n            m = 3;\n        }\n        int _4637 = min(_4480, 4);\n        end = _4637;\n        tries = _4637;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4489)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _4673 = clamp(dot(n, l), 0.0, 1.0);\n        float _4679 = sqrt(1.0 - (_4673 * _4673));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _4679, min(_4679 / max(_4673, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _4772;\n    int _4843;\n    float _4871;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4489)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _4726 = fa_vsm_page_at(param_1, param_2);\n            float _4728 = _4726.w;\n            bool _4729 = _4728 >= 0.0;\n            has = _4729;\n            none = (_4728 > (-1.5)) && (!_4729);\n            if (_4729)\n            {\n                vec4 param_3 = _4726;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _4749 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _4749;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _4765 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _4765;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _4772 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _4772 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4524;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _4772;\n            float _4814 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _4814;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _4843 = end;\n            }\n            else\n            {\n                _4843 = m + 1;\n            }\n            m = _4843;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4489)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _4871 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _4871 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _4890 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _4871, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4499 - (fa_shadow_split_at(param_29) - _4890)) / _4890, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4489)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4489)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _4939 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4499 - (fa_shadows[24].x - _4939)) / _4939, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _4960;\n        if ((found + 1) < _4480)\n        {\n            _4960 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _4960 = 1.0;\n        }\n        s = mix(s, _4960, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5134 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5140;\n    if (_5134)\n    {\n        _5140 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5140 = _5134;\n    }\n    if (_5140)\n    {\n        float _5154 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5162 = vec4(fa_world_pos, 1.0);\n        float _5168 = dot(fa_mesh_fs_params[28], _5162);\n        if (_5168 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5187 = vec2(dot(fa_mesh_fs_params[26], _5162), dot(fa_mesh_fs_params[27], _5162)) / vec2(_5168);\n            float _5192 = (_5187.x * 0.5) + 0.5;\n            float _5196;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5196 = (_5187.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5196 = 0.5 - (_5187.y * 0.5);\n            }\n            bool _5212 = _5192 >= 0.0;\n            bool _5218;\n            if (_5212)\n            {\n                _5218 = _5192 < 1.0;\n            }\n            else\n            {\n                _5218 = _5212;\n            }\n            bool _5224;\n            if (_5218)\n            {\n                _5224 = _5196 >= 0.0;\n            }\n            else\n            {\n                _5224 = _5218;\n            }\n            bool _5230;\n            if (_5224)\n            {\n                _5230 = _5196 < 1.0;\n            }\n            else\n            {\n                _5230 = _5224;\n            }\n            if (_5230)\n            {\n                vec4 _5254 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5192, _5196) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5257 = _5254.w > 0.5;\n                bool _5273;\n                if (_5257)\n                {\n                    _5273 = abs(_5154 - _5254.x) <= (((0.00200000009499490261077880859375 * _5154) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5273 = _5257;\n                }\n                if (_5273)\n                {\n                    rt_hit = true;\n                    rt_vis = _5254.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5282 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5282)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5295 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5295;\n    }\n    if (rt_hit)\n    {\n        float _5300;\n        if (_5282)\n        {\n            _5300 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5300 = rt_vis;\n        }\n        return _5300;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5318 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5325 = texelFetch(fa_screen_tex_fa_shadow_smp, _5318, 0);\n    bool _5328 = _5325.w > 0.5;\n    bool _5338;\n    if (_5328)\n    {\n        _5338 = abs(d - _5325.x) <= tol;\n    }\n    else\n    {\n        _5338 = _5328;\n    }\n    if (_5338)\n    {\n        best = min(best, mod(floor(_5325.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5318;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3555 = int(face.y + 0.5);\n    int _3566 = 32 >> _3555;\n    int _3569 = 32 >> ((want < _3555) ? _3555 : want);\n    int n = _3569;\n    vec2 _3581 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3593 = ivec2(clamp(floor(_3581 * float(_3569)), vec2(0.0), vec2(float(_3569 - 1))));\n    ivec2 page = _3593;\n    int _3611 = (((((_3566 * _3566) - (_3569 * _3569)) * 4) / 3) + (_3593.y * _3569)) + _3593.x;\n    int param = int(face.x + 0.5) + (_3611 >> 2);\n    vec4 _3621 = fa_light_texel(param);\n    int _3624 = _3611 & 3;\n    float _3628;\n    if (_3624 == 0)\n    {\n        _3628 = _3621.x;\n    }\n    else\n    {\n        float _3636;\n        if (_3624 == 1)\n        {\n            _3636 = _3621.y;\n        }\n        else\n        {\n            float _3644;\n            if (_3624 == 2)\n            {\n                _3644 = _3621.z;\n            }\n            else\n            {\n                _3644 = _3621.w;\n            }\n            _3636 = _3644;\n        }\n        _3628 = _3636;\n    }\n    if (_3628 < 0.5)\n    {\n        return -1;\n    }\n    int _3663 = int(_3628 + 0.5);\n    int _3667 = (_3663 >> 14) & 15;\n    int _3669 = 32 >> _3667;\n    n = _3669;\n    float _3672 = float(_3669);\n    page = ivec2(clamp(floor(_3581 * _3672), vec2(0.0), vec2(float(_3669 - 1))));\n    int _3684 = (_3663 & 16383) - 1;\n    int _3689 = int(fa_shadows[44].w + 0.5);\n    float _3700 = ((2.0 * face.z) * q.z) / (_3672 * 128.0);\n    float _3705;\n    if (biases.y > 0.0)\n    {\n        _3705 = biases.y;\n    }\n    else\n    {\n        _3705 = 1.5 * _3700;\n    }\n    vec3 _3719 = q + (dq * _3705);\n    float _3727 = _3719.z;\n    int _3747 = _3684 / _3689;\n    vec2 _3757 = vec2(float(_3684 - (_3747 * _3689)), float(_3747)) * 136.0;\n    uv = ((_3757 + vec2(4.0)) + clamp(((((_3719.xy / vec2((2.0 * face.z) * max(_3727, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3757 + vec2(0.5)) / fa_shadows[46].xy, (_3757 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3787;\n    if (biases.x > 0.0)\n    {\n        _3787 = biases.x;\n    }\n    else\n    {\n        _3787 = 1.5 * _3700;\n    }\n    z = vec4(_3727 - (_3787 * (1.0 + (0.5 * biases.z))), _3700, (_3700 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_3663 >> 18);\n    return _3667;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _3821 = fa_mesh_fs_params[5].z < 0.5;\n    bool _3828;\n    if (!_3821)\n    {\n        _3828 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _3828 = _3821;\n    }\n    if (_3828)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _3841 = fa_light_texel(param);\n    float _3842 = _3841.x;\n    if (_3842 < 0.0)\n    {\n        return 1.0;\n    }\n    int _3851 = int(_3842 + 0.5);\n    int param_1 = _3851;\n    vec4 _3855 = fa_light_texel(param_1);\n    int param_2 = _3851 + 1;\n    vec4 _3860 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _3863 = _3855.y;\n    if (_3863 > 0.0)\n    {\n        float _3880 = 1.0 - smoothstep(0.75 * _3863, _3863, length(world - fa_shadows[27].xyz));\n        fade = _3880;\n        if (_3880 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _3888 = _3855.x;\n    bool _3889 = _3888 > 2.5;\n    int face = 0;\n    bool _3893 = _3888 > 3.5;\n    bool _3905;\n    if (!_3893)\n    {\n        bool _3898 = !_3889;\n        bool _3904;\n        if (_3898)\n        {\n            _3904 = _3888 > 1.5;\n        }\n        else\n        {\n            _3904 = _3898;\n        }\n        _3905 = _3904;\n    }\n    else\n    {\n        _3905 = _3893;\n    }\n    if (_3905)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _3919 = clamp(dot(n, l), 0.0, 1.0);\n    float _3925 = sqrt(1.0 - (_3919 * _3919));\n    int _3930 = int(_3855.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_3889)\n    {\n        int param_4 = _3851 + 2;\n        vec4 _3949 = fa_light_texel(param_4);\n        int param_5 = (_3851 + 3) + face;\n        vec4 _3956 = fa_light_texel(param_5);\n        if (_3956.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _3967 = world - lpos;\n        vec3 axis;\n        if (_3893)\n        {\n            int param_6 = face;\n            vec3 param_7 = _3967;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _3925;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _3851 + 4;\n            vec3 _3997 = fa_light_texel(param_12).xyz;\n            int param_13 = _3851 + 5;\n            vec3 _4003 = fa_light_texel(param_13).xyz;\n            int param_14 = _3851 + 6;\n            vec3 _4009 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_3967, _3997), dot(_3967, _4003), dot(_3967, _4009));\n            vec3 _4029 = vec3(dot(n, _3997), dot(n, _4003), dot(n, _4009));\n            axis = _4029;\n            dq = _4029 * _3925;\n        }\n        planes = _3949.xy;\n        bool _4039 = q.z < _3949.x;\n        bool _4048;\n        if (!_4039)\n        {\n            _4048 = q.z > planes.y;\n        }\n        else\n        {\n            _4048 = _4039;\n        }\n        bool _4061;\n        if (!_4048)\n        {\n            _4061 = abs(q.x) > (_3949.w * q.z);\n        }\n        else\n        {\n            _4061 = _4048;\n        }\n        bool _4074;\n        if (!_4061)\n        {\n            _4074 = abs(q.y) > (_3949.w * q.z);\n        }\n        else\n        {\n            _4074 = _4061;\n        }\n        if (_4074)\n        {\n            return 1.0;\n        }\n        float _4081 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_3860.xy, min(sqrt(1.0 - (_4081 * _4081)) / max(abs(dot(n, _3967)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_3956.xy, _3949.w, 0.0);\n        int _4154 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_3949.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _3860.z)), int(_3956.z + 0.5), 5);\n        own = _4154;\n        bool _4159 = (_3930 == 2) && (_4154 < 5);\n        wide = _4159;\n        tries = _4159 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4168 = (_3851 + 2) + (face * 6);\n        int param_15 = _4168;\n        int param_16 = _4168 + 1;\n        int param_17 = _4168 + 3;\n        vec4 _4182 = fa_light_texel(param_17);\n        int param_18 = _4168 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4168 + 5;\n        vec4 _4191 = fa_light_texel(param_19);\n        float _4203 = _4191.x * max(dot(_4182, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4220 = clamp(dot(n, _4182.xyz), -1.0, 1.0);\n        float _4239 = min(sqrt(1.0 - (_4220 * _4220)) / max(abs(dot(n, world - lpos)) / max(dot(_4182, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4242 = _3860.y;\n        float _4244;\n        if (_4242 > 0.0)\n        {\n            _4244 = _4242;\n        }\n        else\n        {\n            _4244 = 1.5 * _4203;\n        }\n        vec4 _4264 = vec4(world + (n * (_4244 * _3925)), 1.0);\n        float _4268 = dot(_4182, _4264);\n        if (_4268 < _4191.y)\n        {\n            return 1.0;\n        }\n        vec2 _4285 = vec2(dot(fa_light_texel(param_15), _4264), dot(fa_light_texel(param_16), _4264)) / vec2(_4268);\n        uv = _4285;\n        bool _4290 = _4285.x < rect.x;\n        bool _4299;\n        if (!_4290)\n        {\n            _4299 = uv.x > rect.z;\n        }\n        else\n        {\n            _4299 = _4290;\n        }\n        bool _4308;\n        if (!_4299)\n        {\n            _4308 = uv.y < rect.y;\n        }\n        else\n        {\n            _4308 = _4299;\n        }\n        bool _4317;\n        if (!_4308)\n        {\n            _4317 = uv.y > rect.w;\n        }\n        else\n        {\n            _4317 = _4308;\n        }\n        if (_4317)\n        {\n            return 1.0;\n        }\n        float _4323 = _3860.x;\n        float _4325;\n        if (_4323 > 0.0)\n        {\n            _4325 = _4323;\n        }\n        else\n        {\n            _4325 = 1.5 * _4203;\n        }\n        z = vec4(_4268 - (_4325 * (1.0 + (0.5 * _4239))), _4203, (_4203 * min(_4239, 3.0)) * 0.5, 0.0);\n        planes = _4191.yz;\n    }\n    float s = -1.0;\n    int _4365;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4397;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_3889)\n        {\n            if (wide)\n            {\n                _4365 = min((own + 2), 5);\n            }\n            else\n            {\n                _4365 = own;\n            }\n            int param_20 = _4365;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4386 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4386;\n            if (_4386 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4397 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4397 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _3930;\n        float param_37 = _3855.w;\n        float param_38 = _4397;\n        float _4440 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4440 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4440;\n        if (_3889)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4460;\n    if (s < 0.0)\n    {\n        _4460 = 1.0;\n    }\n    else\n    {\n        _4460 = mix(1.0, s, fade);\n    }\n    return _4460;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5702 = fa_mesh_fs_params[25].w > 0.5;\n    bool _5708;\n    if (_5702)\n    {\n        _5708 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5708 = _5702;\n    }\n    bool _5714;\n    if (_5708)\n    {\n        _5714 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _5714 = _5708;\n    }\n    if (_5714)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _5726 = fa_light_texel(param);\n        float _5727 = _5726.z;\n        if (_5727 > 0.5)\n        {\n            traced = true;\n            float _5740 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _5745 = fa_rt_slope;\n            float _5746 = ((0.00200000009499490261077880859375 * _5740) + 0.00999999977648258209228515625) + _5745;\n            vec4 _5752 = vec4(world, 1.0);\n            float _5757 = dot(fa_mesh_fs_params[28], _5752);\n            if (_5757 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _5774 = vec2(dot(fa_mesh_fs_params[26], _5752), dot(fa_mesh_fs_params[27], _5752)) / vec2(_5757);\n                float _5779 = (_5774.x * 0.5) + 0.5;\n                float _5783;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _5783 = (_5774.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _5783 = 0.5 - (_5774.y * 0.5);\n                }\n                bool _5799 = _5779 >= 0.0;\n                bool _5805;\n                if (_5799)\n                {\n                    _5805 = _5779 < 1.0;\n                }\n                else\n                {\n                    _5805 = _5799;\n                }\n                bool _5811;\n                if (_5805)\n                {\n                    _5811 = _5783 >= 0.0;\n                }\n                else\n                {\n                    _5811 = _5805;\n                }\n                bool _5817;\n                if (_5811)\n                {\n                    _5817 = _5783 < 1.0;\n                }\n                else\n                {\n                    _5817 = _5811;\n                }\n                if (_5817)\n                {\n                    ivec2 _5824 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _5835 = clamp(ivec2(vec2(_5779, _5783) * fa_mesh_fs_params[24].zw), ivec2(0), _5824 - ivec2(1));\n                    float _5839;\n                    if (_5727 < 1.5)\n                    {\n                        _5839 = 1.0;\n                    }\n                    else\n                    {\n                        _5839 = (_5727 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _5854 = texelFetch(fa_screen_tex_fa_shadow_smp, _5835, 0);\n                    bool _5857 = _5854.w > 0.5;\n                    bool _5867;\n                    if (_5857)\n                    {\n                        _5867 = abs(_5740 - _5854.x) <= _5746;\n                    }\n                    else\n                    {\n                        _5867 = _5857;\n                    }\n                    if (_5867)\n                    {\n                        best = mod(floor(_5854.z / _5839), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _5835;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _5835 + ivec2(-1);\n                        ivec2 param_2 = _5824;\n                        float param_3 = _5740;\n                        float param_4 = _5746;\n                        float param_5 = _5839;\n                        float param_6 = best;\n                        float _5892 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _5892;\n                        ivec2 param_7 = _5835 + ivec2(0, -1);\n                        ivec2 param_8 = _5824;\n                        float param_9 = _5740;\n                        float param_10 = _5746;\n                        float param_11 = _5839;\n                        float param_12 = _5892;\n                        float _5906 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _5906;\n                        ivec2 param_13 = _5835 + ivec2(1, -1);\n                        ivec2 param_14 = _5824;\n                        float param_15 = _5740;\n                        float param_16 = _5746;\n                        float param_17 = _5839;\n                        float param_18 = _5906;\n                        float _5920 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _5920;\n                        ivec2 param_19 = _5835 + ivec2(-1, 0);\n                        ivec2 param_20 = _5824;\n                        float param_21 = _5740;\n                        float param_22 = _5746;\n                        float param_23 = _5839;\n                        float param_24 = _5920;\n                        float _5934 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _5934;\n                        ivec2 param_25 = _5835 + ivec2(1, 0);\n                        ivec2 param_26 = _5824;\n                        float param_27 = _5740;\n                        float param_28 = _5746;\n                        float param_29 = _5839;\n                        float param_30 = _5934;\n                        float _5948 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _5948;\n                        ivec2 param_31 = _5835 + ivec2(-1, 1);\n                        ivec2 param_32 = _5824;\n                        float param_33 = _5740;\n                        float param_34 = _5746;\n                        float param_35 = _5839;\n                        float param_36 = _5948;\n                        float _5962 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _5962;\n                        ivec2 param_37 = _5835 + ivec2(0, 1);\n                        ivec2 param_38 = _5824;\n                        float param_39 = _5740;\n                        float param_40 = _5746;\n                        float param_41 = _5839;\n                        float param_42 = _5962;\n                        float _5976 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _5976;\n                        ivec2 param_43 = _5835 + ivec2(1);\n                        ivec2 param_44 = _5824;\n                        float param_45 = _5740;\n                        float param_46 = _5746;\n                        float param_47 = _5839;\n                        float param_48 = _5976;\n                        float _5990 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _5990;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _5993 = !traced;\n    bool _6000;\n    if (!_5993)\n    {\n        _6000 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6000 = _5993;\n    }\n    if (_6000)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _6013 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _6013;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8144 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8151;\n    if (!_8144)\n    {\n        _8151 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8151 = _8144;\n    }\n    if (_8151)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8164 = fa_light_texel(param);\n    float _8165 = _8164.y;\n    float len = _8165;\n    if (_8165 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8175 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8183;\n    if (_8175)\n    {\n        _8183 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8183 = _8175;\n    }\n    vec4 _8184;\n    if (_8183)\n    {\n        _8184 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8184 = fa_mesh_fs_params[0];\n    }\n    float _8195 = length(world - _8184.xyz);\n    float _8204 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8195);\n    if (_8204 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8210 = len;\n    float _8213 = min(_8210, 0.89999997615814208984375 * dist);\n    len = _8213;\n    float _8218 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8195);\n    float _8223 = _8218 + (0.5 * _8213);\n    vec3 _8229 = world + (gn * _8218);\n    float _8231 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8292;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8246 = (float(k) + _8231) * 0.083333335816860198974609375;\n        vec3 _8254 = _8229 + (l * (_8246 * len));\n        vec4 _8260 = vec4(_8254, 1.0);\n        float _8265 = dot(fa_mesh_fs_params[28], _8260);\n        if (_8265 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8283 = vec2(dot(fa_mesh_fs_params[26], _8260), dot(fa_mesh_fs_params[27], _8260)) / vec2(_8265);\n        float _8287 = _8283.x * 0.5;\n        float _8288 = _8287 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8292 = (_8283.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8292 = 0.5 - (_8283.y * 0.5);\n        }\n        bool _8308 = _8288 < 0.0;\n        bool _8315;\n        if (!_8308)\n        {\n            _8315 = _8288 >= 1.0;\n        }\n        else\n        {\n            _8315 = _8308;\n        }\n        bool _8322;\n        if (!_8315)\n        {\n            _8322 = _8292 < 0.0;\n        }\n        else\n        {\n            _8322 = _8315;\n        }\n        bool _8329;\n        if (!_8322)\n        {\n            _8329 = _8292 >= 1.0;\n        }\n        else\n        {\n            _8329 = _8322;\n        }\n        if (_8329)\n        {\n            break;\n        }\n        vec4 _8353 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8288, _8292) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8353.w < 0.5)\n        {\n            continue;\n        }\n        float _8371 = (dot(fa_mesh_fs_params[29].xyz, _8254) + fa_mesh_fs_params[29].w) - _8353.x;\n        if ((_8371 > _8218) && (_8371 < _8223))\n        {\n            occ = max(occ, (1.0 - (_8246 * _8246)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8288, 0.5 - _8287), min(_8292, 1.0 - _8292))));\n        }\n    }\n    return 1.0 - (occ * _8204);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9091 = fa_baked_keep(param);\n    if (_9091 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9117 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _16630 = _9117.color;\n    float _16631 = _9117.attenuation;\n    float _16632 = _9117.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9121 = shadow_always || fa_light_is_area;\n    bool _9128;\n    if (!_9121)\n    {\n        _9128 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9128 = _9121;\n    }\n    bool _9137;\n    if (!_9128)\n    {\n        _9137 = dot(seen, _9117.direction) > 0.0;\n    }\n    else\n    {\n        _9137 = _9128;\n    }\n    bool _9146;\n    if (!_9137)\n    {\n        _9146 = dot(coat, _9117.direction) > 0.0;\n    }\n    else\n    {\n        _9146 = _9137;\n    }\n    bool _9153;\n    if (_9146)\n    {\n        _9153 = _9117.type == 0;\n    }\n    else\n    {\n        _9153 = _9146;\n    }\n    if (_9153 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9117.direction;\n        float _9164 = fa_shadow_factor(param_5, param_6);\n        _16632 = _9164;\n        _16630 = (_16630 * _9164) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9181;\n        if (_9146)\n        {\n            _9181 = _9117.type != 0;\n        }\n        else\n        {\n            _9181 = _9146;\n        }\n        bool _9187;\n        if (_9181)\n        {\n            _9187 = _16631 > 0.0;\n        }\n        else\n        {\n            _9187 = _9181;\n        }\n        if (_9187)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9117.direction;\n            float _9206 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _16632 = _9206;\n            _16630 = (_16630 * _9206) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9225;\n    if (_9146)\n    {\n        _9225 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9225 = _9146;\n    }\n    bool _9231;\n    if (_9225)\n    {\n        _9231 = _16631 > 0.0;\n    }\n    else\n    {\n        _9231 = _9225;\n    }\n    if (_9231)\n    {\n        float _9238;\n        if (_9117.type == 0)\n        {\n            _9238 = 1000000000.0;\n        }\n        else\n        {\n            _9238 = _9117._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9117.direction;\n        float param_18 = _9238;\n        float _9256 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _16632 *= _9256;\n        _16630 *= _9256;\n    }\n    float _9269 = _16631;\n    float _9270 = _9269 * _9091;\n    _16631 = _9270;\n    vec3 _9274 = _16630;\n    vec3 _9275 = _9274 * _9091;\n    _16630 = _9275;\n    return LightSample(_9117.direction, _9275, _9270, _16632, _9117._distance, _9117.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9346 = v - (n * dot(v, n));\n    vec3 t = _9346;\n    float _9350 = dot(_9346, _9346);\n    float l2 = _9350;\n    if (_9350 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9360;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9360 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9360 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9360;\n        l2 = dot(_9360, _9360);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _9747;\n    if ((j == 0) || (j == 7))\n    {\n        _9747 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9757;\n        if ((j == 3) || (j == 4))\n        {\n            _9757 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9757 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9747 = _9757;\n    }\n    float _9778;\n    if ((j == 1) || (j == 2))\n    {\n        _9778 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _9787;\n        if ((j == 5) || (j == 6))\n        {\n            _9787 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _9787 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _9778 = _9787;\n    }\n    return (pc + (ex * _9747)) + (ey * _9778);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9395 = dot(a, a);\n    float _9399 = dot(b, b);\n    if ((_9395 < 1.0000000195414813782625560981111e-24) || (_9399 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9413 = a * inversesqrt(_9395);\n    vec3 _9418 = b * inversesqrt(_9399);\n    float _9422 = dot(_9413, _9418);\n    float _9425 = abs(_9422);\n    float g = (((((((((((0.0416471660137176513671875 * _9425) - 0.1924748718738555908203125) * _9425) + 0.4179156124591827392578125) * _9425) - 0.616057217121124267578125) * _9425) + 0.777722418308258056640625) * _9425) - 0.999542415142059326171875) * _9425) + 1.570791721343994140625;\n    if (_9422 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9422 * _9422), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9413, _9418) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9482 = a.z > 0.0;\n    bool _9486 = b.z > 0.0;\n    if (_9482 && _9486)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9482 != _9486)\n        {\n            vec3 _9521 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9521.z = 0.0;\n            if (_9482)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9521;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9521;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9521;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9521;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9570 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9596 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _9622 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _9648 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9570;\n    vec3 param_1 = _9596;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9596;\n    vec3 param_7 = _9622;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _9622;\n    vec3 param_13 = _9648;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _9648;\n    vec3 param_19 = _9570;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _9816 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _9834;\n    for (int k = 0; k < (2 * _9816); k++)\n    {\n        bool _9831 = k >= _9816;\n        if (_9831)\n        {\n            _9834 = k - _9816;\n        }\n        else\n        {\n            _9834 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_9816 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _9880 = 2 * _9834;\n            int param_4 = _9880 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _9880 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _9880 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _9917 = bvec4(_9831);\n        vec4 param_16 = vec4(_9917.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _9917.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _9917.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _9917.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _9928 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_9831)\n        {\n            vec2 _16964 = sum;\n            _16964.y = _16964.y + _9928;\n            sum = _16964;\n        }\n        else\n        {\n            vec2 _16967 = sum;\n            _16967.x = _16967.x + _9928;\n            sum = _16967;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _9952 = fa_light_base(param);\n    int param_1 = _9952;\n    int param_2 = _9952 + 1;\n    int param_3 = _9952 + 2;\n    int param_4 = _9952 + 4;\n    vec4 _9974 = fa_light_texel(param_4);\n    int param_5 = _9952 + 5;\n    vec4 _9979 = fa_light_texel(param_5);\n    int param_6 = _9952 + 6;\n    vec4 _9984 = fa_light_texel(param_6);\n    float _9985 = _9984.w;\n    vec3 _9990 = fa_light_texel(param_1).xyz - world_pos;\n    bool _9992 = _9985 < 1.5;\n    bool _9999;\n    if (_9992)\n    {\n        _9999 = dot(normalize(fa_light_texel(param_3).xyz), _9990) >= 0.0;\n    }\n    else\n    {\n        _9999 = _9992;\n    }\n    if (_9999)\n    {\n        return vec3(0.0);\n    }\n    bool _10008 = (_9985 > 0.5) && _9992;\n    float _10012 = _10008 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10015 = _9974.xyz;\n    float _10017 = _9974.w;\n    vec3 _10023 = _9979.xyz;\n    float _10025 = _9979.w;\n    vec3 up = _10023 * (_10025 * _10012);\n    float _10031;\n    if (_10008)\n    {\n        _10031 = (3.1415927410125732421875 * _10017) * _10017;\n    }\n    else\n    {\n        _10031 = (4.0 * _10017) * _10025;\n    }\n    if (_9985 > 1.5)\n    {\n        vec3 _10057 = cross(_10015, -_9990);\n        vec3 perp = _10057;\n        float _10061 = dot(_10057, _10057);\n        vec3 _10064;\n        if (_10061 > 1.0000000133514319600180897396058e-10)\n        {\n            _10064 = perp * inversesqrt(_10061);\n        }\n        else\n        {\n            _10064 = _10023;\n        }\n        perp = _10064;\n        up = _10064 * _10025;\n    }\n    float _10085 = max(_10031, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10095 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10095;\n    vec3 param_10 = n;\n    vec3 param_11 = _9990;\n    vec3 param_12 = _10095;\n    vec3 param_13 = n;\n    vec3 param_14 = _10015 * (_10017 * _10012);\n    vec3 param_15 = _10095;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10126 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10126;\n    vec2 param_21 = _10126 + vec2(64.0, 0.0);\n    vec4 _10136 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _9985;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10148 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10148.x) + (((f0 * _10136.x) + ((vec3(f90) - f0) * _10136.y)) * _10148.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_9990, _9990)) + _10085) / _10085) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _7755 = 1.0 / alpha;\n    return ((2.0 + _7755) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _7755)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _7790 = max(dot(L.nc, l), 0.0);\n    float _7796 = max(dot(L.nc, h), 0.0);\n    float _7805 = ((_7796 * _7796) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _7805) * _7805)) * (0.5 / max(mix((2.0 * _7790) * L.coat_ndv, _7790 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _7790)) * _7790;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10185;\n    if (L.sheen_on)\n    {\n        _10185 = L.sheen_scale;\n    }\n    else\n    {\n        _10185 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10185);\n    vec3 _10198 = normalize(l + v);\n    int param = li;\n    vec3 _10209 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10218 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10198), 0.0);\n        float param_3 = _10218;\n        float param_4 = ndv;\n        result += ((L.sheen * _10209) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10218)) * _10218) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10198;\n        float param_8 = max(dot(v, _10198), 0.0);\n        result += (_10209 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _7658 = tdh / at;\n    float _7662 = bdh / ab;\n    float _7674 = ((_7658 * _7658) + (_7662 * _7662)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _7674) * _7674);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _7858 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _7862 = max(_7858 * 0.25, 1.0);\n    float _7884 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _7888 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _7884) * pow(sqrt(max(1.0 - (_7884 * _7884), 0.0)), _7858)) * (_7858 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _7888) * pow(sqrt(max(1.0 - (_7888 * _7888), 0.0)), _7862)) * (_7862 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _7935 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _7948 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8014 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8014) * _8014);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_7948 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7935);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _7948;\n        float param_17 = a2;\n        base = diffuse_color + mix((_7948 * ((d_ggx * vis) * 3.1415927410125732421875)) * _7935, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _7935));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5360 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5367 = texelFetch(fa_screen_tex_fa_shadow_smp, _5360, 0);\n    float _5373 = abs(d - _5367.x);\n    if ((_5367.w > 0.5) && (_5373 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5373;\n        fa_rt_many_px = _5360;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5390 = vec4(world, 1.0);\n    vec2 _5409 = vec2(dot(fa_mesh_fs_params[26], _5390), dot(fa_mesh_fs_params[27], _5390)) / vec2(max(dot(fa_mesh_fs_params[28], _5390), 9.9999997473787516355514526367188e-05));\n    float _5418;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5418 = (_5409.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5418 = 0.5 - (_5409.y * 0.5);\n    }\n    ivec2 _5436 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5447 = clamp(ivec2(vec2((_5409.x * 0.5) + 0.5, _5418) * fa_mesh_fs_params[24].zw), ivec2(0), _5436 - ivec2(1));\n    float _5456 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5447;\n    ivec2 param_1 = _5436;\n    float param_2 = _5456;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5456)))\n    {\n        ivec2 param_3 = _5447 + ivec2(-1, 0);\n        ivec2 param_4 = _5436;\n        float param_5 = _5456;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5447 + ivec2(1, 0);\n        ivec2 param_7 = _5436;\n        float param_8 = _5456;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5447 + ivec2(0, -1);\n        ivec2 param_10 = _5436;\n        float param_11 = _5456;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5447 + ivec2(0, 1);\n        ivec2 param_13 = _5436;\n        float param_14 = _5456;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5447 + ivec2(-1);\n        ivec2 param_16 = _5436;\n        float param_17 = _5456;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5447 + ivec2(1, -1);\n        ivec2 param_19 = _5436;\n        float param_20 = _5456;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5447 + ivec2(-1, 1);\n        ivec2 param_22 = _5436;\n        float param_23 = _5456;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5447 + ivec2(1);\n        ivec2 param_25 = _5436;\n        float param_26 = _5456;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5447 + ivec2(-2, 0);\n        ivec2 param_28 = _5436;\n        float param_29 = _5456;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5447 + ivec2(2, 0);\n        ivec2 param_31 = _5436;\n        float param_32 = _5456;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5447 + ivec2(0, -2);\n        ivec2 param_34 = _5436;\n        float param_35 = _5456;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5447 + ivec2(0, 2);\n        ivec2 param_37 = _5436;\n        float param_38 = _5456;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5447 + ivec2(-2);\n        ivec2 param_40 = _5436;\n        float param_41 = _5456;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5447 + ivec2(2, -2);\n        ivec2 param_43 = _5436;\n        float param_44 = _5456;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5447 + ivec2(-2, 2);\n        ivec2 param_46 = _5436;\n        float param_47 = _5456;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5447 + ivec2(2);\n        ivec2 param_49 = _5436;\n        float param_50 = _5456;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5447 + ivec2(-3, 0);\n        ivec2 param_52 = _5436;\n        float param_53 = _5456;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5447 + ivec2(3, 0);\n        ivec2 param_55 = _5436;\n        float param_56 = _5456;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5447 + ivec2(0, -3);\n        ivec2 param_58 = _5436;\n        float param_59 = _5456;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5447 + ivec2(0, 3);\n        ivec2 param_61 = _5436;\n        float param_62 = _5456;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _5670 = _5436.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _5670, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_5670, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _6923 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _6926 = _6923.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_6926 * _6926, exp2((-9.27999973297119140625) * ndv)) * _6926) + _6923.y)) + _6923.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6358 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6365 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6372 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6378 = dot(bx.xyz, d);\n    float _6382 = dot(by.xyz, d);\n    float _6386 = dot(bz.xyz, d);\n    float _6392;\n    if (_6378 > 9.9999999747524270787835121154785e-07)\n    {\n        _6392 = (1.0 - _6358) / _6378;\n    }\n    else\n    {\n        float _6406;\n        if (_6378 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6406 = ((-1.0) - _6358) / _6378;\n        }\n        else\n        {\n            _6406 = 1000000015047466219876688855040.0;\n        }\n        _6392 = _6406;\n    }\n    float tx = _6392;\n    float _6423;\n    if (_6382 > 9.9999999747524270787835121154785e-07)\n    {\n        _6423 = (1.0 - _6365) / _6382;\n    }\n    else\n    {\n        float _6436;\n        if (_6382 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6436 = ((-1.0) - _6365) / _6382;\n        }\n        else\n        {\n            _6436 = 1000000015047466219876688855040.0;\n        }\n        _6423 = _6436;\n    }\n    float ty = _6423;\n    float _6452;\n    if (_6386 > 9.9999999747524270787835121154785e-07)\n    {\n        _6452 = (1.0 - _6372) / _6386;\n    }\n    else\n    {\n        float _6465;\n        if (_6386 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6465 = ((-1.0) - _6372) / _6386;\n        }\n        else\n        {\n            _6465 = 1000000015047466219876688855040.0;\n        }\n        _6452 = _6465;\n    }\n    float _6477 = tx;\n    float _6480 = (_6477 > 0.0) ? _6477 : 1000000015047466219876688855040.0;\n    tx = _6480;\n    float _6481 = ty;\n    float _6484 = (_6481 > 0.0) ? _6481 : 1000000015047466219876688855040.0;\n    ty = _6484;\n    float _6494 = min(_6480, min(_6484, (_6452 > 0.0) ? _6452 : 1000000015047466219876688855040.0));\n    if (_6494 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6510 = (fa_world_pos + (d * _6494)) - posw.xyz;\n    vec3 _6515;\n    if (dot(_6510, _6510) > 1.0000000133514319600180897396058e-10)\n    {\n        _6515 = normalize(_6510);\n    }\n    else\n    {\n        _6515 = d;\n    }\n    return _6515;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6191;\n    if (lv == 0)\n    {\n        _6191 = 0.0;\n    }\n    else\n    {\n        _6191 = res + 2.0;\n    }\n    float _6201;\n    if (lv == 0)\n    {\n        _6201 = 0.0;\n    }\n    else\n    {\n        _6201 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6191, _6201)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6247;\n    if (res > 64.5)\n    {\n        _6247 = 5.0;\n    }\n    else\n    {\n        _6247 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6262 = clamp(rough, 0.0, 1.0) * (_6247 - 1.0);\n    int _6269 = int(min(floor(_6262), _6247 - 2.0));\n    float _6274 = _6262 - float(_6269);\n    vec3 param = d;\n    vec2 _6278 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6269;\n    vec2 param_4 = _6278;\n    vec3 _6288 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6274 < 0.00200000009499490261077880859375)\n    {\n        return _6288;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6269 + 1;\n    vec2 param_8 = _6278;\n    return mix(_6288, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6274));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6541 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6545 = _6541 > 0.0005000000237487256526947021484375;\n    bool _6551;\n    if (_6545)\n    {\n        _6551 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6551 = _6545;\n    }\n    if (_6551)\n    {\n        float _6557 = rough * rough;\n        float _6586 = 0.60000002384185791015625 * _6557;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6557)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _6586, 0.0500000007450580596923828125 + _6586, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6557 * 0.60000002384185791015625)) * _6541;\n    }\n    vec4 _6650;\n    vec4 _6671;\n    vec4 _6685;\n    vec4 _6699;\n    vec4 _6713;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6541;\n        bool _6640;\n        if (_6545)\n        {\n            _6640 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _6640 = _6545;\n        }\n        bool run = _6640;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _6650 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _6650 = fa_mesh_fs_params[47];\n            }\n            origin = _6650.xy;\n            res = _6650.z;\n            wgt = _6650.w;\n            run = _6650.w > 0.0;\n            if (t == 1)\n            {\n                _6671 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _6671 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _6685 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _6685 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _6699 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _6699 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _6713 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _6713 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _6671;\n                vec4 param_2 = _6685;\n                vec4 param_3 = _6699;\n                vec4 param_4 = _6713;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7478 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7478, _7478) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7478), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7506;\n            if (L.aniso >= 0.0)\n            {\n                _7506 = L.b;\n            }\n            else\n            {\n                _7506 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7506, v), _7506), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7537 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7537.x) + (vec3(L.f90) * _7537.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _7607 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _7607.x) + _7607.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14158 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14158 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14158);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec4 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0);\n}\n\nvec4 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8473 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8477 = fa_xm_origin(param_1);\n    vec2 _8483 = (uv * _8473) - vec2(0.5);\n    vec2 _8486 = fract(_8483);\n    vec2 _8489 = floor(_8483);\n    vec2 param_2 = _8473;\n    vec2 param_3 = _8477;\n    vec2 param_4 = _8489;\n    vec2 param_5 = _8473;\n    vec2 param_6 = _8477;\n    vec2 param_7 = _8489 + vec2(1.0, 0.0);\n    vec2 param_8 = _8473;\n    vec2 param_9 = _8477;\n    vec2 param_10 = _8489 + vec2(0.0, 1.0);\n    vec2 param_11 = _8473;\n    vec2 param_12 = _8477;\n    vec2 param_13 = _8489 + vec2(1.0);\n    vec4 _8531 = vec4(_8486.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8531), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8531), vec4(_8486.y));\n}\n\nvec4 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8550 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8554 = clamp(lod, 0.0, _8550);\n    int _8558 = int(floor(_8554));\n    int param = _8558;\n    vec2 param_1 = uv;\n    vec4 c = fa_xm_level(param, param_1);\n    float _8568 = float(_8558);\n    float _8569 = _8554 - _8568;\n    bool _8571 = _8569 > 0.001000000047497451305389404296875;\n    bool _8578;\n    if (_8571)\n    {\n        _8578 = _8568 < _8550;\n    }\n    else\n    {\n        _8578 = _8571;\n    }\n    if (_8578)\n    {\n        int param_2 = _8558 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec4(_8569));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _8604 = fa_env_brdf(param, param_1);\n    vec3 _8628 = ((vec3(1.0) - clamp((f0 * _8604.x) + (vec3(f90) * _8604.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _8628;\n    float _8634 = max(s.thickness, 0.0);\n    bool _8639 = _8634 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _8639)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _8634);\n    }\n    bool _8664 = fa_mesh_fs_params[30].w > 1.5;\n    bool _8670;\n    if (_8664)\n    {\n        _8670 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _8670 = _8664;\n    }\n    bool _8677;\n    if (!_8670)\n    {\n        _8677 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _8677 = _8670;\n    }\n    if (_8677)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _8692 = vec4(fa_world_pos, 1.0);\n    float _8697 = dot(fa_mesh_fs_params[28], _8692);\n    vec2 uv0 = vec2(0.5);\n    if (_8697 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _8715 = vec2(dot(fa_mesh_fs_params[26], _8692), dot(fa_mesh_fs_params[27], _8692)) / vec2(_8697);\n        float _8723;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8723 = (_8715.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8723 = 0.5 - (_8715.y * 0.5);\n        }\n        uv0 = vec2((_8715.x * 0.5) + 0.5, _8723);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _8744 = fa_xm_size(param_2);\n        vec2 _8752 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _8744);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_8752), 0).w > 0.5)\n        {\n            int _8772 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _8794 = abs(dx) > _8772;\n                    bool _8802;\n                    if (!_8794)\n                    {\n                        _8802 = abs(dy) > _8772;\n                    }\n                    else\n                    {\n                        _8802 = _8794;\n                    }\n                    if (_8802)\n                    {\n                        continue;\n                    }\n                    vec4 _8823 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_8752 + vec2(float(dx), float(dy)), vec2(0.0), _8744 - vec2(1.0))), 0);\n                    if (_8823.w > 0.5)\n                    {\n                        acc += _8823.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _8628 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_8639)\n    {\n        vec4 _8871 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _8634), 1.0);\n        float _8876 = dot(fa_mesh_fs_params[28], _8871);\n        uv = vec2(0.5);\n        if (_8876 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _8893 = vec2(dot(fa_mesh_fs_params[26], _8871), dot(fa_mesh_fs_params[27], _8871)) / vec2(_8876);\n            float _8901;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _8901 = (_8893.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _8901 = 0.5 - (_8893.y * 0.5);\n            }\n            uv = vec2((_8893.x * 0.5) + 0.5, _8901);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    vec4 _8935 = fa_xm_sample(param_3, param_4);\n    bool _8939 = fa_mesh_fs_params[30].w > 1.10000002384185791015625;\n    bool _8945;\n    if (_8939)\n    {\n        _8945 = fa_mesh_fs_params[30].w < 1.5;\n    }\n    else\n    {\n        _8945 = _8939;\n    }\n    if (_8945)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)) * (1.0 - clamp(_8935.w, 0.0, 1.0)), 0.0, 0.980000019073486328125);\n    }\n    return through * _8935.xyz;\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5004 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5007;\n            if (_5004 == 0)\n            {\n                _5007 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5015;\n                if (_5004 == 1)\n                {\n                    _5015 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5023;\n                    if (_5004 == 2)\n                    {\n                        _5023 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5031;\n                        if (_5004 == 3)\n                        {\n                            _5031 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5041 = bvec3(_5004 == 4);\n                            _5031 = vec3(_5041.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5041.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5041.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5023 = _5031;\n                    }\n                    _5015 = _5023;\n                }\n                _5007 = _5015;\n            }\n            paint = mix(_5007, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5063 = int(fa_shadows[25].x + 0.5);\n    float _5073 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5076 = _5063 > 0;\n    bool _5085;\n    if (_5076)\n    {\n        int param = _5063 - 1;\n        _5085 = _5073 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5085 = _5076;\n    }\n    if (_5085)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5089 = _5063 > 1;\n        bool _5096;\n        if (_5089)\n        {\n            _5096 = _5073 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5096 = _5089;\n        }\n        if (_5096)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5100 = _5063 > 2;\n        bool _5107;\n        if (_5100)\n        {\n            _5107 = _5073 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5107 = _5100;\n        }\n        if (_5107)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5111 = _5063 > 3;\n        bool _5118;\n        if (_5111)\n        {\n            _5118 = _5073 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5118 = _5111;\n        }\n        if (_5118)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14210 = int(fa_pv_info.x + 0.5);\n    vec3 _14214;\n    if (_14210 == 0)\n    {\n        _14214 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14221;\n        if (_14210 == 1)\n        {\n            _14221 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14231 = bvec3(_14210 == 2);\n            _14221 = vec3(_14231.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14231.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14231.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14214 = _14221;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14214 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _10751 = ivec2(frag) & ivec2(3);\n    int _10754 = _10751.x;\n    int _10757 = _10751.y;\n    int _10758 = _10757 & 1;\n    int _10771 = _10757 >> 1;\n    return (float((4 * ((2 * ((_10754 & 1) ^ _10758)) + _10758)) + ((2 * ((_10754 >> 1) ^ _10771)) + _10771)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _10794 = fa_mesh_fs_params[55].z > 0.5;\n    if (_10794)\n    {\n        vec3 param = c;\n        vec3 _10799 = fa_linear_to_srgb(param);\n        c = _10799;\n    }\n    float _10804 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _10809;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _10819;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _10819 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _10819 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_10819, 0.0);\n        _10809 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _10809 = 0.5;\n    }\n    c = floor((c * _10804) + vec3(_10809)) / vec3(_10804);\n    if (_10794)\n    {\n        vec3 param_2 = c;\n        vec3 _10849 = fa_srgb_to_linear(param_2);\n        c = _10849;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16098 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16098 = -_16098;\n    }\n    vec2 param = fa_uv;\n    vec2 _15117 = fa_retro_uv(param);\n    bool _15124 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15132;\n    if (_15124)\n    {\n        _15132 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15132 = _15124;\n    }\n    vec4 _15133;\n    if (_15132)\n    {\n        _15133 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15133 = fa_mesh_fs_params[0];\n    }\n    vec3 _15145 = normalize(_15133.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16098, fa_world_tangent, _15117, fa_vertex_color, _15145, gl_FrontFacing);\n    Surface _15153 = fa_standard_surface(param_2);\n    vec3 _16129 = _15153.albedo;\n    float _16130 = _15153.alpha;\n    vec3 _16131 = _15153.normal;\n    float _16132 = _15153.metallic;\n    float _16133 = _15153.roughness;\n    float _16134 = _15153.occlusion;\n    vec3 _16135 = _15153.emission;\n    float _16136 = _15153.clearcoat;\n    float _16137 = _15153.clearcoat_roughness;\n    vec3 _16138 = _15153.sheen_color;\n    float _16139 = _15153.sheen_roughness;\n    float _16140 = _15153.anisotropy;\n    float _16141 = _15153.anisotropy_rotation;\n    float _16142 = _15153.specular;\n    float _16143 = _15153.ior;\n    vec3 _16144 = _15153.specular_color;\n    float _16145 = _15153.transmission;\n    float _16146 = _15153.thickness;\n    vec3 _16147 = _15153.attenuation_color;\n    float _16148 = _15153.attenuation_distance;\n    float _16149 = _15153.hair;\n    float _16150 = _15153.hair_shift;\n    float _16151 = _15153.hair_secondary_shift;\n    vec3 _16152 = _15153.hair_secondary_color;\n    float _16153 = _15153.hair_wrap;\n    vec2 _16154 = _15153.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16098, fa_world_tangent, _15117, fa_vertex_color, _15145, gl_FrontFacing);\n    Surface param_4 = _15153;\n    surface(param_3, param_4);\n    _16129 = param_4.albedo;\n    _16130 = param_4.alpha;\n    _16131 = param_4.normal;\n    _16132 = param_4.metallic;\n    _16133 = param_4.roughness;\n    _16134 = param_4.occlusion;\n    _16135 = param_4.emission;\n    _16136 = param_4.clearcoat;\n    _16137 = param_4.clearcoat_roughness;\n    _16138 = param_4.sheen_color;\n    _16139 = param_4.sheen_roughness;\n    _16140 = param_4.anisotropy;\n    _16141 = param_4.anisotropy_rotation;\n    _16142 = param_4.specular;\n    _16143 = param_4.ior;\n    _16144 = param_4.specular_color;\n    _16145 = param_4.transmission;\n    _16146 = param_4.thickness;\n    _16147 = param_4.attenuation_color;\n    _16148 = param_4.attenuation_distance;\n    _16149 = param_4.hair;\n    _16150 = param_4.hair_shift;\n    _16151 = param_4.hair_secondary_shift;\n    _16152 = param_4.hair_secondary_color;\n    _16153 = param_4.hair_wrap;\n    _16154 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154);\n        fa_ground_blend(param_5, param_6);\n        _16129 = param_6.albedo;\n        _16130 = param_6.alpha;\n        _16131 = param_6.normal;\n        _16132 = param_6.metallic;\n        _16133 = param_6.roughness;\n        _16134 = param_6.occlusion;\n        _16135 = param_6.emission;\n        _16136 = param_6.clearcoat;\n        _16137 = param_6.clearcoat_roughness;\n        _16138 = param_6.sheen_color;\n        _16139 = param_6.sheen_roughness;\n        _16140 = param_6.anisotropy;\n        _16141 = param_6.anisotropy_rotation;\n        _16142 = param_6.specular;\n        _16143 = param_6.ior;\n        _16144 = param_6.specular_color;\n        _16145 = param_6.transmission;\n        _16146 = param_6.thickness;\n        _16147 = param_6.attenuation_color;\n        _16148 = param_6.attenuation_distance;\n        _16149 = param_6.hair;\n        _16150 = param_6.hair_shift;\n        _16151 = param_6.hair_secondary_shift;\n        _16152 = param_6.hair_secondary_color;\n        _16153 = param_6.hair_wrap;\n        _16154 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16098;\n    vec3 param_9 = _16129;\n    vec3 param_10 = _16131;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16129 = param_9;\n    _16131 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154);\n        vec3 param_12 = _16098;\n        fa_apply_weather(param_11, param_12);\n        _16129 = param_11.albedo;\n        _16130 = param_11.alpha;\n        _16131 = param_11.normal;\n        _16132 = param_11.metallic;\n        _16133 = param_11.roughness;\n        _16134 = param_11.occlusion;\n        _16135 = param_11.emission;\n        _16136 = param_11.clearcoat;\n        _16137 = param_11.clearcoat_roughness;\n        _16138 = param_11.sheen_color;\n        _16139 = param_11.sheen_roughness;\n        _16140 = param_11.anisotropy;\n        _16141 = param_11.anisotropy_rotation;\n        _16142 = param_11.specular;\n        _16143 = param_11.ior;\n        _16144 = param_11.specular_color;\n        _16145 = param_11.transmission;\n        _16146 = param_11.thickness;\n        _16147 = param_11.attenuation_color;\n        _16148 = param_11.attenuation_distance;\n        _16149 = param_11.hair;\n        _16150 = param_11.hair_shift;\n        _16151 = param_11.hair_secondary_shift;\n        _16152 = param_11.hair_secondary_color;\n        _16153 = param_11.hair_wrap;\n        _16154 = param_11.hair_flow;\n    }\n    float param_13 = _16130;\n    float _15204 = fa_alpha_clip(param_13);\n    _16130 = _15204;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16129;\n    }\n    else\n    {\n        vec3 _15223 = normalize(_16131);\n        bool _15229 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15235;\n        if (_15229)\n        {\n            _15235 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15235 = _15229;\n        }\n        if (_15235)\n        {\n            vec3 param_14 = _15223;\n            vec3 param_15 = _15145;\n            fa_pv_apply(param_14, param_15);\n        }\n        float _15246 = clamp(_16132, 0.0, 1.0);\n        float _15250 = clamp(_16133, 0.0500000007450580596923828125, 1.0);\n        float _15254 = _15250 * _15250;\n        float _15258 = _15254 * _15254;\n        float _15263 = max(dot(_15223, _15145), 9.9999997473787516355514526367188e-05);\n        float _15269 = 1.0 - _15246;\n        float _15270 = clamp(_16145, 0.0, 1.0) * _15269;\n        vec3 _15279 = (_16129 * _15269) * (1.0 - _15270);\n        vec3 _15286 = mix(vec3(0.039999999105930328369140625), _16129, vec3(_15246));\n        vec3 f0 = _15286;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _16098, fa_world_tangent, _15117, fa_vertex_color, _15145, gl_FrontFacing);\n        Surface param_17 = Surface(_16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154);\n        vec3 param_18 = _15223;\n        vec3 param_19 = _15145;\n        float param_20 = _15246;\n        float param_21 = _15250;\n        vec3 param_22 = _15286;\n        FaLayers _15302 = fa_layers_setup(param_16, param_17, param_18, param_19, param_20, param_21, param_22);\n        f0 = param_22;\n        vec3 param_23 = _15223;\n        vec3 lit = (fa_indirect_diffuse(param_23) * _15279) * _16134;\n        if (_15302.on)\n        {\n            lit *= _15302.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15400;\n        float _15471;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_24 = ln;\n            int _15343 = fa_cl_light(param_24);\n            int param_25 = _15343;\n            if (fa_baked_keep(param_25) <= 0.0)\n            {\n                continue;\n            }\n            bool _15357 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15364;\n            if (_15357)\n            {\n                int param_26 = _15343;\n                _15364 = !fa_light_looped(param_26);\n            }\n            else\n            {\n                _15364 = _15357;\n            }\n            if (_15364)\n            {\n                continue;\n            }\n            vec3 sgn = _16098;\n            bool _15373 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15380;\n            if (_15373)\n            {\n                int param_27 = _15343;\n                _15380 = fa_light_type(param_27) < 2.5;\n            }\n            else\n            {\n                _15380 = _15373;\n            }\n            if (_15380)\n            {\n                int param_28 = _15343;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _16098;\n                sgn = fa_leaf_shadow_normal(param_28, param_29, param_30);\n            }\n            bool _15399;\n            if (_15302.on)\n            {\n                _15399 = _15302.coat > 0.0;\n            }\n            else\n            {\n                _15399 = _15302.on;\n            }\n            if (_15399)\n            {\n                _15400 = _15302.nc;\n            }\n            else\n            {\n                _15400 = _15223;\n            }\n            bool _15420;\n            if (!_15373)\n            {\n                _15420 = _15302.on && _15302.hair_on;\n            }\n            else\n            {\n                _15420 = _15373;\n            }\n            int param_31 = _15343;\n            vec3 param_32 = fa_world_pos;\n            vec3 param_33 = sgn;\n            vec3 param_34 = _15223;\n            vec3 param_35 = _15400;\n            bool param_36 = _15420;\n            LightSample _15435 = fa_light_shadowed(param_31, param_32, param_33, param_34, param_35, param_36);\n            float _15442 = dot(_15223, _15435.direction);\n            float _15443 = max(_15442, 0.0);\n            float _15449 = _15435.attenuation * _15435.shadow;\n            vec3 _15454 = normalize(_15435.direction + _15145);\n            float _15459 = max(dot(_15223, _15454), 0.0);\n            float _15464 = max(dot(_15145, _15454), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15302.on)\n                {\n                    _15471 = _15302.f90;\n                }\n                else\n                {\n                    _15471 = 1.0;\n                }\n                int param_37 = _15343;\n                vec3 param_38 = fa_world_pos;\n                vec3 param_39 = _15223;\n                vec3 param_40 = _15145;\n                vec3 param_41 = _15279;\n                vec3 param_42 = f0;\n                float param_43 = _15471;\n                float param_44 = _15250;\n                float param_45 = _15263;\n                float param_46 = _15449;\n                vec3 area = fa_area_shade(param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                if (_15302.on)\n                {\n                    FaLayers param_47 = _15302;\n                    vec3 param_48 = area;\n                    int param_49 = _15343;\n                    vec3 param_50 = _15223;\n                    vec3 param_51 = _15145;\n                    vec3 param_52 = _15435.direction;\n                    float param_53 = _15263;\n                    float param_54 = _15449;\n                    area = fa_area_layers(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15302.on)\n                {\n                    FaLayers param_55 = _15302;\n                    vec3 param_56 = _15279;\n                    vec3 param_57 = f0;\n                    vec3 param_58 = _15223;\n                    vec3 param_59 = _15145;\n                    vec3 param_60 = _15435.direction;\n                    vec3 param_61 = _15454;\n                    float param_62 = _15443;\n                    float param_63 = _15263;\n                    float param_64 = _15459;\n                    float param_65 = _15464;\n                    float param_66 = _15254;\n                    float param_67 = _15258;\n                    int param_68 = _15343;\n                    lit += (fa_layers_light(param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67) * ((fa_light_rgb(param_68) * fa_light_tint) * _15449));\n                }\n                else\n                {\n                    float _15575 = ((_15459 * _15459) * (_15258 - 1.0)) + 1.0;\n                    int param_69 = _15343;\n                    lit += (((_15279 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15464, 5.0))) * (((_15258 / ((3.1415927410125732421875 * _15575) * _15575)) * (0.5 / max(mix((2.0 * _15443) * _15263, _15443 + _15263, _15254), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15443))) * (fa_light_rgb(param_69) * fa_light_tint)) * (_15443 * _15449));\n                }\n            }\n            if (_15373 && (!fa_light_is_area))\n            {\n                float _15643 = clamp(-_15442, 0.0, 1.0);\n                if (_15643 > 0.0)\n                {\n                    int param_70 = _15343;\n                    lit += (((_15279 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_70) * fa_light_tint)) * (((_15449 * _15643) * pow(clamp(dot(_15145, -_15435.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_71 = fa_world_pos;\n            vec3 param_72 = _15279;\n            vec3 param_73 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _15694 = fa_rt_many(param_71, param_72, param_73);\n            lit += _15694;\n        }\n        FaLayers param_74 = _15302;\n        vec3 param_75 = _15223;\n        vec3 param_76 = _15145;\n        vec3 param_77 = f0;\n        float param_78 = _15250;\n        float param_79 = _16134;\n        vec3 param_80 = _15223;\n        float param_81 = _15250;\n        lit += (fa_layers_ibl(param_74, param_75, param_76, param_77, param_78, param_79) * fa_pv_reflect(param_80, param_81));\n        if (_15270 > 0.0)\n        {\n            float _15725;\n            if (_15302.on)\n            {\n                _15725 = _15302.f90;\n            }\n            else\n            {\n                _15725 = 1.0;\n            }\n            float _15733;\n            if (_15302.on)\n            {\n                _15733 = _15302.base_scale;\n            }\n            else\n            {\n                _15733 = 1.0;\n            }\n            Surface param_82 = Surface(_16129, _16130, _16131, _16132, _16133, _16134, _16135, _16136, _16137, _16138, _16139, _16140, _16141, _16142, _16143, _16144, _16145, _16146, _16147, _16148, _16149, _16150, _16151, _16152, _16153, _16154);\n            vec3 param_83 = _15223;\n            vec3 param_84 = _15145;\n            float param_85 = _15250;\n            vec3 param_86 = f0;\n            float param_87 = _15725;\n            float param_88 = _15733;\n            float param_89 = _15270;\n            float param_90 = fa_tr_blend;\n            vec3 _15757 = fa_transmitted(param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, param_90);\n            fa_tr_blend = param_90;\n            lit += _15757;\n        }\n        result = lit;\n    }\n    vec3 _15764 = result;\n    vec3 _15765 = _15764 + _16135;\n    result = _15765;\n    vec3 param_91 = _15765;\n    vec3 param_92 = fa_world_pos;\n    vec3 _15771 = fa_shadow_debug(param_91, param_92);\n    result = _15771;\n    vec3 param_93 = _15771;\n    result = fa_pv_debug(param_93);\n    bool _15777 = fa_mesh_fs_params[7].w > 0.0;\n    bool _15784;\n    if (!_15777)\n    {\n        _15784 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _15784 = _15777;\n    }\n    if (_15784)\n    {\n        bool _15800;\n        if (_15124)\n        {\n            _15800 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _15800 = _15124;\n        }\n        vec4 _15801;\n        if (_15800)\n        {\n            _15801 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _15801 = fa_mesh_fs_params[0];\n        }\n        vec3 _15811 = fa_world_pos - _15801.xyz;\n        float _15817 = dot(_15811, fa_mesh_fs_params[9].xyz);\n        bool _15821 = fa_mesh_fs_params[9].w > 0.5;\n        float _15822;\n        if (_15821)\n        {\n            _15822 = _15817;\n        }\n        else\n        {\n            _15822 = length(_15811);\n        }\n        float _15834 = _15822 - fa_mesh_fs_params[8].x;\n        if (_15834 > 0.0)\n        {\n            float _15843 = fa_mesh_fs_params[7].w * _15834;\n            float tau = _15843 * _15843;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _15859;\n                if (_15821)\n                {\n                    _15859 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _15817);\n                }\n                else\n                {\n                    bool _15879;\n                    if (_15124)\n                    {\n                        _15879 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _15879 = _15124;\n                    }\n                    vec4 _15880;\n                    if (_15879)\n                    {\n                        _15880 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _15880 = fa_mesh_fs_params[0];\n                    }\n                    _15859 = _15880.y;\n                }\n                float _15899 = mix(_15859, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _15822, 0.0, 1.0));\n                float _15903 = fa_world_pos.y - _15899;\n                float _15908 = _15899 - fa_mesh_fs_params[8].z;\n                float _15913 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _15916 = _15908 <= 0.0;\n                bool _15917 = !_15916;\n                bool _15923;\n                if (_15917)\n                {\n                    _15923 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15923 = _15916;\n                }\n                float _15924;\n                if (_15923)\n                {\n                    _15924 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _15924 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _15908, 80.0));\n                }\n                bool _15951;\n                if (_15917)\n                {\n                    _15951 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15951 = _15916;\n                }\n                float _15952;\n                if (_15951)\n                {\n                    _15952 = fa_mesh_fs_params[8].y * _15908;\n                }\n                else\n                {\n                    _15952 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15908, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _15977 = _15913 <= 0.0;\n                bool _15984;\n                if (!_15977)\n                {\n                    _15984 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _15984 = _15977;\n                }\n                float _15985;\n                if (_15984)\n                {\n                    _15985 = fa_mesh_fs_params[8].y * _15913;\n                }\n                else\n                {\n                    _15985 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _15913, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16012;\n                if (abs(_15903) < 0.001000000047497451305389404296875)\n                {\n                    _16012 = _15924;\n                }\n                else\n                {\n                    _16012 = (_15985 - _15952) / _15903;\n                }\n                tau += (_15834 * max(_16012, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_15822 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    float _16060 = fa_tr_blend;\n    float _16063 = max(_16060, min(fa_water_see, 0.980000019073486328125));\n    fa_tr_blend = _16063;\n    if (_16063 > 0.0)\n    {\n        float _16069 = 1.0 - fa_tr_blend;\n        result /= vec3(_16069);\n        _16130 *= _16069;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_94 = result;\n        vec3 _16086 = fa_retro_depth(param_94);\n        result = _16086;\n    }\n    fa_frag_color = vec4(result, _16130);\n}\n\n",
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
            "inst_name": "_859",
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
            "inst_name": "_2721",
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
            "inst_name": "_10673",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _173 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_173 >> 16) & 255), float((_173 >> 8) & 255), float(_173 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _346;\n    if (h <= (-3))\n    {\n        _346 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _346 = h;\n    }\n    return _346;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _369 = fa_morph_header();\n    if (_369 < 0)\n    {\n        return;\n    }\n    int param = _369;\n    vec4 _378 = fa_pal_texel(param);\n    int _384 = min(int(_378.x), 64);\n    int _388 = int(_378.y);\n    int _393 = max(int(_378.z), 1);\n    int _397 = int(_378.w);\n    int _400 = _397 & 1;\n    int _401 = 1 + _400;\n    int _405 = _401 + ((_397 >> 1) & 1);\n    if (gl_VertexID >= _388)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _445;\n    for (int i = 0; i < _384; i++)\n    {\n        int param_1 = (_369 + 1) + (i >> 1);\n        vec4 _440 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _445 = _440.xy;\n        }\n        else\n        {\n            _445 = _440.zw;\n        }\n        int _463 = ((int(_445.x) * _388) + gl_VertexID) * _405;\n        int param_2 = _463;\n        int param_3 = _393;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _445.y);\n        if (shading)\n        {\n            if (_400 != 0)\n            {\n                int param_4 = _463 + 1;\n                int param_5 = _393;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _445.y);\n            }\n            if ((_397 & 2) != 0)\n            {\n                int param_6 = _463 + _401;\n                int param_7 = _393;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _445.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _522 = tangent;\n    vec3 _524 = _522.xyz + dt;\n    tangent.x = _524.x;\n    tangent.y = _524.y;\n    tangent.z = _524.z;\n    bool _538;\n    if (shading)\n    {\n        _538 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _538 = shading;\n    }\n    if (_538)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_397 & 2) != 0)\n        {\n            vec4 _554 = tangent;\n            vec4 _556 = tangent;\n            vec4 _561 = tangent;\n            vec3 _563 = _561.xyz * inversesqrt(max(dot(_554.xyz, _556.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _563.x;\n            tangent.y = _563.y;\n            tangent.z = _563.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _223 = cross(model[1].xyz, model[2].xyz);\n    float _227 = (dot(model[0].xyz, _223) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_223 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _227, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _227), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _101 = fa_mesh_vs_params[11].x > 0.0;\n    bool _108;\n    if (_101)\n    {\n        _108 = p.w > 0.0;\n    }\n    else\n    {\n        _108 = _101;\n    }\n    if (_108)\n    {\n        vec2 _122 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _123 = p;\n        float _126 = p.w;\n        float _137 = p.w;\n        vec2 _138 = (floor(((_123.xy / vec2(_126)) * _122) + vec2(0.5)) / _122) * _137;\n        p.x = _138.x;\n        p.y = _138.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _150;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _150 = uv * p.w;\n    }\n    else\n    {\n        _150 = uv;\n    }\n    return _150;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _595 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _759 = _595.world_pos;\n    fa_world_pos = _759;\n    fa_world_normal = _595.world_normal;\n    fa_world_tangent = _595.world_tangent;\n    fa_vertex_color = _595.color;\n    vec4 _622 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_759, 1.0);\n    vec4 clip = _622;\n    vec4 param_6 = _622;\n    vec4 _625 = fa_retro_snap(param_6);\n    clip = _625;\n    vec2 param_7 = _595.uv;\n    vec4 param_8 = _625;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_93",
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
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_859",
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
            "inst_name": "_2721",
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
            "inst_name": "_10673",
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
            "inst_name": "_859",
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
            "inst_name": "_2721",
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
            "inst_name": "_10673",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _608;\n    if (h <= (-3))\n    {\n        _608 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _608 = h;\n    }\n    return _608;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _628 = fa_morph_header();\n    if (_628 < 0)\n    {\n        return;\n    }\n    int param = _628;\n    vec4 _637 = fa_pal_texel(param);\n    int _643 = min(int(_637.x), 64);\n    int _647 = int(_637.y);\n    int _652 = max(int(_637.z), 1);\n    int _656 = int(_637.w);\n    int _659 = _656 & 1;\n    int _660 = 1 + _659;\n    int _664 = _660 + ((_656 >> 1) & 1);\n    if (gl_VertexID >= _647)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _704;\n    for (int i = 0; i < _643; i++)\n    {\n        int param_1 = (_628 + 1) + (i >> 1);\n        vec4 _699 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _704 = _699.xy;\n        }\n        else\n        {\n            _704 = _699.zw;\n        }\n        int _722 = ((int(_704.x) * _647) + gl_VertexID) * _664;\n        int param_2 = _722;\n        int param_3 = _652;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _704.y);\n        if (shading)\n        {\n            if (_659 != 0)\n            {\n                int param_4 = _722 + 1;\n                int param_5 = _652;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _704.y);\n            }\n            if ((_656 & 2) != 0)\n            {\n                int param_6 = _722 + _660;\n                int param_7 = _652;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _704.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _781 = tangent;\n    vec3 _783 = _781.xyz + dt;\n    tangent.x = _783.x;\n    tangent.y = _783.y;\n    tangent.z = _783.z;\n    bool _797;\n    if (shading)\n    {\n        _797 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _797 = shading;\n    }\n    if (_797)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_656 & 2) != 0)\n        {\n            vec4 _813 = tangent;\n            vec4 _815 = tangent;\n            vec4 _820 = tangent;\n            vec3 _822 = _820.xyz * inversesqrt(max(dot(_813.xyz, _815.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _822.x;\n            tangent.y = _822.y;\n            tangent.z = _822.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _342 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _342) & 65535u);\n    return float((weights[i >> 1] >> _342) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _389 = int(fa_skin[1].x);\n    if (_389 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _406 = uintBitsToFloat(weights[i]);\n            int _419 = base + ((int(joints[i]) + ((_406 < 0.0) ? 256 : 0)) * 3);\n            float _422 = abs(_406);\n            int param = _419;\n            r0 += (fa_pal_texel(param) * _422);\n            int param_1 = _419 + 1;\n            r1 += (fa_pal_texel(param_1) * _422);\n            int param_2 = _419 + 2;\n            r2 += (fa_pal_texel(param_2) * _422);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _389)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _473 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_473 == 0.0)\n            {\n                break;\n            }\n            int _484 = base + (param_6 * 3);\n            total += _473;\n            int param_7 = _484;\n            r0 += (fa_pal_texel(param_7) * _473);\n            int param_8 = _484 + 1;\n            r1 += (fa_pal_texel(param_8) * _473);\n            int param_9 = _484 + 2;\n            r2 += (fa_pal_texel(param_9) * _473);\n        }\n        if ((_389 < 8) && (total > 0.0))\n        {\n            vec4 _522 = vec4(total);\n            r0 /= _522;\n            r1 /= _522;\n            r2 /= _522;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _238 = cross(model[1].xyz, model[2].xyz);\n    float _242 = (dot(model[0].xyz, _238) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_238 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _242, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _242), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1031 = _854.world_pos;\n    fa_world_pos = _1031;\n    fa_world_normal = _854.world_normal;\n    fa_world_tangent = _854.world_tangent;\n    fa_vertex_color = _854.color;\n    vec4 _881 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(_1031, 1.0);\n    vec4 clip = _881;\n    vec4 param_6 = _881;\n    vec4 _884 = fa_retro_snap(param_6);\n    clip = _884;\n    vec2 param_7 = _854.uv;\n    vec4 param_8 = _884;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _909 = int(fa_inst_m0.w);\n    fa_anim_header = _909;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _909;\n    mat4 _989 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _989;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "inst_name": "_109",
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
            "inst_name": "_376",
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
            "inst_name": "_859",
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
            "inst_name": "_2721",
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
            "inst_name": "_10673",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _751;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _751 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _751 = uv;\n    }\n    return _751;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _289;\n    if (info.x < 0.0)\n    {\n        _289 = (-1.0) - info.x;\n    }\n    else\n    {\n        _289 = info.x;\n    }\n    int _301 = int(_289);\n    int param = _301 + (level >> 1);\n    vec4 _308 = fa_vt_texel(param);\n    vec2 _313;\n    if ((level & 1) == 0)\n    {\n        _313 = _308.xy;\n    }\n    else\n    {\n        _313 = _308.zw;\n    }\n    vec2 _332 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _335 = fract(uv);\n    vec2 _350 = min(floor((_335 * _332) * vec2(0.0078125)), ceil(_332 * vec2(0.0078125)) - vec2(1.0));\n    int _366 = (int(_313.x) + (int(_350.y) * int(_313.y))) + int(_350.x);\n    int param_1 = (_301 + 8) + (_366 >> 2);\n    vec4 _375 = fa_vt_texel(param_1);\n    int _378 = _366 & 3;\n    float _382;\n    if (_378 == 0)\n    {\n        _382 = _375.x;\n    }\n    else\n    {\n        float _390;\n        if (_378 == 1)\n        {\n            _390 = _375.y;\n        }\n        else\n        {\n            float _398;\n            if (_378 == 2)\n            {\n                _398 = _375.z;\n            }\n            else\n            {\n                _398 = _375.w;\n            }\n            _390 = _398;\n        }\n        _382 = _390;\n    }\n    float _412 = max(_382 - 1.0, 0.0);\n    float _417 = floor(_412 * 0.000244140625);\n    float _422 = _412 - (_417 * 4096.0);\n    float _427 = floor(_422 * 0.015625);\n    vec2 _443 = max(floor(info.yz * exp2(-_417)), vec2(1.0));\n    return vec4((((vec2(_422 - (_427 * 64.0), _427) * 136.0) + vec2(4.0)) + clamp((_335 * _443) - (min(floor(_350 * exp2(float(level) - _417)), ceil(_443 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _443 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _500 = dx * info.yz;\n    vec2 _505 = dy * info.yz;\n    float _509 = dot(_500, _500);\n    float _513 = dot(_505, _505);\n    float _535 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _546 = clamp((0.5 * log2(max(max(min(_509, _513), max(_509, _513) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _535);\n    float _549 = floor(_546);\n    weight = _546 - _549;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_549);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_549 + 1.0, _535));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _576 = dx * tap.zw;\n    vec2 _581 = dy * tap.zw;\n    float _589 = max(length(_576), length(_581)) * side;\n    float _593;\n    if (_589 > 4.0)\n    {\n        _593 = 4.0 / _589;\n    }\n    else\n    {\n        _593 = 1.0;\n    }\n    return vec4(_576 * _593, _581 * _593);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _635 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _641 = min(_635, vec2(128.0) - _635);\n    vec3 _656 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _665 = bvec3(min(_641.x, _641.y) < 2.0);\n    return vec4(vec3(_665.x ? vec3(0.0).x : _656.x, _665.y ? vec3(0.0).y : _656.y, _665.z ? vec3(0.0).z : _656.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _735 = fa_linear_to_srgb(param);\n        c = _735;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _743 = fa_srgb_to_linear(param_1);\n            c = _743;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _117;\n    if (i.front_facing)\n    {\n        _117 = i.world_normal;\n    }\n    else\n    {\n        _117 = -i.world_normal;\n    }\n    vec3 _141 = normalize(i.world_tangent.xyz - (_117 * dot(_117, i.world_tangent.xyz)));\n    vec3 _169 = normalize(((_141 * m.x) + ((cross(_117, _141) * i.world_tangent.w) * m.y)) + (_117 * m.z));\n    vec3 _172;\n    if (i.front_facing)\n    {\n        _172 = _169;\n    }\n    else\n    {\n        _172 = -_169;\n    }\n    return _172;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _775 = dFdx(i.uv);\n    vec2 _779 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _775;\n        vec2 param_3 = _779;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _775;\n        vec2 param_9 = _779;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _821 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _775;\n        vec2 param_13 = _779;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _832 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _821.xy, _821.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _832.xy, _832.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _891 = fa_tex_fix(param_21, param_22);\n    vec4 _2004 = base_t;\n    _2004.x = _891.x;\n    _2004.y = _891.y;\n    _2004.z = _891.z;\n    base_t = _2004;\n    vec4 _906 = (_2004 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1936 = i.world_normal;\n    vec2 _1959 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _928 = dFdx(i.uv);\n        vec2 _932 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _928;\n            vec2 param_26 = _932;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _928;\n            vec2 param_32 = _932;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _971 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _928;\n            vec2 param_36 = _932;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _982 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _971.xy, _971.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _982.xy, _982.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1041 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1041 * 2.0) - vec3(1.0);\n        bool _1048 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1055;\n        if (_1048)\n        {\n            _1055 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1055 = _1048;\n        }\n        if (_1055)\n        {\n            _1959 = m.xy;\n        }\n        else\n        {\n            vec3 _1064 = m;\n            vec2 _1066 = _1064.xy * fa_mesh_fs_params[6].x;\n            vec3 _2013 = _1064;\n            _2013.x = _1066.x;\n            _2013.y = _1066.y;\n            m = _2013;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2013;\n            _1936 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1080 = dFdx(i.uv);\n    vec2 _1084 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1080;\n        vec2 param_51 = _1084;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1080;\n        vec2 param_57 = _1084;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1123 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1080;\n        vec2 param_61 = _1084;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1134 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1123.xy, _1123.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1134.xy, _1134.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1192 = fa_tex_fix(param_69, param_70);\n    vec4 _2017 = mrt;\n    _2017.x = _1192.x;\n    _2017.y = _1192.y;\n    _2017.z = _1192.z;\n    mrt = _2017;\n    vec2 _1218 = dFdx(i.uv);\n    vec2 _1222 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1218;\n        vec2 param_74 = _1222;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1218;\n        vec2 param_80 = _1222;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1261 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1218;\n        vec2 param_84 = _1222;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1272 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1261.xy, _1261.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1272.xy, _1272.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1332 = fa_tex_fix(param_92, param_93);\n    vec2 _1344 = dFdx(i.uv);\n    vec2 _1348 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1344;\n        vec2 param_97 = _1348;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1344;\n        vec2 param_103 = _1348;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1387 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1344;\n        vec2 param_107 = _1348;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1398 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1387.xy, _1387.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1398.xy, _1398.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1468 = fa_tex_fix(param_115, param_116);\n    float _1941 = fa_mesh_fs_params[20].x;\n    float _1942 = fa_mesh_fs_params[20].y;\n    float _1945 = fa_mesh_fs_params[20].z;\n    float _1944 = fa_mesh_fs_params[21].w;\n    float _1947 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1941 *= _1332.y;\n            _1942 *= _1332.z;\n            _1944 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1945 *= mrt.x;\n            _1947 *= mrt.w;\n        }\n    }\n    return Surface(_906.xyz, _906.w, _1936, clamp(fa_mesh_fs_params[5].x * _1192.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1192.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1332.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1468), _1941, _1942, fa_mesh_fs_params[21].xyz, _1944, _1945, fa_mesh_fs_params[20].w, _1947, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1959);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _203;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _203 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _203 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_203, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _231 = fa_dither_noise();\n        bool _234;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _234 = _231 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _234 = _231 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_234)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1807 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1807 = -_1807;\n    }\n    vec2 param = fa_uv;\n    vec2 _1636 = fa_retro_uv(param);\n    bool _1643 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1651;\n    if (_1643)\n    {\n        _1651 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1651 = _1643;\n    }\n    vec4 _1652;\n    if (_1651)\n    {\n        _1652 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1652 = fa_mesh_fs_params[0];\n    }\n    vec3 _1665 = normalize(_1652.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1807, fa_world_tangent, _1636, fa_vertex_color, _1665, gl_FrontFacing);\n    Surface _1670 = fa_standard_surface(param_1);\n    vec3 _1831 = _1670.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1807, fa_world_tangent, _1636, fa_vertex_color, _1665, gl_FrontFacing);\n    Surface param_3 = _1670;\n    surface(param_2, param_3);\n    _1831 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1680 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _1686 = normalize(_1831);\n    vec3 _1701 = normalize(vec3(dot(fa_pre_r0, _1686), dot(fa_pre_r1, _1686), dot(fa_pre_r2, _1686)));\n    float _1713 = _1701.z;\n    vec2 e = _1701.xy / vec2((abs(_1701.x) + abs(_1701.y)) + abs(_1713));\n    if (_1713 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1756 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1763;\n    if (_1756)\n    {\n        _1763 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1763 = _1756;\n    }\n    if (_1763)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "inst_name": "_197",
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
            "inst_name": "_677",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec4 fa_prev_r0;\nlayout(location = 10) in vec4 fa_prev_r1;\nlayout(location = 11) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _195 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_195 >> 16) & 255), float((_195 >> 8) & 255), float(_195 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _372;\n    if (h <= (-3))\n    {\n        _372 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _372 = h;\n    }\n    return _372;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _395 = fa_morph_header();\n    if (_395 < 0)\n    {\n        return;\n    }\n    int param = _395;\n    vec4 _404 = fa_pal_texel(param);\n    int _410 = min(int(_404.x), 64);\n    int _414 = int(_404.y);\n    int _419 = max(int(_404.z), 1);\n    int _423 = int(_404.w);\n    int _426 = _423 & 1;\n    int _427 = 1 + _426;\n    int _431 = _427 + ((_423 >> 1) & 1);\n    if (gl_VertexID >= _414)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _471;\n    for (int i = 0; i < _410; i++)\n    {\n        int param_1 = (_395 + 1) + (i >> 1);\n        vec4 _466 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _471 = _466.xy;\n        }\n        else\n        {\n            _471 = _466.zw;\n        }\n        int _489 = ((int(_471.x) * _414) + gl_VertexID) * _431;\n        int param_2 = _489;\n        int param_3 = _419;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _471.y);\n        if (shading)\n        {\n            if (_426 != 0)\n            {\n                int param_4 = _489 + 1;\n                int param_5 = _419;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _471.y);\n            }\n            if ((_423 & 2) != 0)\n            {\n                int param_6 = _489 + _427;\n                int param_7 = _419;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _471.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _548 = tangent;\n    vec3 _550 = _548.xyz + dt;\n    tangent.x = _550.x;\n    tangent.y = _550.y;\n    tangent.z = _550.z;\n    bool _564;\n    if (shading)\n    {\n        _564 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _564 = shading;\n    }\n    if (_564)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_423 & 2) != 0)\n        {\n            vec4 _580 = tangent;\n            vec4 _582 = tangent;\n            vec4 _587 = tangent;\n            vec3 _589 = _587.xyz * inversesqrt(max(dot(_580.xyz, _582.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _589.x;\n            tangent.y = _589.y;\n            tangent.z = _589.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _123 = fa_mesh_vs_params[11].x > 0.0;\n    bool _130;\n    if (_123)\n    {\n        _130 = p.w > 0.0;\n    }\n    else\n    {\n        _130 = _123;\n    }\n    if (_130)\n    {\n        vec2 _144 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _145 = p;\n        float _148 = p.w;\n        float _159 = p.w;\n        vec2 _160 = (floor(((_145.xy / vec2(_148)) * _144) + vec2(0.5)) / _144) * _159;\n        p.x = _160.x;\n        p.y = _160.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _172;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _172 = uv * p.w;\n    }\n    else\n    {\n        _172 = uv;\n    }\n    return _172;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _616 = fa_pal_texel(param);\n    int _621 = min(int(_616.x), 64);\n    int _625 = int(_616.y);\n    int _630 = max(int(_616.z), 1);\n    int _634 = int(_616.w);\n    int _642 = (1 + (_634 & 1)) + ((_634 >> 1) & 1);\n    if (gl_VertexID >= _625)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _673;\n    for (int i = 0; i < _621; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _668 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _673 = _668.xy;\n        }\n        else\n        {\n            _673 = _668.zw;\n        }\n        int param_2 = ((int(_673.x) * _625) + gl_VertexID) * _642;\n        int param_3 = _630;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _673.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _709 = int(fa_skin[0].z);\n    int hp = _709;\n    int _712;\n    if (_709 == (-2))\n    {\n        _712 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _712 = fa_morph_at(param);\n    }\n    hp = _712;\n    if (_712 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _828;\n    if (has_prev)\n    {\n        _828 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _828 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _843 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1120 = _843.world_pos;\n    mat4 _847 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _854 = vec4(_1120, 1.0);\n    fa_world_pos = _1120;\n    fa_world_normal = _843.world_normal;\n    fa_world_tangent = _843.world_tangent;\n    fa_vertex_color = _843.color;\n    vec4 _873 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _854;\n    vec4 clip = _873;\n    vec4 param_6 = _873;\n    vec4 _879 = fa_retro_snap(param_6);\n    clip = _879;\n    vec2 param_7 = _843.uv;\n    vec4 param_8 = _879;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_847 * _854).z;\n    fa_pre_r0 = vec3(_847[0].x, _847[1].x, _847[2].x);\n    fa_pre_r1 = vec3(_847[0].y, _847[1].y, _847[2].y);\n    fa_pre_r2 = vec3(_847[0].z, _847[1].z, _847[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_828)\n    {\n        vec4 _942 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _854).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1120 + (fa_prev_model() * _942).xyz) - (model * _942).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_824",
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
            "inst_name": "_197",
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
            "inst_name": "_677",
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
            "inst_name": "_197",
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
            "inst_name": "_677",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _218 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_218 >> 16) & 255), float((_218 >> 8) & 255), float(_218 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _858;\n    if (h <= (-3))\n    {\n        _858 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _858 = h;\n    }\n    return _858;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _878 = fa_morph_header();\n    if (_878 < 0)\n    {\n        return;\n    }\n    int param = _878;\n    vec4 _887 = fa_pal_texel(param);\n    int _893 = min(int(_887.x), 64);\n    int _897 = int(_887.y);\n    int _902 = max(int(_887.z), 1);\n    int _906 = int(_887.w);\n    int _909 = _906 & 1;\n    int _910 = 1 + _909;\n    int _914 = _910 + ((_906 >> 1) & 1);\n    if (gl_VertexID >= _897)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _954;\n    for (int i = 0; i < _893; i++)\n    {\n        int param_1 = (_878 + 1) + (i >> 1);\n        vec4 _949 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _954 = _949.xy;\n        }\n        else\n        {\n            _954 = _949.zw;\n        }\n        int _972 = ((int(_954.x) * _897) + gl_VertexID) * _914;\n        int param_2 = _972;\n        int param_3 = _902;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _954.y);\n        if (shading)\n        {\n            if (_909 != 0)\n            {\n                int param_4 = _972 + 1;\n                int param_5 = _902;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _954.y);\n            }\n            if ((_906 & 2) != 0)\n            {\n                int param_6 = _972 + _910;\n                int param_7 = _902;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _954.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1031 = tangent;\n    vec3 _1033 = _1031.xyz + dt;\n    tangent.x = _1033.x;\n    tangent.y = _1033.y;\n    tangent.z = _1033.z;\n    bool _1047;\n    if (shading)\n    {\n        _1047 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1047 = shading;\n    }\n    if (_1047)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_906 & 2) != 0)\n        {\n            vec4 _1063 = tangent;\n            vec4 _1065 = tangent;\n            vec4 _1070 = tangent;\n            vec3 _1072 = _1070.xyz * inversesqrt(max(dot(_1063.xyz, _1065.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1072.x;\n            tangent.y = _1072.y;\n            tangent.z = _1072.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _376 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _376) & 65535u);\n    return float((weights[i >> 1] >> _376) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _422 = int(fa_skin[1].x);\n    if (_422 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _439 = uintBitsToFloat(weights[i]);\n            int _452 = base + ((int(joints[i]) + ((_439 < 0.0) ? 256 : 0)) * 3);\n            float _455 = abs(_439);\n            int param = _452;\n            r0 += (fa_pal_texel(param) * _455);\n            int param_1 = _452 + 1;\n            r1 += (fa_pal_texel(param_1) * _455);\n            int param_2 = _452 + 2;\n            r2 += (fa_pal_texel(param_2) * _455);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _422)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _506 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_506 == 0.0)\n            {\n                break;\n            }\n            int _517 = base + (param_6 * 3);\n            total += _506;\n            int param_7 = _517;\n            r0 += (fa_pal_texel(param_7) * _506);\n            int param_8 = _517 + 1;\n            r1 += (fa_pal_texel(param_8) * _506);\n            int param_9 = _517 + 2;\n            r2 += (fa_pal_texel(param_9) * _506);\n        }\n        if ((_422 < 8) && (total > 0.0))\n        {\n            vec4 _555 = vec4(total);\n            r0 /= _555;\n            r1 /= _555;\n            r2 /= _555;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _274 = cross(model[1].xyz, model[2].xyz);\n    float _278 = (dot(model[0].xyz, _274) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_274 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _278, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _278), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _146 = fa_mesh_vs_params[11].x > 0.0;\n    bool _153;\n    if (_146)\n    {\n        _153 = p.w > 0.0;\n    }\n    else\n    {\n        _153 = _146;\n    }\n    if (_153)\n    {\n        vec2 _167 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _168 = p;\n        float _171 = p.w;\n        float _182 = p.w;\n        vec2 _183 = (floor(((_168.xy / vec2(_171)) * _167) + vec2(0.5)) / _167) * _182;\n        p.x = _183.x;\n        p.y = _183.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _195;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _195 = uv * p.w;\n    }\n    else\n    {\n        _195 = uv;\n    }\n    return _195;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _640 = int(fa_skin[1].x);\n    if (_640 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _657 = uintBitsToFloat(weights[i]);\n            int _669 = base + ((int(joints[i]) + ((_657 < 0.0) ? 256 : 0)) * 3);\n            float _672 = abs(_657);\n            int param = _669;\n            r0 += (fa_prev_pal_texel(param) * _672);\n            int param_1 = _669 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _672);\n            int param_2 = _669 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _672);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _640)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _723 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_723 == 0.0)\n            {\n                break;\n            }\n            int _734 = base + (param_6 * 3);\n            total += _723;\n            int param_7 = _734;\n            r0 += (fa_prev_pal_texel(param_7) * _723);\n            int param_8 = _734 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _723);\n            int param_9 = _734 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _723);\n        }\n        if ((_640 < 8) && (total > 0.0))\n        {\n            vec4 _772 = vec4(total);\n            r0 /= _772;\n            r1 /= _772;\n            r2 /= _772;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1099 = fa_pal_texel(param);\n    int _1104 = min(int(_1099.x), 64);\n    int _1108 = int(_1099.y);\n    int _1113 = max(int(_1099.z), 1);\n    int _1117 = int(_1099.w);\n    int _1125 = (1 + (_1117 & 1)) + ((_1117 >> 1) & 1);\n    if (gl_VertexID >= _1108)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1156;\n    for (int i = 0; i < _1104; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1151 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1156 = _1151.xy;\n        }\n        else\n        {\n            _1156 = _1151.zw;\n        }\n        int param_2 = ((int(_1156.x) * _1108) + gl_VertexID) * _1125;\n        int param_3 = _1113;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1156.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1192 = int(fa_skin[0].z);\n    int hp = _1192;\n    int _1195;\n    if (_1192 == (-2))\n    {\n        _1195 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1195 = fa_morph_at(param);\n    }\n    hp = _1195;\n    if (_1195 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1491 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1491) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1306;\n    if (has_prev)\n    {\n        _1306 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1306 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1321 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec3 _1622 = _1321.world_pos;\n    mat4 _1325 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1332 = vec4(_1622, 1.0);\n    fa_world_pos = _1622;\n    fa_world_normal = _1321.world_normal;\n    fa_world_tangent = _1321.world_tangent;\n    fa_vertex_color = _1321.color;\n    vec4 _1351 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1332;\n    vec4 clip = _1351;\n    vec4 param_6 = _1351;\n    vec4 _1357 = fa_retro_snap(param_6);\n    clip = _1357;\n    vec2 param_7 = _1321.uv;\n    vec4 param_8 = _1357;\n    fa_uv = fa_retro_uv_out(param_7, param_8);\n    fa_pre_depth = -(_1325 * _1332).z;\n    fa_pre_r0 = vec3(_1325[0].x, _1325[1].x, _1325[2].x);\n    fa_pre_r1 = vec3(_1325[0].y, _1325[1].y, _1325[2].y);\n    fa_pre_r2 = vec3(_1325[0].z, _1325[1].z, _1325[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1306)\n    {\n        vec4 _1420 = vec4(position, 1.0);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1332).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4((_1622 + (fa_prev_model() * _1420).xyz) - (model * _1420).xyz, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1500 = int(fa_inst_m0.w);\n    fa_anim_header = _1500;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1500;\n    mat4 _1576 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1576;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "inst_name": "_140",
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
            "inst_name": "_410",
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
            "inst_name": "_1302",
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
            "inst_name": "_197",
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
            "inst_name": "_677",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[72];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 5) in vec3 fa_hash_pos;\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nfloat fa_water_see;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _214;\n    if (info.x < 0.0)\n    {\n        _214 = (-1.0) - info.x;\n    }\n    else\n    {\n        _214 = info.x;\n    }\n    int _226 = int(_214);\n    int param = _226 + (level >> 1);\n    vec4 _233 = fa_vt_texel(param);\n    vec2 _238;\n    if ((level & 1) == 0)\n    {\n        _238 = _233.xy;\n    }\n    else\n    {\n        _238 = _233.zw;\n    }\n    vec2 _257 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _260 = fract(uv);\n    vec2 _275 = min(floor((_260 * _257) * vec2(0.0078125)), ceil(_257 * vec2(0.0078125)) - vec2(1.0));\n    int _291 = (int(_238.x) + (int(_275.y) * int(_238.y))) + int(_275.x);\n    int param_1 = (_226 + 8) + (_291 >> 2);\n    vec4 _300 = fa_vt_texel(param_1);\n    int _303 = _291 & 3;\n    float _307;\n    if (_303 == 0)\n    {\n        _307 = _300.x;\n    }\n    else\n    {\n        float _315;\n        if (_303 == 1)\n        {\n            _315 = _300.y;\n        }\n        else\n        {\n            float _323;\n            if (_303 == 2)\n            {\n                _323 = _300.z;\n            }\n            else\n            {\n                _323 = _300.w;\n            }\n            _315 = _323;\n        }\n        _307 = _315;\n    }\n    float _337 = max(_307 - 1.0, 0.0);\n    float _342 = floor(_337 * 0.000244140625);\n    float _347 = _337 - (_342 * 4096.0);\n    float _352 = floor(_347 * 0.015625);\n    vec2 _368 = max(floor(info.yz * exp2(-_342)), vec2(1.0));\n    return vec4((((vec2(_347 - (_352 * 64.0), _352) * 136.0) + vec2(4.0)) + clamp((_260 * _368) - (min(floor(_275 * exp2(float(level) - _342)), ceil(_368 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _368 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _425 = dx * info.yz;\n    vec2 _430 = dy * info.yz;\n    float _434 = dot(_425, _425);\n    float _438 = dot(_430, _430);\n    float _460 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _471 = clamp((0.5 * log2(max(max(min(_434, _438), max(_434, _438) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _460);\n    float _474 = floor(_471);\n    weight = _471 - _474;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_474);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_474 + 1.0, _460));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _501 = dx * tap.zw;\n    vec2 _506 = dy * tap.zw;\n    float _514 = max(length(_501), length(_506)) * side;\n    float _518;\n    if (_514 > 4.0)\n    {\n        _518 = 4.0 / _514;\n    }\n    else\n    {\n        _518 = 1.0;\n    }\n    return vec4(_501 * _518, _506 * _518);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _560 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _566 = min(_560, vec2(128.0) - _560);\n    vec3 _581 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _590 = bvec3(min(_566.x, _566.y) < 2.0);\n    return vec4(vec3(_590.x ? vec3(0.0).x : _581.x, _590.y ? vec3(0.0).y : _581.y, _590.z ? vec3(0.0).z : _581.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _647 = fa_linear_to_srgb(param);\n        c = _647;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _655 = fa_srgb_to_linear(param_1);\n            c = _655;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _109;\n    if (i.front_facing)\n    {\n        _109 = i.world_normal;\n    }\n    else\n    {\n        _109 = -i.world_normal;\n    }\n    vec3 _133 = normalize(i.world_tangent.xyz - (_109 * dot(_109, i.world_tangent.xyz)));\n    vec3 _161 = normalize(((_133 * m.x) + ((cross(_109, _133) * i.world_tangent.w) * m.y)) + (_109 * m.z));\n    vec3 _164;\n    if (i.front_facing)\n    {\n        _164 = _161;\n    }\n    else\n    {\n        _164 = -_161;\n    }\n    return _164;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _671 = dFdx(i.uv);\n    vec2 _675 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _671;\n        vec2 param_3 = _675;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _671;\n        vec2 param_9 = _675;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _725 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _671;\n        vec2 param_13 = _675;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _736 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _725.xy, _725.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _736.xy, _736.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _795 = fa_tex_fix(param_21, param_22);\n    vec4 _1931 = base_t;\n    _1931.x = _795.x;\n    _1931.y = _795.y;\n    _1931.z = _795.z;\n    base_t = _1931;\n    vec4 _810 = (_1931 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1869 = i.world_normal;\n    vec2 _1892 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _832 = dFdx(i.uv);\n        vec2 _836 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _832;\n            vec2 param_26 = _836;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _832;\n            vec2 param_32 = _836;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _875 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _832;\n            vec2 param_36 = _836;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _886 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _875.xy, _875.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _886.xy, _886.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _945 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_945 * 2.0) - vec3(1.0);\n        bool _952 = fa_mesh_fs_params[58].w > 0.5;\n        bool _959;\n        if (_952)\n        {\n            _959 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _959 = _952;\n        }\n        if (_959)\n        {\n            _1892 = m.xy;\n        }\n        else\n        {\n            vec3 _968 = m;\n            vec2 _970 = _968.xy * fa_mesh_fs_params[6].x;\n            vec3 _1940 = _968;\n            _1940.x = _970.x;\n            _1940.y = _970.y;\n            m = _1940;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1940;\n            _1869 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _984 = dFdx(i.uv);\n    vec2 _988 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _984;\n        vec2 param_51 = _988;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _984;\n        vec2 param_57 = _988;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1027 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _984;\n        vec2 param_61 = _988;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1038 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1027.xy, _1027.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1038.xy, _1038.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1096 = fa_tex_fix(param_69, param_70);\n    vec4 _1944 = mrt;\n    _1944.x = _1096.x;\n    _1944.y = _1096.y;\n    _1944.z = _1096.z;\n    mrt = _1944;\n    vec2 _1122 = dFdx(i.uv);\n    vec2 _1126 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1122;\n        vec2 param_74 = _1126;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1122;\n        vec2 param_80 = _1126;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1165 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1122;\n        vec2 param_84 = _1126;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1176 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1165.xy, _1165.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1176.xy, _1176.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1236 = fa_tex_fix(param_92, param_93);\n    vec2 _1248 = dFdx(i.uv);\n    vec2 _1252 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1248;\n        vec2 param_97 = _1252;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1248;\n        vec2 param_103 = _1252;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1291 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1248;\n        vec2 param_107 = _1252;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1302 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1291.xy, _1291.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1302.xy, _1302.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1373 = fa_tex_fix(param_115, param_116);\n    float _1874 = fa_mesh_fs_params[20].x;\n    float _1875 = fa_mesh_fs_params[20].y;\n    float _1878 = fa_mesh_fs_params[20].z;\n    float _1877 = fa_mesh_fs_params[21].w;\n    float _1880 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1874 *= _1236.y;\n            _1875 *= _1236.z;\n            _1877 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1878 *= mrt.x;\n            _1880 *= mrt.w;\n        }\n    }\n    return Surface(_810.xyz, _810.w, _1869, clamp(fa_mesh_fs_params[5].x * _1096.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1096.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1236.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1373), _1874, _1875, fa_mesh_fs_params[21].xyz, _1877, _1878, fa_mesh_fs_params[20].w, _1880, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1892);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_shadow_hash3(inout vec3 p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += vec3(dot(p, p.zyx + vec3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    vec3 _1532 = dFdx(fa_hash_pos);\n    vec3 _1535 = dFdy(fa_hash_pos);\n    float _1540 = log2(max(max(length(_1532), length(_1535)), 9.9999999747524270787835121154785e-07));\n    float _1543 = fract(_1540);\n    vec3 _1552 = fa_hash_pos * exp2(-floor(_1540));\n    vec3 param = floor(_1552 + vec3(0.37000000476837158203125));\n    float _1558 = fa_shadow_hash3(param);\n    vec3 param_1 = floor((_1552 * 0.5) + vec3(0.37000000476837158203125));\n    float _1567 = fa_shadow_hash3(param_1);\n    float _1569 = mix(_1558, _1567, _1543);\n    float _1576 = clamp(min(_1543, 1.0 - _1543), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_1569 < _1576)\n    {\n        return (_1569 * _1569) / ((2.0 * _1576) * (1.0 - _1576));\n    }\n    float _1594 = 1.0 - _1576;\n    if (_1569 < _1594)\n    {\n        return (_1569 - (0.5 * _1576)) / _1594;\n    }\n    float _1607 = 1.0 - _1569;\n    return 1.0 - ((_1607 * _1607) / ((2.0 * _1576) * _1594));\n}\n\nvoid main()\n{\n    fa_water_see = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _1740 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1740 = -_1740;\n    }\n    bool _1656 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1666;\n    if (_1656)\n    {\n        _1666 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1666 = _1656;\n    }\n    vec4 _1667;\n    if (_1666)\n    {\n        _1667 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1667 = fa_mesh_fs_params[0];\n    }\n    vec3 _1680 = normalize(_1667.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _1740, fa_world_tangent, fa_uv, fa_vertex_color, _1680, gl_FrontFacing);\n    Surface _1685 = fa_standard_surface(param);\n    float _1763 = _1685.alpha;\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1740, fa_world_tangent, fa_uv, fa_vertex_color, _1680, gl_FrontFacing);\n    Surface param_2 = _1685;\n    surface(param_1, param_2);\n    _1763 = param_2.alpha;\n    float threshold = fa_material[0].x;\n    float _1699 = fa_shadow_threshold();\n    if (fa_mesh_fs_params[22].w > 1.5)\n    {\n        threshold += ((((_1699 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * min(fa_material[0].x, 1.0 - fa_material[0].x));\n    }\n    if (_1763 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "inst_name": "_682",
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
            "inst_name": "_1695",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _85 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_85 >> 16) & 255), float((_85 >> 8) & 255), float(_85 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _268;\n    if (h <= (-3))\n    {\n        _268 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _268 = h;\n    }\n    return _268;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _292 = fa_morph_header();\n    if (_292 < 0)\n    {\n        return;\n    }\n    int param = _292;\n    vec4 _301 = fa_pal_texel(param);\n    int _307 = min(int(_301.x), 64);\n    int _311 = int(_301.y);\n    int _316 = max(int(_301.z), 1);\n    int _320 = int(_301.w);\n    int _323 = _320 & 1;\n    int _324 = 1 + _323;\n    int _328 = _324 + ((_320 >> 1) & 1);\n    if (gl_VertexID >= _311)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _368;\n    for (int i = 0; i < _307; i++)\n    {\n        int param_1 = (_292 + 1) + (i >> 1);\n        vec4 _363 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _368 = _363.xy;\n        }\n        else\n        {\n            _368 = _363.zw;\n        }\n        int _386 = ((int(_368.x) * _311) + gl_VertexID) * _328;\n        int param_2 = _386;\n        int param_3 = _316;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _368.y);\n        if (shading)\n        {\n            if (_323 != 0)\n            {\n                int param_4 = _386 + 1;\n                int param_5 = _316;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _368.y);\n            }\n            if ((_320 & 2) != 0)\n            {\n                int param_6 = _386 + _324;\n                int param_7 = _316;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _368.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _445 = tangent;\n    vec3 _447 = _445.xyz + dt;\n    tangent.x = _447.x;\n    tangent.y = _447.y;\n    tangent.z = _447.z;\n    bool _461;\n    if (shading)\n    {\n        _461 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _461 = shading;\n    }\n    if (_461)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_320 & 2) != 0)\n        {\n            vec4 _477 = tangent;\n            vec4 _479 = tangent;\n            vec4 _484 = tangent;\n            vec3 _486 = _484.xyz * inversesqrt(max(dot(_477.xyz, _479.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _486.x;\n            tangent.y = _486.y;\n            tangent.z = _486.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData _601 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vec3 _648 = _601.world_pos;\n    fa_world_pos = _648;\n    fa_world_normal = _601.world_normal;\n    fa_world_tangent = _601.world_tangent;\n    fa_uv = _601.uv;\n    fa_vertex_color = _601.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_648, 1.0);\n}\n\n",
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
            "inst_name": "_196",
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
          },
          {
            "slot": 1,
            "stage": "fragment",
            "size": 1152,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_682",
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
            "inst_name": "_1695",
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
            "inst_name": "_682",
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
            "inst_name": "_1695",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 5) out vec3 fa_hash_pos;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _264 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _264) & 65535u);\n    return float((weights[i >> 1] >> _264) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _312 = int(fa_skin[1].x);\n    if (_312 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _329 = uintBitsToFloat(weights[i]);\n            int _342 = base + ((int(joints[i]) + ((_329 < 0.0) ? 256 : 0)) * 3);\n            float _345 = abs(_329);\n            int param = _342;\n            r0 += (fa_pal_texel(param) * _345);\n            int param_1 = _342 + 1;\n            r1 += (fa_pal_texel(param_1) * _345);\n            int param_2 = _342 + 2;\n            r2 += (fa_pal_texel(param_2) * _345);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _312)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _396 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_396 == 0.0)\n            {\n                break;\n            }\n            int _407 = base + (param_6 * 3);\n            total += _396;\n            int param_7 = _407;\n            r0 += (fa_pal_texel(param_7) * _396);\n            int param_8 = _407 + 1;\n            r1 += (fa_pal_texel(param_8) * _396);\n            int param_9 = _407 + 2;\n            r2 += (fa_pal_texel(param_9) * _396);\n        }\n        if ((_312 < 8) && (total > 0.0))\n        {\n            vec4 _445 = vec4(total);\n            r0 /= _445;\n            r1 /= _445;\n            r2 /= _445;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _101 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_101 >> 16) & 255), float((_101 >> 8) & 255), float(_101 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _531;\n    if (h <= (-3))\n    {\n        _531 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _531 = h;\n    }\n    return _531;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _551 = fa_morph_header();\n    if (_551 < 0)\n    {\n        return;\n    }\n    int param = _551;\n    vec4 _560 = fa_pal_texel(param);\n    int _566 = min(int(_560.x), 64);\n    int _570 = int(_560.y);\n    int _575 = max(int(_560.z), 1);\n    int _579 = int(_560.w);\n    int _582 = _579 & 1;\n    int _583 = 1 + _582;\n    int _587 = _583 + ((_579 >> 1) & 1);\n    if (gl_VertexID >= _570)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _627;\n    for (int i = 0; i < _566; i++)\n    {\n        int param_1 = (_551 + 1) + (i >> 1);\n        vec4 _622 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _627 = _622.xy;\n        }\n        else\n        {\n            _627 = _622.zw;\n        }\n        int _645 = ((int(_627.x) * _570) + gl_VertexID) * _587;\n        int param_2 = _645;\n        int param_3 = _575;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _627.y);\n        if (shading)\n        {\n            if (_582 != 0)\n            {\n                int param_4 = _645 + 1;\n                int param_5 = _575;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _627.y);\n            }\n            if ((_579 & 2) != 0)\n            {\n                int param_6 = _645 + _583;\n                int param_7 = _575;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _627.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _704 = tangent;\n    vec3 _706 = _704.xyz + dt;\n    tangent.x = _706.x;\n    tangent.y = _706.y;\n    tangent.z = _706.z;\n    bool _720;\n    if (shading)\n    {\n        _720 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _720 = shading;\n    }\n    if (_720)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_579 & 2) != 0)\n        {\n            vec4 _736 = tangent;\n            vec4 _738 = tangent;\n            vec4 _743 = tangent;\n            vec3 _745 = _743.xyz * inversesqrt(max(dot(_736.xyz, _738.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _745.x;\n            tangent.y = _745.y;\n            tangent.z = _745.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _151 = cross(model[1].xyz, model[2].xyz);\n    float _156 = (dot(model[0].xyz, _151) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_151 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _156, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _156), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _774 = int(fa_inst_m0.w);\n    fa_anim_header = _774;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = _774;\n    mat4 _834 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _834;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData _873 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vec3 _920 = _873.world_pos;\n    fa_world_pos = _920;\n    fa_world_normal = _873.world_normal;\n    fa_world_tangent = _873.world_tangent;\n    fa_uv = _873.uv;\n    fa_vertex_color = _873.color;\n    fa_hash_pos = fa_position;\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(_920, 1.0);\n}\n\n",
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
            "inst_name": "_211",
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
            "inst_name": "_298",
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
            "inst_name": "_682",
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
            "inst_name": "_1695",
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
