{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7453[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\nlayout(binding = 7) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 11) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 12) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _11132;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _11132 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11132 = uv;\n    }\n    return _11132;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2410 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2417;\n    if (!_2410)\n    {\n        _2417 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2417 = _2410;\n    }\n    bool _2425;\n    if (!_2417)\n    {\n        _2425 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2425 = _2417;\n    }\n    bool _2432;\n    if (!_2425)\n    {\n        _2432 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2432 = _2425;\n    }\n    bool _2439;\n    if (!_2432)\n    {\n        _2439 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2439 = _2432;\n    }\n    if (_2439)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2448 = vec4(world_pos, 1.0);\n    float _2454 = dot(fa_mesh_fs_params[16], _2448);\n    if (!(_2454 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2476 = vec2(dot(fa_mesh_fs_params[14], _2448), dot(fa_mesh_fs_params[15], _2448)) / vec2(_2454);\n    int _2480 = int(fa_mesh_fs_params[18].x);\n    int _2484 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2484) + clamp(int(floor(((_2476.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2484 - 1)) * _2480)) + clamp(int(floor(((_2476.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2480 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2560 = fa_cluster_texel(param);\n    return ivec2(int(_2560.x), int(_2560.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9435 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9438 = fwidth(_9435);\n    bool _9441 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9448;\n    if (!_9441)\n    {\n        _9448 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9448 = _9441;\n    }\n    if (_9448)\n    {\n        fa_rt_slope = min(1.5 * _9438, 0.100000001490116119384765625 * _9435);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9463 = fa_cluster_lookup(param);\n    fa_cl_slot = _9463.x;\n    fa_cl_local = _9463.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10698;\n    if (info.x < 0.0)\n    {\n        _10698 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10698 = info.x;\n    }\n    int _10709 = int(_10698);\n    int param = _10709 + (level >> 1);\n    vec4 _10716 = fa_vt_texel(param);\n    vec2 _10721;\n    if ((level & 1) == 0)\n    {\n        _10721 = _10716.xy;\n    }\n    else\n    {\n        _10721 = _10716.zw;\n    }\n    vec2 _10739 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10742 = fract(uv);\n    vec2 _10756 = min(floor((_10742 * _10739) * vec2(0.0078125)), ceil(_10739 * vec2(0.0078125)) - vec2(1.0));\n    int _10772 = (int(_10721.x) + (int(_10756.y) * int(_10721.y))) + int(_10756.x);\n    int param_1 = (_10709 + 8) + (_10772 >> 2);\n    vec4 _10780 = fa_vt_texel(param_1);\n    int _10783 = _10772 & 3;\n    float _10787;\n    if (_10783 == 0)\n    {\n        _10787 = _10780.x;\n    }\n    else\n    {\n        float _10795;\n        if (_10783 == 1)\n        {\n            _10795 = _10780.y;\n        }\n        else\n        {\n            float _10803;\n            if (_10783 == 2)\n            {\n                _10803 = _10780.z;\n            }\n            else\n            {\n                _10803 = _10780.w;\n            }\n            _10795 = _10803;\n        }\n        _10787 = _10795;\n    }\n    float _10817 = max(_10787 - 1.0, 0.0);\n    float _10821 = floor(_10817 * 0.000244140625);\n    float _10826 = _10817 - (_10821 * 4096.0);\n    float _10830 = floor(_10826 * 0.015625);\n    vec2 _10846 = max(floor(info.yz * exp2(-_10821)), vec2(1.0));\n    return vec4((((vec2(_10826 - (_10830 * 64.0), _10830) * 136.0) + vec2(4.0)) + clamp((_10742 * _10846) - (min(floor(_10756 * exp2(float(level) - _10821)), ceil(_10846 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10846 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10899 = dx * info.yz;\n    vec2 _10904 = dy * info.yz;\n    float _10908 = dot(_10899, _10899);\n    float _10912 = dot(_10904, _10904);\n    float _10933 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10942 = clamp((0.5 * log2(max(max(min(_10908, _10912), max(_10908, _10912) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10933);\n    float _10945 = floor(_10942);\n    weight = _10942 - _10945;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10945);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10945 + 1.0, _10933));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _10972 = dx * tap.zw;\n    vec2 _10977 = dy * tap.zw;\n    float _10985 = max(length(_10972), length(_10977)) * side;\n    float _10989;\n    if (_10985 > 4.0)\n    {\n        _10989 = 4.0 / _10985;\n    }\n    else\n    {\n        _10989 = 1.0;\n    }\n    return vec4(_10972 * _10989, _10977 * _10989);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _11031 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _11037 = min(_11031, vec2(128.0) - _11031);\n    vec3 _11050 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _11058 = bvec3(min(_11037.x, _11037.y) < 2.0);\n    return vec4(vec3(_11058.x ? vec3(0.0).x : _11050.x, _11058.y ? vec3(0.0).y : _11050.y, _11058.z ? vec3(0.0).z : _11050.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _11116 = fa_linear_to_srgb(param);\n        c = _11116;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _11124 = fa_srgb_to_linear(param_1);\n            c = _11124;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _1093;\n    if (i.front_facing)\n    {\n        _1093 = i.world_normal;\n    }\n    else\n    {\n        _1093 = -i.world_normal;\n    }\n    vec3 _1116 = normalize(i.world_tangent.xyz - (_1093 * dot(_1093, i.world_tangent.xyz)));\n    vec3 _1139 = normalize(((_1116 * m.x) + ((cross(_1093, _1116) * i.world_tangent.w) * m.y)) + (_1093 * m.z));\n    vec3 _1142;\n    if (i.front_facing)\n    {\n        _1142 = _1139;\n    }\n    else\n    {\n        _1142 = -_1139;\n    }\n    return _1142;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _11261 = dFdx(i.uv);\n    vec2 _11265 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _11261;\n        vec2 param_3 = _11265;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _11261;\n        vec2 param_9 = _11265;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _11305 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _11261;\n        vec2 param_13 = _11265;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _11316 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _11305.xy, _11305.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _11316.xy, _11316.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _11375 = fa_tex_fix(param_21, param_22);\n    vec4 _17486 = base_t;\n    _17486.x = _11375.x;\n    _17486.y = _11375.y;\n    _17486.z = _11375.z;\n    base_t = _17486;\n    vec4 _11389 = (_17486 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _17121 = i.world_normal;\n    vec2 _17144 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11409 = dFdx(i.uv);\n        vec2 _11413 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11409;\n            vec2 param_26 = _11413;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11409;\n            vec2 param_32 = _11413;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11452 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11409;\n            vec2 param_36 = _11413;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11463 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11452.xy, _11452.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11463.xy, _11463.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11522 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11522 * 2.0) - vec3(1.0);\n        bool _11529 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11536;\n        if (_11529)\n        {\n            _11536 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11536 = _11529;\n        }\n        if (_11536)\n        {\n            _17144 = m.xy;\n        }\n        else\n        {\n            vec3 _11545 = m;\n            vec2 _11547 = _11545.xy * fa_mesh_fs_params[6].x;\n            vec3 _17495 = _11545;\n            _17495.x = _11547.x;\n            _17495.y = _11547.y;\n            m = _17495;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _17495;\n            _17121 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11561 = dFdx(i.uv);\n    vec2 _11565 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11561;\n        vec2 param_51 = _11565;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11561;\n        vec2 param_57 = _11565;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11604 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11561;\n        vec2 param_61 = _11565;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11615 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11604.xy, _11604.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11615.xy, _11615.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11673 = fa_tex_fix(param_69, param_70);\n    vec4 _17499 = mrt;\n    _17499.x = _11673.x;\n    _17499.y = _11673.y;\n    _17499.z = _11673.z;\n    mrt = _17499;\n    vec2 _11697 = dFdx(i.uv);\n    vec2 _11701 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11697;\n        vec2 param_74 = _11701;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11697;\n        vec2 param_80 = _11701;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11740 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11697;\n        vec2 param_84 = _11701;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11751 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11740.xy, _11740.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11751.xy, _11751.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11810 = fa_tex_fix(param_92, param_93);\n    vec2 _11822 = dFdx(i.uv);\n    vec2 _11826 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11822;\n        vec2 param_97 = _11826;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11822;\n        vec2 param_103 = _11826;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11865 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11822;\n        vec2 param_107 = _11826;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11876 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11865.xy, _11865.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11876.xy, _11876.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11946 = fa_tex_fix(param_115, param_116);\n    float _17126 = fa_mesh_fs_params[20].x;\n    float _17127 = fa_mesh_fs_params[20].y;\n    float _17130 = fa_mesh_fs_params[20].z;\n    float _17129 = fa_mesh_fs_params[21].w;\n    float _17132 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _17126 *= _11810.y;\n            _17127 *= _11810.z;\n            _17129 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _17130 *= mrt.x;\n            _17132 *= mrt.w;\n        }\n    }\n    return Surface(_11389.xyz, _11389.w, _17121, clamp(fa_mesh_fs_params[5].x * _11673.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11673.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11810.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11946), _17126, _17127, fa_mesh_fs_params[21].xyz, _17129, _17130, fa_mesh_fs_params[20].w, _17132, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _17144);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14838 = fa_light_texel(param);\n    vec2 _14843;\n    if ((level & 1) == 0)\n    {\n        _14843 = _14838.xy;\n    }\n    else\n    {\n        _14843 = _14838.zw;\n    }\n    vec2 _14861 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14875 = min(floor((uv * _14861) * vec2(0.0078125)), ceil(_14861 * vec2(0.0078125)) - vec2(1.0));\n    int _14891 = (int(_14843.x) + (int(_14875.y) * int(_14843.y))) + int(_14875.x);\n    int param_1 = (base_levels + 8) + (_14891 >> 2);\n    vec4 _14899 = fa_light_texel(param_1);\n    int _14902 = _14891 & 3;\n    float _14906;\n    if (_14902 == 0)\n    {\n        _14906 = _14899.x;\n    }\n    else\n    {\n        float _14914;\n        if (_14902 == 1)\n        {\n            _14914 = _14899.y;\n        }\n        else\n        {\n            float _14922;\n            if (_14902 == 2)\n            {\n                _14922 = _14899.z;\n            }\n            else\n            {\n                _14922 = _14899.w;\n            }\n            _14914 = _14922;\n        }\n        _14906 = _14914;\n    }\n    float _14936 = max(_14906 - 1.0, 0.0);\n    float _14940 = floor(_14936 * 0.000244140625);\n    float _14945 = _14936 - (_14940 * 4096.0);\n    float _14949 = floor(_14945 * 0.015625);\n    vec2 _14965 = max(floor(g0.yz * exp2(-_14940)), vec2(1.0));\n    return vec4(((vec2(_14945 - (_14949 * 64.0), _14949) * 136.0) + vec2(4.0)) + clamp((uv * _14965) - (min(floor(_14875 * exp2(float(level) - _14940)), ceil(_14965 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _14965);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _15012 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _15012 - 1;\n    vec4 _15017 = fa_light_texel(param);\n    int param_1 = _15012;\n    vec4 _15022 = fa_light_texel(param_1);\n    int param_2 = _15012 + 1;\n    vec4 _15027 = fa_light_texel(param_2);\n    int param_3 = _15012 + 2;\n    vec4 _15032 = fa_light_texel(param_3);\n    int param_4 = _15012 + 3;\n    vec4 _15037 = fa_light_texel(param_4);\n    int param_5 = _15012 + 4;\n    vec4 _15042 = fa_light_texel(param_5);\n    vec4 _15048 = vec4(world, 1.0);\n    float _15055 = dot(_15022, _15048);\n    vec3 _15062 = dFdx(world);\n    vec3 _15065 = dFdy(world);\n    vec2 _15070 = _15037.xy;\n    vec2 _15073 = (vec3(dot(_15017, _15048), _15055, dot(_15027, _15048)).xz * _15070) + vec2(0.5);\n    bool _15077 = any(lessThan(_15073, vec2(0.0)));\n    bool _15084;\n    if (!_15077)\n    {\n        _15084 = any(greaterThan(_15073, vec2(1.0)));\n    }\n    else\n    {\n        _15084 = _15077;\n    }\n    if (_15084)\n    {\n        return;\n    }\n    vec3 _15090 = _15017.xyz;\n    vec3 _15094 = _15027.xyz;\n    vec2 _15102 = _15032.yz;\n    vec2 _15103 = (vec2(dot(_15090, _15062), dot(_15094, _15062)) * _15070) * _15102;\n    vec2 _15119 = (vec2(dot(_15090, _15065), dot(_15094, _15065)) * _15070) * _15102;\n    float _15123 = dot(_15103, _15103);\n    float _15127 = dot(_15119, _15119);\n    vec4 param_6 = _15032;\n    int param_7 = int(_15032.x + 0.5);\n    vec2 param_8 = _15073;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_15123, _15127), max(_15123, _15127) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15037.z - 1.0));\n    vec4 _15160 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _15165 = _15160.xy - vec2(0.5);\n    vec2 _15168 = floor(_15165);\n    ivec2 _15169 = ivec2(_15168);\n    vec2 _15180 = _15165 - _15168;\n    vec4 _15187 = texelFetch(fa_emissive_tex_fa_smp, _15169, 0);\n    vec4 _15195 = texelFetch(fa_emissive_tex_fa_smp, _15169 + ivec2(1, 0), 0);\n    vec4 _15203 = texelFetch(fa_emissive_tex_fa_smp, _15169 + ivec2(0, 1), 0);\n    vec4 _15211 = texelFetch(fa_emissive_tex_fa_smp, _15169 + ivec2(1), 0);\n    ivec2 _15218 = _15169 + ivec2(int(_15032.w + 0.5), 0);\n    vec4 _15220 = texelFetch(fa_emissive_tex_fa_smp, _15218, 0);\n    vec4 _15230 = texelFetch(fa_emissive_tex_fa_smp, _15218 + ivec2(1, 0), 0);\n    vec4 _15240 = texelFetch(fa_emissive_tex_fa_smp, _15218 + ivec2(0, 1), 0);\n    vec4 _15250 = texelFetch(fa_emissive_tex_fa_smp, _15218 + ivec2(1), 0);\n    float _15261 = ((_15187.w * 65280.0) + (_15220.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15270 = ((_15195.w * 65280.0) + (_15230.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15279 = ((_15203.w * 65280.0) + (_15240.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15288 = ((_15211.w * 65280.0) + (_15250.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15295 = _15180.x;\n    float _15303 = _15180.y;\n    float _15306 = _15042.y;\n    float _15321 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_15055 - (_15042.x + (mix(mix(_15261, _15270, _15295), mix(_15279, _15288, _15295), _15303) * _15306))) * _15042.z);\n    if (_15321 <= 0.0)\n    {\n        return;\n    }\n    vec4 _15332 = vec4(_15295);\n    vec4 _15342 = vec4(_15303);\n    vec4 _15343 = mix(mix(_15187, _15195, _15332), mix(_15203, _15211, _15332), _15342);\n    vec4 _15360 = mix(mix(_15220, _15230, _15332), mix(_15240, _15250, _15332), _15342);\n    vec2 _15370 = vec2(1.0) / max(_15070 * _15160.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15408 = (_15360.xy * 2.0) - vec2(1.0);\n    vec3 _15428 = (normalize(vec3(-((mix(_15270 - _15261, _15288 - _15279, _15303) * _15306) / _15370.x), 1.0, -((mix(_15279 - _15261, _15288 - _15270, _15295) * _15306) / _15370.y))) * sqrt(max(1.0 - dot(_15408, _15408), 0.0))) + vec3(_15408.x, 0.0, _15408.y);\n    vec3 _15453;\n    if (_15037.w > 0.5)\n    {\n        vec3 param_10 = _15343.xyz;\n        float param_11 = 1.0;\n        vec3 _15460 = fa_tex_fix(param_10, param_11);\n        _15453 = _15460;\n    }\n    else\n    {\n        _15453 = _15343.xyz;\n    }\n    vec3 _15466 = vec3(_15321);\n    s.albedo = mix(s.albedo, _15453, _15466);\n    s.normal = normalize(mix(s.normal, normalize(((_15090 * _15428.x) + (_15022.xyz * _15428.y)) + (_15094 * _15428.z)), _15466));\n    s.roughness = mix(s.roughness, _15360.z, _15321);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2640 = rect.zw - rect.xy;\n    vec2 _2644 = _2640 * atlas;\n    vec2 _2648 = ddx * _2644;\n    vec2 _2652 = ddy * _2644;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2640), clamp(0.5 * log2(max(max(dot(_2648, _2648), dot(_2652, _2652)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2685 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2692;\n    if (!_2685)\n    {\n        _2692 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2692 = _2685;\n    }\n    if (_2692)\n    {\n        return;\n    }\n    vec3 _2698 = dFdx(world_pos);\n    vec3 _2701 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2705 = fa_cluster_texel(param);\n    int _2709 = int(_2705.w);\n    if (_2709 < 1)\n    {\n        return;\n    }\n    int _2719 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2719;\n    vec4 _2723 = fa_light_texel(param_1);\n    vec2 _2726 = _2723.yz;\n    int _2730 = int(_2723.w);\n    int param_2 = _2719 + 1;\n    vec4 _2735 = fa_light_texel(param_2);\n    float _2736 = _2735.x;\n    int _2742 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2746 = int(_2705.z);\n    vec3 _3011;\n    for (int k = 0; k < _2709; k++)\n    {\n        int _2759 = _2746 + k;\n        int param_3 = _2730 + (_2759 >> 2);\n        int _2776 = (_2719 + 2) + (int(fa_light_texel(param_3)[_2759 & 3]) * 7);\n        int param_4 = _2776 + 6;\n        vec4 _2781 = fa_light_texel(param_4);\n        if (((int(_2781.w + 0.5) >> _2742) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2776;\n        vec4 _2796 = fa_light_texel(param_5);\n        int param_6 = _2776 + 1;\n        vec4 _2801 = fa_light_texel(param_6);\n        int param_7 = _2776 + 2;\n        vec4 _2806 = fa_light_texel(param_7);\n        vec3 _2809 = _2796.xyz;\n        float _2814 = dot(_2809, world_pos) + _2796.w;\n        vec3 _2816 = _2801.xyz;\n        float _2821 = dot(_2816, world_pos) + _2801.w;\n        vec3 _2823 = _2806.xyz;\n        float _2828 = dot(_2823, world_pos) + _2806.w;\n        bool _2833 = abs(_2814) > 0.5;\n        bool _2841;\n        if (!_2833)\n        {\n            _2841 = abs(_2821) > 0.5;\n        }\n        else\n        {\n            _2841 = _2833;\n        }\n        bool _2849;\n        if (!_2841)\n        {\n            _2849 = abs(_2828) > 0.5;\n        }\n        else\n        {\n            _2849 = _2841;\n        }\n        if (_2849)\n        {\n            continue;\n        }\n        float _2864 = clamp(dot(geo_normal, normalize(_2823)) * _2781.z, 0.0, 1.0);\n        if (_2864 <= 0.0)\n        {\n            continue;\n        }\n        float _2884 = (clamp((0.5 - abs(_2828)) * 10.0, 0.0, 1.0) * _2864) * _2781.x;\n        vec2 _2892 = vec2(_2814 + 0.5, 0.5 - _2821);\n        vec2 _2902 = vec2(dot(_2809, _2698), dot(_2816, _2698));\n        vec2 _2912 = vec2(dot(_2809, _2701), dot(_2816, _2701));\n        int param_8 = _2776 + 5;\n        vec4 _2917 = fa_light_texel(param_8);\n        int param_9 = _2776 + 3;\n        vec4 _2922 = fa_light_texel(param_9);\n        int param_10 = _2776 + 4;\n        vec4 _2927 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2917.xyz;\n        bool _2937 = _2922.z > _2922.x;\n        if (_2937)\n        {\n            vec4 param_11 = _2922;\n            vec2 param_12 = _2892;\n            vec2 param_13 = _2726;\n            vec2 param_14 = _2902;\n            vec2 param_15 = _2912;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2736 > 0.5) && (_2736 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2963 = fa_dc_to_linear(param_16);\n                vec4 _17240 = tx;\n                _17240.x = _2963.x;\n                _17240.y = _2963.y;\n                _17240.z = _2963.z;\n                tx = _17240;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2884 * tex_a) * _2917.w, 0.0, 1.0)));\n        if (_2927.z > _2927.x)\n        {\n            vec4 param_17 = _2927;\n            vec2 param_18 = _2892;\n            vec2 param_19 = _2726;\n            vec2 param_20 = _2902;\n            vec2 param_21 = _2912;\n            vec4 _3007 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2736 > 1.5)\n            {\n                vec3 param_22 = _3007.xyz;\n                vec3 _3017 = fa_dc_to_srgb(param_22);\n                _3011 = _3017;\n            }\n            else\n            {\n                _3011 = _3007.xyz;\n            }\n            vec3 _3026 = (_3011 * 2.0) - vec3(1.0);\n            vec2 _3031 = _3026.xy * _2781.y;\n            vec3 _3053 = (normalize(_2809) * _3031.x) + (normalize(_2816) * _3031.y);\n            vec3 _3056 = normalize(normal);\n            normal = normalize(mix(_3056, normalize((_3056 * max(_3026.z, 0.0500000007450580596923828125)) + (_3053 - (_3056 * dot(_3056, _3053)))), vec3(clamp(_2884 * (_2937 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _12275 = ix < org.x;\n    bool _12284;\n    if (!_12275)\n    {\n        _12284 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12284 = _12275;\n    }\n    bool _12292;\n    if (!_12284)\n    {\n        _12292 = iz < org.y;\n    }\n    else\n    {\n        _12292 = _12284;\n    }\n    bool _12301;\n    if (!_12292)\n    {\n        _12301 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12301 = _12292;\n    }\n    if (_12301)\n    {\n        return 0.0;\n    }\n    int _12311 = ((ix & 31) * 32) + (iz & 31);\n    int _12316 = base + (_12311 >> 2);\n    vec4 _12327 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_12316 & 1023, _12316 >> 10), 0);\n    int _12330 = _12311 & 3;\n    float _12334;\n    if (_12330 == 0)\n    {\n        _12334 = _12327.x;\n    }\n    else\n    {\n        float _12342;\n        if (_12330 == 1)\n        {\n            _12342 = _12327.y;\n        }\n        else\n        {\n            float _12350;\n            if (_12330 == 2)\n            {\n                _12350 = _12327.z;\n            }\n            else\n            {\n                _12350 = _12327.w;\n            }\n            _12342 = _12350;\n        }\n        _12334 = _12342;\n    }\n    return float(y < (_12334 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _12380 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _12385 = _12380.xz - vec2(0.5);\n    vec2 _12388 = floor(_12385);\n    vec2 _12392 = _12385 - _12388;\n    int _12396 = int(_12388.x);\n    int _12400 = int(_12388.y);\n    int _12404 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12412 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _12396;\n    int param_1 = _12400;\n    float _12420 = _12380.y;\n    float param_2 = _12420;\n    int param_3 = _12404;\n    ivec2 param_4 = _12412;\n    int _12428 = _12396 + 1;\n    int param_5 = _12428;\n    int param_6 = _12400;\n    float param_7 = _12420;\n    int param_8 = _12404;\n    ivec2 param_9 = _12412;\n    int _12442 = _12400 + 1;\n    int param_10 = _12396;\n    int param_11 = _12442;\n    float param_12 = _12420;\n    int param_13 = _12404;\n    ivec2 param_14 = _12412;\n    int param_15 = _12428;\n    int param_16 = _12442;\n    float param_17 = _12420;\n    int param_18 = _12404;\n    ivec2 param_19 = _12412;\n    float _12472 = _12392.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12472), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12472), _12392.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _12062 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _12072 = _12062 + vec3(dot(_12062, _12062.yzx + vec3(33.3300018310546875)));\n    return fract((_12072.x + _12072.y) * _12072.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _12086 = floor(p);\n    vec2 _12089 = fract(p);\n    vec2 _12097 = (_12089 * _12089) * (vec2(3.0) - (_12089 * 2.0));\n    vec2 _12102 = mod(_12086, vec2(period));\n    vec2 _12109 = mod(_12086 + vec2(1.0), vec2(period));\n    vec2 param = _12102;\n    vec2 param_1 = vec2(_12109.x, _12102.y);\n    float _12121 = _12097.x;\n    vec2 param_2 = vec2(_12102.x, _12109.y);\n    vec2 param_3 = _12109;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12121), mix(fa_hash21(param_2), fa_hash21(param_3), _12121), _12097.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _12164 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12164 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _12172 = xz * 3.0;\n    vec2 _12178 = mod(floor(_12172), vec2(3840.0));\n    vec2 param = _12178 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _12196 = fract(_12172) - vec2(0.5);\n    vec2 param_1 = _12178 + vec2(3.0);\n    vec2 param_2 = _12178 + vec2(29.0);\n    vec2 _12214 = _12196 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _12178 + vec2(17.0);\n    float _12226 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _12229 = length(_12214);\n    float _12234 = _12229 - (_12226 * 0.3499999940395355224609375);\n    return (_12214 / vec2(max(_12229, 9.9999997473787516355514526367188e-05))) * ((sin(_12234 * 70.0) * (((1.0 - _12226) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12234)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_12196.x), abs(_12196.y))))) * _12164);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12488 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12488;\n    float _12492 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12492;\n    float _12496 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12496;\n    if (((_12488 <= 0.0) && (_12492 <= 0.0)) && (_12496 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12514 = 1.0 - fa_shelter(param);\n    float _12516 = wet;\n    float _12517 = _12516 * _12514;\n    wet = _12517;\n    float _12519 = snow;\n    float _12520 = _12519 * _12514;\n    snow = _12520;\n    float _12522 = pud;\n    float _12523 = _12522 * _12514;\n    pud = _12523;\n    if (((_12517 <= 0.0) && (_12520 <= 0.0)) && (_12523 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12538 = s.normal;\n    float _12542 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12538).y);\n    float _12545 = s.metallic;\n    float _12547 = 1.0 - clamp(_12545, 0.0, 1.0);\n    float _12551 = 1.0 - _12542;\n    float _12552 = wet * _12551;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12552) * _12547));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12552);\n    float _12575 = (0.300000011920928955078125 * _12552) * _12547;\n    if (_12575 > s.clearcoat)\n    {\n        s.clearcoat = _12575;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12588;\n    if (pud > 0.0)\n    {\n        _12588 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12588 = 0.0;\n    }\n    if (_12588 > 0.0)\n    {\n        vec2 _12606 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12606 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12606 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12638 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12588) * _12551;\n        if (_12638 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12638));\n            float _12653 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12653 > 0.0)\n            {\n                vec2 param_5 = _12606;\n                float param_6 = _12653;\n                float param_7 = fa_footprint;\n                vec2 _12665 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12665.x, 0.0, _12665.y) * _12638);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12638));\n            s.metallic *= (1.0 - _12638);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12638);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12638);\n            s.clearcoat = max(s.clearcoat, _12638);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12542 * 0.949999988079071044921875));\n    s.metallic *= _12551;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12542);\n    s.clearcoat *= _12551;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _1172;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _1172 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1172 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_1172, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _1200 = fa_dither_noise();\n        bool _1203;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _1203 = _1200 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _1203 = _1200 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_1203)\n        {\n            discard;\n        }\n    }\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _13366 = float(3 << rootLevel);\n    float span = _13366;\n    vec3 _13372 = floor(rel / vec3(_13366));\n    bool _13375 = any(lessThan(_13372, vec3(0.0)));\n    bool _13383;\n    if (!_13375)\n    {\n        _13383 = any(greaterThanEqual(_13372, dims));\n    }\n    else\n    {\n        _13383 = _13375;\n    }\n    if (_13383)\n    {\n        return 0;\n    }\n    int _13403 = int((_13372.x + (dims.x * (_13372.y + (dims.y * _13372.z)))) + 0.5);\n    int param = base + (_13403 / 4);\n    int code = int(fa_light_texel(param)[_13403 & 3]);\n    vec3 org = _13372 * span;\n    int _13421 = rootLevel + 2;\n    for (int k = 0; (k < _13421) && (code > 0); k++)\n    {\n        float _13434 = span;\n        float _13435 = _13434 * 0.5;\n        span = _13435;\n        vec3 _13437 = org;\n        vec3 _13442 = step(_13437 + vec3(_13435), rel);\n        org = _13437 + (_13442 * _13435);\n        int _13460 = int(((_13442.x + (2.0 * _13442.y)) + (4.0 * _13442.z)) + 0.5);\n        int param_1 = (base + code) + (_13460 / 4);\n        code = int(fa_light_texel(param_1)[_13460 & 3]);\n    }\n    int _13477;\n    if (code < 0)\n    {\n        _13477 = -code;\n    }\n    else\n    {\n        _13477 = 0;\n    }\n    return _13477;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6559 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6562 = _6559.x;\n    float _6564 = _6559.z;\n    vec2 e = vec2(_6562, _6564);\n    if (_6559.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6564)) * ((_6562 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6562)) * ((_6564 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13492 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13500 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13508 = fa_light_texel(param_2);\n    float _13512 = max(_13492.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13520 = (fa_world_pos - _13492.xyz) / vec3(_13512);\n    int _13527 = region + int(_13508.x + 0.5);\n    int param_3 = _13527;\n    vec3 param_4 = _13520;\n    vec3 param_5 = _13500.xyz;\n    int param_6 = int(_13500.w + 0.5);\n    int _13541 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13541 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13555 = _13520 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13559 = _13527 + _13541;\n    int param_7 = _13559;\n    vec4 _13561 = fa_light_texel(param_7);\n    bool _13565 = _13561.x < 0.0;\n    int _13568;\n    if (_13565)\n    {\n        _13568 = min(int(_13561.y + 0.5), 8);\n    }\n    else\n    {\n        _13568 = 1;\n    }\n    float _13582 = 0.3257350027561187744140625 * n.y;\n    float _13586 = 0.3257350027561187744140625 * n.z;\n    float _13590 = 0.3257350027561187744140625 * n.x;\n    float _13597 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13604 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13613 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13620 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13633 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13643 = 8 + int(_13508.w);\n    int _13655;\n    float _13811;\n    float _13824;\n    float _13838;\n    for (int i = 0; i < _13568; i++)\n    {\n        if (_13565)\n        {\n            int param_8 = (_13559 + 1) + (i / 4);\n            _13655 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13655 = _13541;\n        }\n        vec4 brick = _13561;\n        if (_13565)\n        {\n            int param_9 = _13527 + _13655;\n            brick = fa_light_texel(param_9);\n        }\n        int _13688 = int(brick.x + 0.5);\n        int _13691 = _13688 & 15;\n        float _13695 = float(1 << _13691);\n        bool _13698 = !_13565;\n        bool _13704;\n        if (_13698)\n        {\n            _13704 = (_13688 & 16) != 0;\n        }\n        else\n        {\n            _13704 = _13698;\n        }\n        bool _13708 = (_13688 & 32) != 0;\n        vec3 spot = _13520;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13565)\n        {\n            vec3 _13717 = spot;\n            vec3 _13726 = clamp(_13717, brick.yzw, brick.yzw + vec3(3.0 * _13695));\n            float _13733 = 1.0 - (length(_13717 - _13726) / _13695);\n            within = _13733;\n            spot = _13726;\n            if (!(_13733 > 0.0))\n            {\n                continue;\n            }\n            float _13743 = 1.0 - within;\n            pull = within / max(_13743 * _13743, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13512 * _13695;\n            info.x = float(_13691);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13770 = (spot - brick.yzw) / vec3(_13695);\n        vec3 _13773 = floor(_13770);\n        vec3 _13774 = clamp(_13773, vec3(0.0), vec3(2.0));\n        vec3 _13779 = clamp(_13770 - _13774, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13643; k++)\n        {\n            float _13797 = float(k & 1);\n            float _13801 = float((k >> 1) & 1);\n            float _13805 = float((k >> 2) & 1);\n            if (_13797 > 0.5)\n            {\n                _13811 = _13779.x;\n            }\n            else\n            {\n                _13811 = 1.0 - _13779.x;\n            }\n            if (_13801 > 0.5)\n            {\n                _13824 = _13779.y;\n            }\n            else\n            {\n                _13824 = 1.0 - _13779.y;\n            }\n            if (_13805 > 0.5)\n            {\n                _13838 = _13779.z;\n            }\n            else\n            {\n                _13838 = 1.0 - _13779.z;\n            }\n            float w = (_13811 * _13824) * _13838;\n            vec3 _13852 = _13774 + vec3(_13797, _13801, _13805);\n            int _13865 = int(((_13852.x + (4.0 * _13852.y)) + (16.0 * _13852.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13527 + _13655) + 1) + (_13865 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13885 = int(blocks[_13865 & 3]);\n            if (_13885 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13885 < 0))\n            {\n                continue;\n            }\n            vec2 _13912 = vec2(float(_13885 % 102) * 10.0, 1024.0 + (float(_13885 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13708)\n            {\n                vec2 param_11 = _13912 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13935 = ((_13555 - (brick.yzw + (_13852 * _13695))) * _13512) - moved;\n            float _13938 = length(_13935);\n            if (_13938 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13947 = _13935 / vec3(_13938);\n                float _13954 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13947, n)) * 0.5);\n                w *= (_13954 * _13954);\n                if (!_13704)\n                {\n                    vec3 param_12 = _13947;\n                    vec2 param_13 = (_13912 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13975 = fa_gi_fetch(param_13);\n                    float _13982 = min(_13938 / _13508.y, 1.0);\n                    float _13985 = _13975.x;\n                    if (_13982 > _13985)\n                    {\n                        float _13998 = max(_13975.y - (_13985 * _13985), 0.0);\n                        float _14003 = _13982 - _13985;\n                        float _14012 = _13998 / max(_13998 + (_14003 * _14003), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14012 * _14012) * _14012);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13912 + vec2(0.5, 10.5);\n            vec4 _14032 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13912 + vec2(1.5, 10.5);\n            vec4 _14037 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13912 + vec2(2.5, 10.5);\n            vec4 _14042 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13912 + vec2(3.5, 10.5);\n            vec4 _14047 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13912 + vec2(4.5, 10.5);\n            vec4 _14052 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13912 + vec2(5.5, 10.5);\n            vec4 _14057 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13912 + vec2(6.5, 10.5);\n            here += ((((((((((_14032.xyz * 0.2820948064327239990234375) + (vec3(_14032.w, _14037.xy) * _13582)) + (vec3(_14037.zw, _14042.x) * _13586)) + (_14042.yzw * _13590)) + (_14047.xyz * _13597)) + (vec3(_14047.w, _14052.xy) * _13604)) + (vec3(_14052.zw, _14057.x) * _13613)) + (_14057.yzw * _13620)) + (fa_gi_fetch(param_20).xyz * _13633)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14148 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14148 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14148 / total));\n        weights += _14148;\n        if (_13698 || (_14148 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13773, vec3(1.0)), 2.0);\n        }\n        if (_13565 && (_14148 > strongest))\n        {\n            strongest = _14148;\n            spacing = _13512 * _13695;\n            info.x = float(_13691);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13508.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _14222 = !moving;\n    bool _14229;\n    if (_14222)\n    {\n        _14229 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14229 = _14222;\n    }\n    if (_14229)\n    {\n        return;\n    }\n    vec4 _14234 = slot;\n    float _14236 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14234;\n    spacing = _14236;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _14245 = left * layer.w;\n    bool _14248 = !(left > 0.001000000047497451305389404296875);\n    bool _14255;\n    if (!_14248)\n    {\n        _14255 = !(_14245 > 0.0);\n    }\n    else\n    {\n        _14255 = _14248;\n    }\n    if (_14255)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14245);\n    left -= _14245;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _14273 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _14278 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _14278) && (i < 8); i++)\n    {\n        int param = _14273;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _14320 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _14320;\n        if (!(_14320.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14278 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7379 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7387 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7390 = int(_7379);\n    int _7393 = int(_7387);\n    float _7403 = _7387 - float(_7393);\n    int _7457 = (_7390 * 9) + _7393;\n    int _7477 = ((_7390 + 1) * 9) + _7393;\n    return mix(mix(_7453[_7457], _7453[_7457 + 1], _7403), mix(_7453[_7477], _7453[_7477 + 1], _7403), _7379 - float(_7390));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _17030 = false;\n    float _17031 = 1.0;\n    float _17032 = 1.0;\n    float _17033 = 1.0;\n    float _17034 = 0.0;\n    float _17035 = 0.0;\n    float _17036 = 0.0;\n    float _17037 = 0.0;\n    float _17039 = 1.0;\n    bool _17040 = false;\n    vec3 _17041 = vec3(0.0);\n    float _17042 = 1.0;\n    float _17043 = 1.0;\n    float _17044 = 1.0;\n    float _17045 = 0.0;\n    float _17046 = 0.0;\n    vec3 _17047 = vec3(1.0, 0.0, 0.0);\n    vec3 _17048 = vec3(0.0, 0.0, 1.0);\n    float _17049 = 1.0;\n    float _17050 = 1.0;\n    bool _17051 = false;\n    float _17052 = 0.0;\n    vec3 _17053 = vec3(1.0, 0.0, 0.0);\n    float _17054 = 0.0;\n    float _17055 = 0.0;\n    vec3 _17056 = vec3(1.0);\n    float _17057 = 0.0;\n    float _7536 = clamp(s.specular, 0.0, 1.0);\n    float _7540 = clamp(s.ior, 1.0, 3.0);\n    bool _7545 = (_7536 != 1.0) || (_7540 != 1.5);\n    bool _7553;\n    if (!_7545)\n    {\n        _7553 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7553 = _7545;\n    }\n    if (_7553)\n    {\n        float _7561 = (_7540 - 1.0) / (_7540 + 1.0);\n        f0 = mix(min(vec3(_7561 * _7561) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7536, s.albedo, vec3(metallic));\n        _17031 = mix(_7536, 1.0, metallic);\n        _17030 = true;\n    }\n    float _7588 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7588 > 0.0)\n    {\n        float _7596 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17034 = _7588;\n        _17035 = _7596;\n        float _7603 = _7596 * _7596;\n        _17036 = _7603;\n        _17037 = _7603 * _7603;\n        float _7615 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17039 = _7615;\n        _17032 = 1.0 - (_7588 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7615, 0.0, 1.0), 5.0))));\n        _17030 = true;\n    }\n    vec3 _7634 = max(s.sheen_color, vec3(0.0));\n    float _7643 = max(_7634.x, max(_7634.y, _7634.z));\n    if (_7643 > 0.0)\n    {\n        float _7651 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17040 = true;\n        _17041 = _7634;\n        _17042 = _7651;\n        _17043 = _7651 * _7651;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7651;\n        float _7668 = fa_sheen_albedo(param, param_1);\n        _17045 = _7668;\n        _17044 = 1.0 - min(_7643 * _7668, 1.0);\n        _17030 = true;\n    }\n    _17033 = _17032 * _17044;\n    float _7687 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7687 != 0.0)\n    {\n        vec3 _7702 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7702;\n        if (dot(_7702, _7702) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7714 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7714.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7714.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7714.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7718 = t;\n        vec3 _7719 = normalize(_7718);\n        t = _7719;\n        vec3 _7744 = normalize((_7719 * cos(s.anisotropy_rotation)) + ((cross(n, _7719) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17047 = _7744;\n        _17048 = cross(n, _7744);\n        float _7754 = roughness * roughness;\n        float _7760 = mix(_7754, 1.0, _7687 * _7687);\n        bool _7762 = _7687 > 0.0;\n        _17049 = _7762 ? _7760 : _7754;\n        _17050 = _7762 ? _7754 : _7760;\n        _17046 = _7687;\n        _17030 = true;\n    }\n    float _7779 = clamp(s.hair, 0.0, 1.0);\n    if (_7779 > 0.0)\n    {\n        vec3 _7794 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7794;\n        if (dot(_7794, _7794) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7805 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7805.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7805.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7805.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7809 = t_1;\n        vec3 _7810 = normalize(_7809);\n        t_1 = _7810;\n        vec3 _7819 = cross(n, _7810) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17053 = normalize((t_1 * s.hair_flow.x) + (_7819 * s.hair_flow.y));\n        }\n        else\n        {\n            _17053 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7819 * sin(s.anisotropy_rotation)));\n        }\n        _17051 = true;\n        _17052 = _7779;\n        _17054 = clamp(s.hair_shift, -1.0, 1.0);\n        _17055 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17056 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _17057 = clamp(s.hair_wrap, 0.0, 1.0) * _7779;\n        _17030 = true;\n    }\n    return FaLayers(_17030, _17031, _17032, _17033, _17034, _17035, _17036, _17037, i.world_normal, _17039, _17040, _17041, _17042, _17043, _17044, _17045, _17046, _17047, _17048, _17049, _17050, _17051, _17052, _17053, _17054, _17055, _17056, _17057);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6539 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6539;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _7191 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _7196 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_7191 > 0.0005000000237487256526947021484375)\n    {\n        if (_7196)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7191;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _7191;\n        }\n    }\n    bool _7246 = fa_mesh_fs_params[42].w > 0.0;\n    if (_7246)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _7277 = fa_mesh_fs_params[47].w > 0.0;\n    if (_7277)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_7196 || _7246) || _7277)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12753 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12758 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12763 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12768 = fa_light_texel(param_3);\n    bool _12771 = _12768.z < 0.5;\n    bool _12779;\n    if (!_12771)\n    {\n        _12779 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12779 = _12771;\n    }\n    if (_12779)\n    {\n        return vec3(0.0);\n    }\n    float _12786 = max(_12753.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12789 = _12758.xyz;\n    vec3 _12793 = _12753.xyz;\n    vec3 _12797 = (fa_world_pos - _12793) / vec3(_12786);\n    vec3 _12806 = min(_12797 + vec3(0.5), (_12789 - vec3(0.5)) - _12797);\n    float _12815 = min(_12806.x, min(_12806.y, _12806.z));\n    if (!(_12815 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12830 = _12789 - vec3(1.0);\n    vec3 _12831 = clamp(_12797, vec3(0.0), _12830);\n    vec3 _12839 = min(floor(_12831), max(_12789 - vec3(2.0), vec3(0.0)));\n    vec3 _12843 = _12831 - _12839;\n    vec3 _12854 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12786));\n    int _12859 = int(_12763.y + 0.5);\n    float _12864 = 0.3257350027561187744140625 * n.y;\n    float _12868 = 0.3257350027561187744140625 * n.z;\n    float _12872 = 0.3257350027561187744140625 * n.x;\n    float _12879 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12886 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12895 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12902 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12915 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12922 = 8 + int(_12768.w);\n    float _12949;\n    float _12962;\n    float _12976;\n    for (int k = 0; k < _12922; k++)\n    {\n        float _12935 = float(k & 1);\n        float _12939 = float((k >> 1) & 1);\n        float _12943 = float((k >> 2) & 1);\n        if (_12935 > 0.5)\n        {\n            _12949 = _12843.x;\n        }\n        else\n        {\n            _12949 = 1.0 - _12843.x;\n        }\n        if (_12939 > 0.5)\n        {\n            _12962 = _12843.y;\n        }\n        else\n        {\n            _12962 = 1.0 - _12843.y;\n        }\n        if (_12943 > 0.5)\n        {\n            _12976 = _12843.z;\n        }\n        else\n        {\n            _12976 = 1.0 - _12843.z;\n        }\n        float _12986 = (_12949 * _12962) * _12976;\n        if (!(_12986 > 0.0))\n        {\n            continue;\n        }\n        vec3 _12999 = min(_12839 + vec3(_12935, _12939, _12943), _12830);\n        int _13019 = int(((_12763.x + _12999.x) + (_12758.x * (_12999.y + (_12758.y * _12999.z)))) + 0.5);\n        vec2 _13033 = vec2(float(_13019 % _12859) * 10.0, 1024.0 + (float(_13019 / _12859) * 11.0));\n        vec2 param_4 = _13033 + vec2(9.5, 10.5);\n        vec4 _13041 = fa_gi_fetch(param_4);\n        bool _13044 = _13041.y < 0.5;\n        bool _13053;\n        if (!_13044)\n        {\n            _13053 = _13041.x > _12768.y;\n        }\n        else\n        {\n            _13053 = _13044;\n        }\n        if (_13053)\n        {\n            continue;\n        }\n        vec3 _13065 = _12854 - (_12793 + (_12999 * _12786));\n        float _13068 = length(_13065);\n        vec3 _13074 = _13065 / vec3(max(_13068, 9.9999997473787516355514526367188e-05));\n        float _13084 = max(9.9999997473787516355514526367188e-05, (dot(-_13074, n) + 1.0) * 0.5);\n        float w = _12986 * (_13084 * _13084);\n        vec3 param_5 = _13074;\n        vec2 param_6 = (_13033 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _13103 = fa_gi_fetch(param_6);\n        float _13110 = _13068 / max(_12763.z, 9.9999997473787516355514526367188e-05);\n        float _13113 = _13103.x;\n        if (_13110 > _13113)\n        {\n            float _13126 = max(_13103.y - (_13113 * _13113), 0.0);\n            float _13131 = _13110 - _13113;\n            float _13140 = _13126 / max(_13126 + (_13131 * _13131), 9.9999999600419720025001879548654e-13);\n            w *= ((_13140 * _13140) * _13140);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _13033 + vec2(0.5, 10.5);\n        vec2 param_8 = _13033 + vec2(1.5, 10.5);\n        vec2 param_9 = _13033 + vec2(2.5, 10.5);\n        vec2 param_10 = _13033 + vec2(3.5, 10.5);\n        vec2 param_11 = _13033 + vec2(4.5, 10.5);\n        vec2 param_12 = _13033 + vec2(5.5, 10.5);\n        vec2 param_13 = _13033 + vec2(6.5, 10.5);\n        vec2 param_14 = _13033 + vec2(7.5, 10.5);\n        vec2 param_15 = _13033 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12864)) + (fa_gi_fetch(param_9).xyz * _12868)) + (fa_gi_fetch(param_10).xyz * _12872)) + (fa_gi_fetch(param_11).xyz * _12879)) + (fa_gi_fetch(param_12).xyz * _12886)) + (fa_gi_fetch(param_13).xyz * _12895)) + (fa_gi_fetch(param_14).xyz * _12902)) + (fa_gi_fetch(param_15).xyz * _12915)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12815 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13263;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _13263 = _12768.x;\n    }\n    else\n    {\n        _13263 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12763.w * _13263);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _13283 = fa_mesh_fs_params[71].x > 0.0;\n    bool _13291;\n    if (_13283)\n    {\n        _13291 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _13291 = _13283;\n    }\n    vec4 _13292;\n    if (_13291)\n    {\n        _13292 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _13292 = fa_mesh_fs_params[0];\n    }\n    vec3 _13304 = normalize(_13292.xyz - fa_world_pos);\n    int _13309 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _13314 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13314) && (k < 8); k++)\n    {\n        int param = _13309 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _13304;\n        vec3 _13339 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13344 = param_3 * left;\n        acc += (_13339 * _13344);\n        left -= _13344;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14657 = 1.0 - fa_pv_cover;\n    float left = _14657;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14657 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14672 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14672;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14713 = vec4(fa_world_pos, 1.0);\n        vec2 _14732 = vec2(dot(fa_mesh_fs_params[26], _14713), dot(fa_mesh_fs_params[27], _14713)) / vec2(max(dot(fa_mesh_fs_params[28], _14713), 9.9999997473787516355514526367188e-05));\n        float _14741;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14741 = (_14732.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14741 = 0.5 - (_14732.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14732.x * 0.5) + 0.5, _14741) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9365;\n    if (fa_lm.z > 0.5)\n    {\n        _9365 = 0.0;\n    }\n    else\n    {\n        _9365 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9381 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_9365 >= 1.0) && (!_9381))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9396 = fa_light_texel(param_1);\n    bool _9411;\n    if (_9381)\n    {\n        _9411 = (int(_9396.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9411 = _9381;\n    }\n    if (_9411)\n    {\n        return 0.0;\n    }\n    bool _9416 = _9365 < 1.0;\n    bool _9422;\n    if (_9416)\n    {\n        _9422 = _9396.w > 0.5;\n    }\n    else\n    {\n        _9422 = _9416;\n    }\n    return _9422 ? _9365 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9684 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9690;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9690 = normalize(_9684);\n    }\n    else\n    {\n        _9690 = normalize(_9684 - world_pos);\n    }\n    vec3 _9705;\n    if (dot(gn, _9690) < 0.0)\n    {\n        _9705 = -gn;\n    }\n    else\n    {\n        _9705 = gn;\n    }\n    return _9705;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1453 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1466 = abs(_1453 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1472 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1472 * 4096.0), _1472);\n    vec2 param_1 = fract(_1453);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1466.x, _1466.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1607 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1620 = (c - (ru * hx)) - p;\n        vec3 _1626 = ru * (2.0 * hx);\n        float _1632 = max(dot(_1626, _1626), 9.9999999392252902907785028219223e-09);\n        float _1636 = dot(_1620, _1626);\n        float t = clamp((-_1636) / _1632, 0.0, 1.0);\n        if (_1607)\n        {\n            float _1651 = dot(r, _1626);\n            float _1657 = _1632 - (_1651 * _1651);\n            if (abs(_1657) > (9.9999997473787516355514526367188e-06 * _1632))\n            {\n                t = clamp(((dot(r, _1620) * _1651) - _1636) / _1657, 0.0, 1.0);\n            }\n        }\n        return (p + _1620) + (_1626 * t);\n    }\n    vec3 q = p;\n    float _1689 = dot(r, axis);\n    bool _1696;\n    if (_1607)\n    {\n        _1696 = abs(_1689) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1696 = _1607;\n    }\n    if (_1696)\n    {\n        float _1706 = dot(c - p, axis) / _1689;\n        if (_1706 > 0.0)\n        {\n            q = p + (r * _1706);\n        }\n    }\n    vec3 _1719 = q - c;\n    vec2 xy = vec2(dot(_1719, ru), dot(_1719, uu));\n    if (shape > 0.5)\n    {\n        float _1734 = length(xy);\n        if (_1734 > hx)\n        {\n            xy *= (hx / _1734);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _1220 = abs(d);\n    float _1222 = _1220.x;\n    float _1224 = _1220.y;\n    bool _1225 = _1222 >= _1224;\n    bool _1233;\n    if (_1225)\n    {\n        _1233 = _1222 >= _1220.z;\n    }\n    else\n    {\n        _1233 = _1225;\n    }\n    int _1234;\n    if (_1233)\n    {\n        _1234 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1247;\n        if (_1224 >= _1220.z)\n        {\n            _1247 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1247 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1234 = _1247;\n    }\n    return _1234;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1527 = dot(d, right);\n    float _1531 = dot(d, up);\n    float _1542;\n    if (((_1527 * _1527) + (_1531 * _1531)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1542 = atan(_1531, _1527) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1542 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1542 - floor(_1542)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1772 = fa_light_base(param);\n    bool _1776 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1772;\n    vec4 _1780 = fa_light_texel(param_1);\n    int param_2 = _1772 + 1;\n    vec4 _1785 = fa_light_texel(param_2);\n    float _1788 = _1785.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1798 = _1776 && (_1788 > 2.5);\n    fa_light_is_area = _1798;\n    bool _1800 = _1788 < 0.5;\n    vec3 l;\n    if (_1800)\n    {\n        l = normalize(_1780.xyz);\n        if (_1776)\n        {\n            int param_3 = _1772 + 6;\n            vec4 _1814 = fa_light_texel(param_3);\n            float _1816 = _1814.z;\n            if (_1816 > 0.5)\n            {\n                int param_4 = _1772 + 4;\n                vec4 _1824 = fa_light_texel(param_4);\n                int param_5 = _1772 + 5;\n                vec4 _1829 = fa_light_texel(param_5);\n                bool _1850 = _1816 < 1.5;\n                bool _1857;\n                if (!_1850)\n                {\n                    _1857 = _1816 > 2.5;\n                }\n                else\n                {\n                    _1857 = _1850;\n                }\n                if (_1857)\n                {\n                    vec2 param_6 = _1814.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1824.xyz) * _1824.w, (-dot(world_pos, _1829.xyz)) * _1829.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1816 > 1.5)\n                {\n                    int param_8 = _1772 + 7;\n                    int param_9 = _1772 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1814.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1897 = _1780.xyz;\n        vec3 _1899 = _1897 - world_pos;\n        vec3 to_light = _1899;\n        float _1902 = length(_1899);\n        float reach = _1902;\n        bool front = true;\n        if (_1798)\n        {\n            int param_14 = _1772 + 7;\n            reach = max(_1902 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1772 + 4;\n            vec4 _1925 = fa_light_texel(param_15);\n            int param_16 = _1772 + 5;\n            vec4 _1930 = fa_light_texel(param_16);\n            int param_17 = _1772 + 6;\n            vec4 _1935 = fa_light_texel(param_17);\n            float _1936 = _1935.w;\n            int param_18 = _1772 + 2;\n            vec3 _1943 = normalize(fa_light_texel(param_18).xyz);\n            bool _1945 = _1936 > 1.5;\n            bool _1953;\n            if (!_1945)\n            {\n                _1953 = dot(_1943, to_light) < 0.0;\n            }\n            else\n            {\n                _1953 = _1945;\n            }\n            front = _1953;\n            vec3 r = vec3(0.0);\n            bool _1958 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1966;\n            if (_1958)\n            {\n                _1966 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1966 = _1958;\n            }\n            vec4 _1967;\n            if (_1966)\n            {\n                _1967 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1967 = fa_mesh_fs_params[0];\n            }\n            vec3 _1980 = _1967.xyz - world_pos;\n            bool _1984 = dot(n, n) > 0.5;\n            bool _1992;\n            if (_1984)\n            {\n                _1992 = dot(_1980, _1980) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1992 = _1984;\n            }\n            if (_1992)\n            {\n                r = reflect(-normalize(_1980), normalize(n));\n            }\n            vec3 param_19 = _1897;\n            vec3 param_20 = _1943;\n            vec3 param_21 = _1925.xyz;\n            vec3 param_22 = _1930.xyz;\n            float param_23 = _1925.w;\n            float param_24 = _1930.w;\n            float param_25 = _1936;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _2028 = length(to_light);\n        dist = _2028;\n        l = to_light / vec3(max(_2028, 9.9999997473787516355514526367188e-05));\n        float _2042 = reach / max(_1780.w, 0.001000000047497451305389404296875);\n        float _2048 = clamp(1.0 - (_2042 * _2042), 0.0, 1.0);\n        float _2050;\n        if (front)\n        {\n            _2050 = _2048 * _2048;\n        }\n        else\n        {\n            _2050 = 0.0;\n        }\n        atten = _2050;\n        bool _2061 = _1788 < 2.5;\n        if ((_1788 > 1.5) && _2061)\n        {\n            int param_28 = _1772 + 2;\n            vec4 _2069 = fa_light_texel(param_28);\n            float _2079 = _2069.w;\n            int param_29 = _1772 + 3;\n            vec4 _2084 = fa_light_texel(param_29);\n            float _2085 = _2084.x;\n            float cos_inner = _2085;\n            if (_2085 > 1.5)\n            {\n                cos_inner = mix(_2079, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2079, cos_inner, dot(-l, normalize(_2069.xyz)));\n        }\n        if (_1776 && (_1788 < 1.5))\n        {\n            int param_30 = _1772 + 6;\n            vec4 _2109 = fa_light_texel(param_30);\n            if (_2109.z > 0.5)\n            {\n                vec3 _2117 = -to_light;\n                int param_31 = _1772 + 4;\n                int param_32 = _1772 + 5;\n                vec3 _2131 = fa_light_texel(param_31).xyz;\n                vec3 _2135 = fa_light_texel(param_32).xyz;\n                vec3 _2144 = vec3(dot(_2117, _2131), dot(_2117, _2135), dot(_2117, cross(_2131, _2135)));\n                vec3 param_33 = _2144;\n                int _2148 = fa_cube_face(param_33);\n                int param_34 = _2148;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _2175 = vec2(dot(_2144, cross(param_35, param_36)), dot(_2144, param_36)) / vec2(max(dot(_2144, param_35), 9.9999997473787516355514526367188e-05));\n                int _2179 = _2148 / 3;\n                vec2 param_37 = _2109.xy + (vec2(float(_2148 - (_2179 * 3)), float(_2179)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _2175.x), 0.5 - (0.5 * _2175.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1772 + 7;\n            vec4 _2209 = fa_light_texel(param_39);\n            if (_2209.z > 0.5)\n            {\n                int param_40 = _1772 + 2;\n                int param_41 = _1772 + 4;\n                int param_42 = _1772 + 5;\n                vec2 param_43 = _2209.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1776 && _2061)\n            {\n                int param_48 = _1772 + 6;\n                vec4 _2256 = fa_light_texel(param_48);\n                int param_49 = _1772 + 7;\n                vec4 _2261 = fa_light_texel(param_49);\n                bool _2264 = _2256.z > 0.5;\n                bool _2271;\n                if (!_2264)\n                {\n                    _2271 = _2261.z > 0.5;\n                }\n                else\n                {\n                    _2271 = _2264;\n                }\n                if (_2271)\n                {\n                    int param_50 = _1772 + 2;\n                    vec4 _2278 = fa_light_texel(param_50);\n                    vec3 _2282 = normalize(_2278.xyz);\n                    int param_51 = _1772 + 4;\n                    vec4 _2287 = fa_light_texel(param_51);\n                    int param_52 = _1772 + 5;\n                    vec4 _2292 = fa_light_texel(param_52);\n                    if (_2264)\n                    {\n                        vec3 _2300 = -to_light;\n                        float _2307 = _2278.w;\n                        float _2323 = 0.5 / max(dot(_2300, _2282) * (sqrt(max(1.0 - (_2307 * _2307), 0.0)) / max(_2307, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _2256.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_2300, _2287.xyz) * _2323), 0.5 - (dot(_2300, _2292.xyz) * _2323));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2261.z > 0.5)\n                    {\n                        vec2 param_55 = _2261.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _2282;\n                        vec3 param_58 = _2287.xyz;\n                        vec3 param_59 = _2292.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _17018 = _1785.xyz * atten;\n    if (_1776)\n    {\n        _17018 *= fa_light_tint;\n    }\n    int _2392;\n    if (_1800)\n    {\n        _2392 = 0;\n    }\n    else\n    {\n        _2392 = ((_1788 > 1.5) && (_1788 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _17018, atten, 1.0, dist, _2392);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3131;\n    if (i == 0)\n    {\n        _3131 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _3149;\n        if (i == 1)\n        {\n            _3149 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _3157;\n            if (i == 2)\n            {\n                _3157 = fa_shadows[24].z;\n            }\n            else\n            {\n                _3157 = fa_shadows[24].w;\n            }\n            _3149 = _3157;\n        }\n        _3131 = _3149;\n    }\n    return _3131;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3599 = fa_vsm_texel(param);\n    int _3602 = entry & 3;\n    float _3605;\n    if (_3602 == 0)\n    {\n        _3605 = _3599.x;\n    }\n    else\n    {\n        float _3613;\n        if (_3602 == 1)\n        {\n            _3613 = _3599.y;\n        }\n        else\n        {\n            float _3621;\n            if (_3602 == 2)\n            {\n                _3621 = _3599.z;\n            }\n            else\n            {\n                _3621 = _3599.w;\n            }\n            _3613 = _3621;\n        }\n        _3605 = _3613;\n    }\n    return _3605;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3648 = 0.125 * exp2(float(level));\n    float _3654 = exp2(float(got - level));\n    float _3677 = _3648 * _3654;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3648)) + vec2(0.5))) / vec2(_3654)) * _3677), _3677, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3696 = 0.125 * exp2(float(level));\n    vec2 _3705 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3696));\n    float _3707 = _3705.x;\n    bool _3708 = _3707 < 0.0;\n    bool _3715;\n    if (!_3708)\n    {\n        _3715 = _3705.y < 0.0;\n    }\n    else\n    {\n        _3715 = _3708;\n    }\n    bool _3722;\n    if (!_3715)\n    {\n        _3722 = _3707 >= 64.0;\n    }\n    else\n    {\n        _3722 = _3715;\n    }\n    bool _3729;\n    if (!_3722)\n    {\n        _3729 = _3705.y >= 64.0;\n    }\n    else\n    {\n        _3729 = _3722;\n    }\n    if (_3729)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3745 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3705)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3745.y * 64) + _3745.x;\n    float _3757 = fa_vsm_entry(param, param_1);\n    if (_3757 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3769 = (int(_3757 + 0.5) >> 14) & 15;\n    if (_3769 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3769;\n        vec2 param_4 = _3705;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3757);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3705 * _3696), _3696, _3757);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3806 = int(found.w + 0.5);\n    int _3814 = (_3806 & 16383) - 1;\n    int _3820 = int(fa_shadows[44].w + 0.5);\n    float _3824 = found.z * 0.0078125;\n    float _3829;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3829 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3829 = found.z * 0.01171875;\n    }\n    float _3842 = _3829 * b.z;\n    int _3868 = _3814 / _3820;\n    vec2 _3879 = vec2(float(_3814 - (_3868 * _3820)), float(_3868)) * 136.0;\n    uv = ((_3879 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3842)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3879 + vec2(0.5)) / fa_shadows[46].xy, (_3879 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3913 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3918;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3918 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3918 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3842)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3918 * (1.0 + (0.5 * b.w))) / _3913), _3824, _3913, ((_3824 * min(b.w, 3.0)) * 0.5) / _3913);\n    fa_vsm_fresh = float(_3806 >> 18);\n    return (_3806 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3446 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3451 = clamp(dot(n, l), 0.0, 1.0);\n    float _3457 = sqrt(1.0 - (_3451 * _3451));\n    float _3465 = min(_3457 / max(_3451, 0.20000000298023223876953125), 4.0);\n    float _3470;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3470 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3470 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3495 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3470 * _3457)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3495.xy;\n    z = vec4(0.0);\n    float _3503 = _3495.x;\n    bool _3506 = _3503 < rect.x;\n    bool _3515;\n    if (!_3506)\n    {\n        _3515 = _3503 > rect.z;\n    }\n    else\n    {\n        _3515 = _3506;\n    }\n    bool _3524;\n    if (!_3515)\n    {\n        _3524 = _3495.y < rect.y;\n    }\n    else\n    {\n        _3524 = _3515;\n    }\n    bool _3533;\n    if (!_3524)\n    {\n        _3533 = _3495.y > rect.w;\n    }\n    else\n    {\n        _3533 = _3524;\n    }\n    bool _3540;\n    if (!_3533)\n    {\n        _3540 = _3495.z > 1.0;\n    }\n    else\n    {\n        _3540 = _3533;\n    }\n    if (_3540)\n    {\n        return false;\n    }\n    float _3549;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3549 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3549 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3495.z - ((_3549 * (1.0 + (0.5 * _3465))) / _3446), fa_shadows[ci * 1 + 20].x, _3446, ((fa_shadows[ci * 1 + 20].x * min(_3465, 3.0)) * 0.5) / _3446);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _3190 = fa_shadow_depth(param, param_1);\n    float _3194;\n    if (conv.x < 0.5)\n    {\n        _3194 = _3190;\n    }\n    else\n    {\n        _3194 = (conv.y * conv.z) / (conv.z - (_3190 * (conv.z - conv.y)));\n    }\n    return _3194;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3095;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _3095 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _3095 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_3095, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3240 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _3246 = vec2(cos(_3240), sin(_3240));\n    vec2 dir = _3246;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3255;\n        if (k < 0.0)\n        {\n            _3255 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3255 = k;\n        }\n        float _3277 = clamp((_3255 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3295 = sqrt((float(i) + 0.5) * 0.0625) * _3277;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _3295));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _3309 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3309 < (zr - (_3295 * plane)))\n            {\n                sum += _3309;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3337 = sum / cnt;\n        float _3347;\n        if (k < 0.0)\n        {\n            _3347 = (-k) / max(_3337, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3347 = k;\n        }\n        fa_shadow_want = ((max(zr - _3337, 0.0) * unit) * _3347) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3246;\n    }\n    float lit = 0.0;\n    int _3381 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3381; i_1++)\n    {\n        float _3400 = sqrt((float(i_1) + 0.5) / float(_3381)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3400));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3400 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3381);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4901 = int(fa_shadows[25].x + 0.5);\n    if (_4901 < 1)\n    {\n        return 1.0;\n    }\n    bool _4910 = fa_shadows[29].y > 0.5;\n    float _4920 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4923;\n    if (_4910)\n    {\n        _4923 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4901 - 1;\n        _4923 = fa_shadow_split_at(param);\n    }\n    if (_4920 > _4923)\n    {\n        return 1.0;\n    }\n    int _4945 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4910)\n    {\n        int _4962 = int(fa_shadows[45].w + 0.5);\n        float _4977 = log2(max(((fa_shadows[45].x * _4920) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4982 = clamp(int(floor(_4977)), 0, _4962);\n        own = _4982;\n        if (((fa_shadows[25].y > 0.0) && (_4977 > 0.0)) && (_4982 < _4962))\n        {\n            t = clamp((fract(_4977) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _5007 = (_4945 == 2) && (own < _4962);\n        wide = _5007;\n        int _5009;\n        if (_5007)\n        {\n            _5009 = min((own + 2), _4962);\n        }\n        else\n        {\n            _5009 = own;\n        }\n        m = _5009;\n        end = _4962 + 1;\n        tries = _4962 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _5025 = _4901 > 1;\n        bool _5032;\n        if (_5025)\n        {\n            _5032 = _4920 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5032 = _5025;\n        }\n        if (_5032)\n        {\n            m = 1;\n        }\n        bool _5036 = _4901 > 2;\n        bool _5043;\n        if (_5036)\n        {\n            _5043 = _4920 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5043 = _5036;\n        }\n        if (_5043)\n        {\n            m = 2;\n        }\n        bool _5047 = _4901 > 3;\n        bool _5054;\n        if (_5047)\n        {\n            _5054 = _4920 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5054 = _5047;\n        }\n        if (_5054)\n        {\n            m = 3;\n        }\n        int _5058 = min(_4901, 4);\n        end = _5058;\n        tries = _5058;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4910)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _5094 = clamp(dot(n, l), 0.0, 1.0);\n        float _5100 = sqrt(1.0 - (_5094 * _5094));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _5100, min(_5100 / max(_5094, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _5193;\n    int _5264;\n    float _5292;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4910)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _5147 = fa_vsm_page_at(param_1, param_2);\n            float _5149 = _5147.w;\n            bool _5150 = _5149 >= 0.0;\n            has = _5150;\n            none = (_5149 > (-1.5)) && (!_5150);\n            if (_5150)\n            {\n                vec4 param_3 = _5147;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _5170 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5170;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _5186 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5186;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5193 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5193 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4945;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _5193;\n            float _5235 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5235;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5264 = end;\n            }\n            else\n            {\n                _5264 = m + 1;\n            }\n            m = _5264;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4910)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5292 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5292 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _5311 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _5292, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4920 - (fa_shadow_split_at(param_29) - _5311)) / _5311, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4910)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4910)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5360 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4920 - (fa_shadows[24].x - _5360)) / _5360, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5381;\n        if ((found + 1) < _4901)\n        {\n            _5381 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5381 = 1.0;\n        }\n        s = mix(s, _5381, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5555 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5561;\n    if (_5555)\n    {\n        _5561 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5561 = _5555;\n    }\n    if (_5561)\n    {\n        float _5575 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5583 = vec4(fa_world_pos, 1.0);\n        float _5589 = dot(fa_mesh_fs_params[28], _5583);\n        if (_5589 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5608 = vec2(dot(fa_mesh_fs_params[26], _5583), dot(fa_mesh_fs_params[27], _5583)) / vec2(_5589);\n            float _5613 = (_5608.x * 0.5) + 0.5;\n            float _5617;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5617 = (_5608.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5617 = 0.5 - (_5608.y * 0.5);\n            }\n            bool _5633 = _5613 >= 0.0;\n            bool _5639;\n            if (_5633)\n            {\n                _5639 = _5613 < 1.0;\n            }\n            else\n            {\n                _5639 = _5633;\n            }\n            bool _5645;\n            if (_5639)\n            {\n                _5645 = _5617 >= 0.0;\n            }\n            else\n            {\n                _5645 = _5639;\n            }\n            bool _5651;\n            if (_5645)\n            {\n                _5651 = _5617 < 1.0;\n            }\n            else\n            {\n                _5651 = _5645;\n            }\n            if (_5651)\n            {\n                vec4 _5674 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_5613, _5617) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n                bool _5677 = _5674.w > 0.5;\n                bool _5693;\n                if (_5677)\n                {\n                    _5693 = abs(_5575 - _5674.x) <= (((0.00200000009499490261077880859375 * _5575) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5693 = _5677;\n                }\n                if (_5693)\n                {\n                    rt_hit = true;\n                    rt_vis = _5674.y;\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5702 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5702)\n    {\n        vec3 param = fa_world_pos;\n        vec3 param_1 = n;\n        vec3 param_2 = l;\n        float _5715 = fa_shadow_sun(param, param_1, param_2);\n        sun = _5715;\n    }\n    if (rt_hit)\n    {\n        float _5720;\n        if (_5702)\n        {\n            _5720 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5720 = rt_vis;\n        }\n        return _5720;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5738 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5745 = texelFetch(fa_screen_tex_fa_shadow_smp, _5738, 0);\n    bool _5748 = _5745.w > 0.5;\n    bool _5758;\n    if (_5748)\n    {\n        _5758 = abs(d - _5745.x) <= tol;\n    }\n    else\n    {\n        _5758 = _5748;\n    }\n    if (_5758)\n    {\n        best = min(best, mod(floor(_5745.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5738;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3976 = int(face.y + 0.5);\n    int _3987 = 32 >> _3976;\n    int _3990 = 32 >> ((want < _3976) ? _3976 : want);\n    int n = _3990;\n    vec2 _4002 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _4014 = ivec2(clamp(floor(_4002 * float(_3990)), vec2(0.0), vec2(float(_3990 - 1))));\n    ivec2 page = _4014;\n    int _4032 = (((((_3987 * _3987) - (_3990 * _3990)) * 4) / 3) + (_4014.y * _3990)) + _4014.x;\n    int param = int(face.x + 0.5) + (_4032 >> 2);\n    vec4 _4042 = fa_light_texel(param);\n    int _4045 = _4032 & 3;\n    float _4049;\n    if (_4045 == 0)\n    {\n        _4049 = _4042.x;\n    }\n    else\n    {\n        float _4057;\n        if (_4045 == 1)\n        {\n            _4057 = _4042.y;\n        }\n        else\n        {\n            float _4065;\n            if (_4045 == 2)\n            {\n                _4065 = _4042.z;\n            }\n            else\n            {\n                _4065 = _4042.w;\n            }\n            _4057 = _4065;\n        }\n        _4049 = _4057;\n    }\n    if (_4049 < 0.5)\n    {\n        return -1;\n    }\n    int _4084 = int(_4049 + 0.5);\n    int _4088 = (_4084 >> 14) & 15;\n    int _4090 = 32 >> _4088;\n    n = _4090;\n    float _4093 = float(_4090);\n    page = ivec2(clamp(floor(_4002 * _4093), vec2(0.0), vec2(float(_4090 - 1))));\n    int _4105 = (_4084 & 16383) - 1;\n    int _4110 = int(fa_shadows[44].w + 0.5);\n    float _4121 = ((2.0 * face.z) * q.z) / (_4093 * 128.0);\n    float _4126;\n    if (biases.y > 0.0)\n    {\n        _4126 = biases.y;\n    }\n    else\n    {\n        _4126 = 1.5 * _4121;\n    }\n    vec3 _4140 = q + (dq * _4126);\n    float _4148 = _4140.z;\n    int _4168 = _4105 / _4110;\n    vec2 _4178 = vec2(float(_4105 - (_4168 * _4110)), float(_4168)) * 136.0;\n    uv = ((_4178 + vec2(4.0)) + clamp(((((_4140.xy / vec2((2.0 * face.z) * max(_4148, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_4178 + vec2(0.5)) / fa_shadows[46].xy, (_4178 + vec2(135.5)) / fa_shadows[46].xy);\n    float _4208;\n    if (biases.x > 0.0)\n    {\n        _4208 = biases.x;\n    }\n    else\n    {\n        _4208 = 1.5 * _4121;\n    }\n    z = vec4(_4148 - (_4208 * (1.0 + (0.5 * biases.z))), _4121, (_4121 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4084 >> 18);\n    return _4088;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _4242 = fa_mesh_fs_params[5].z < 0.5;\n    bool _4249;\n    if (!_4242)\n    {\n        _4249 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4249 = _4242;\n    }\n    if (_4249)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4262 = fa_light_texel(param);\n    float _4263 = _4262.x;\n    if (_4263 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4272 = int(_4263 + 0.5);\n    int param_1 = _4272;\n    vec4 _4276 = fa_light_texel(param_1);\n    int param_2 = _4272 + 1;\n    vec4 _4281 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _4284 = _4276.y;\n    if (_4284 > 0.0)\n    {\n        float _4301 = 1.0 - smoothstep(0.75 * _4284, _4284, length(world - fa_shadows[27].xyz));\n        fade = _4301;\n        if (_4301 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4309 = _4276.x;\n    bool _4310 = _4309 > 2.5;\n    int face = 0;\n    bool _4314 = _4309 > 3.5;\n    bool _4326;\n    if (!_4314)\n    {\n        bool _4319 = !_4310;\n        bool _4325;\n        if (_4319)\n        {\n            _4325 = _4309 > 1.5;\n        }\n        else\n        {\n            _4325 = _4319;\n        }\n        _4326 = _4325;\n    }\n    else\n    {\n        _4326 = _4314;\n    }\n    if (_4326)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4340 = clamp(dot(n, l), 0.0, 1.0);\n    float _4346 = sqrt(1.0 - (_4340 * _4340));\n    int _4351 = int(_4276.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4310)\n    {\n        int param_4 = _4272 + 2;\n        vec4 _4370 = fa_light_texel(param_4);\n        int param_5 = (_4272 + 3) + face;\n        vec4 _4377 = fa_light_texel(param_5);\n        if (_4377.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4388 = world - lpos;\n        vec3 axis;\n        if (_4314)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4388;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4346;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4272 + 4;\n            vec3 _4418 = fa_light_texel(param_12).xyz;\n            int param_13 = _4272 + 5;\n            vec3 _4424 = fa_light_texel(param_13).xyz;\n            int param_14 = _4272 + 6;\n            vec3 _4430 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4388, _4418), dot(_4388, _4424), dot(_4388, _4430));\n            vec3 _4450 = vec3(dot(n, _4418), dot(n, _4424), dot(n, _4430));\n            axis = _4450;\n            dq = _4450 * _4346;\n        }\n        planes = _4370.xy;\n        bool _4460 = q.z < _4370.x;\n        bool _4469;\n        if (!_4460)\n        {\n            _4469 = q.z > planes.y;\n        }\n        else\n        {\n            _4469 = _4460;\n        }\n        bool _4482;\n        if (!_4469)\n        {\n            _4482 = abs(q.x) > (_4370.w * q.z);\n        }\n        else\n        {\n            _4482 = _4469;\n        }\n        bool _4495;\n        if (!_4482)\n        {\n            _4495 = abs(q.y) > (_4370.w * q.z);\n        }\n        else\n        {\n            _4495 = _4482;\n        }\n        if (_4495)\n        {\n            return 1.0;\n        }\n        float _4502 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_4281.xy, min(sqrt(1.0 - (_4502 * _4502)) / max(abs(dot(n, _4388)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4377.xy, _4370.w, 0.0);\n        int _4575 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4370.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4281.z)), int(_4377.z + 0.5), 5);\n        own = _4575;\n        bool _4580 = (_4351 == 2) && (_4575 < 5);\n        wide = _4580;\n        tries = _4580 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4589 = (_4272 + 2) + (face * 6);\n        int param_15 = _4589;\n        int param_16 = _4589 + 1;\n        int param_17 = _4589 + 3;\n        vec4 _4603 = fa_light_texel(param_17);\n        int param_18 = _4589 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4589 + 5;\n        vec4 _4612 = fa_light_texel(param_19);\n        float _4624 = _4612.x * max(dot(_4603, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4641 = clamp(dot(n, _4603.xyz), -1.0, 1.0);\n        float _4660 = min(sqrt(1.0 - (_4641 * _4641)) / max(abs(dot(n, world - lpos)) / max(dot(_4603, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4663 = _4281.y;\n        float _4665;\n        if (_4663 > 0.0)\n        {\n            _4665 = _4663;\n        }\n        else\n        {\n            _4665 = 1.5 * _4624;\n        }\n        vec4 _4685 = vec4(world + (n * (_4665 * _4346)), 1.0);\n        float _4689 = dot(_4603, _4685);\n        if (_4689 < _4612.y)\n        {\n            return 1.0;\n        }\n        vec2 _4706 = vec2(dot(fa_light_texel(param_15), _4685), dot(fa_light_texel(param_16), _4685)) / vec2(_4689);\n        uv = _4706;\n        bool _4711 = _4706.x < rect.x;\n        bool _4720;\n        if (!_4711)\n        {\n            _4720 = uv.x > rect.z;\n        }\n        else\n        {\n            _4720 = _4711;\n        }\n        bool _4729;\n        if (!_4720)\n        {\n            _4729 = uv.y < rect.y;\n        }\n        else\n        {\n            _4729 = _4720;\n        }\n        bool _4738;\n        if (!_4729)\n        {\n            _4738 = uv.y > rect.w;\n        }\n        else\n        {\n            _4738 = _4729;\n        }\n        if (_4738)\n        {\n            return 1.0;\n        }\n        float _4744 = _4281.x;\n        float _4746;\n        if (_4744 > 0.0)\n        {\n            _4746 = _4744;\n        }\n        else\n        {\n            _4746 = 1.5 * _4624;\n        }\n        z = vec4(_4689 - (_4746 * (1.0 + (0.5 * _4660))), _4624, (_4624 * min(_4660, 3.0)) * 0.5, 0.0);\n        planes = _4612.yz;\n    }\n    float s = -1.0;\n    int _4786;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4818;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4310)\n        {\n            if (wide)\n            {\n                _4786 = min((own + 2), 5);\n            }\n            else\n            {\n                _4786 = own;\n            }\n            int param_20 = _4786;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4807 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4807;\n            if (_4807 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4818 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4818 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4351;\n        float param_37 = _4276.w;\n        float param_38 = _4818;\n        float _4861 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4861 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4861;\n        if (_4310)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4881;\n    if (s < 0.0)\n    {\n        _4881 = 1.0;\n    }\n    else\n    {\n        _4881 = mix(1.0, s, fade);\n    }\n    return _4881;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _6122 = fa_mesh_fs_params[25].w > 0.5;\n    bool _6128;\n    if (_6122)\n    {\n        _6128 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _6128 = _6122;\n    }\n    bool _6134;\n    if (_6128)\n    {\n        _6134 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _6134 = _6128;\n    }\n    if (_6134)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _6146 = fa_light_texel(param);\n        float _6147 = _6146.z;\n        if (_6147 > 0.5)\n        {\n            traced = true;\n            float _6160 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _6165 = fa_rt_slope;\n            float _6166 = ((0.00200000009499490261077880859375 * _6160) + 0.00999999977648258209228515625) + _6165;\n            vec4 _6172 = vec4(world, 1.0);\n            float _6177 = dot(fa_mesh_fs_params[28], _6172);\n            if (_6177 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _6194 = vec2(dot(fa_mesh_fs_params[26], _6172), dot(fa_mesh_fs_params[27], _6172)) / vec2(_6177);\n                float _6199 = (_6194.x * 0.5) + 0.5;\n                float _6203;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _6203 = (_6194.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6203 = 0.5 - (_6194.y * 0.5);\n                }\n                bool _6219 = _6199 >= 0.0;\n                bool _6225;\n                if (_6219)\n                {\n                    _6225 = _6199 < 1.0;\n                }\n                else\n                {\n                    _6225 = _6219;\n                }\n                bool _6231;\n                if (_6225)\n                {\n                    _6231 = _6203 >= 0.0;\n                }\n                else\n                {\n                    _6231 = _6225;\n                }\n                bool _6237;\n                if (_6231)\n                {\n                    _6237 = _6203 < 1.0;\n                }\n                else\n                {\n                    _6237 = _6231;\n                }\n                if (_6237)\n                {\n                    ivec2 _6244 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _6255 = clamp(ivec2(vec2(_6199, _6203) * fa_mesh_fs_params[24].zw), ivec2(0), _6244 - ivec2(1));\n                    float _6259;\n                    if (_6147 < 1.5)\n                    {\n                        _6259 = 1.0;\n                    }\n                    else\n                    {\n                        _6259 = (_6147 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _6274 = texelFetch(fa_screen_tex_fa_shadow_smp, _6255, 0);\n                    bool _6277 = _6274.w > 0.5;\n                    bool _6287;\n                    if (_6277)\n                    {\n                        _6287 = abs(_6160 - _6274.x) <= _6166;\n                    }\n                    else\n                    {\n                        _6287 = _6277;\n                    }\n                    if (_6287)\n                    {\n                        best = mod(floor(_6274.z / _6259), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6255;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _6255 + ivec2(-1);\n                        ivec2 param_2 = _6244;\n                        float param_3 = _6160;\n                        float param_4 = _6166;\n                        float param_5 = _6259;\n                        float param_6 = best;\n                        float _6312 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6312;\n                        ivec2 param_7 = _6255 + ivec2(0, -1);\n                        ivec2 param_8 = _6244;\n                        float param_9 = _6160;\n                        float param_10 = _6166;\n                        float param_11 = _6259;\n                        float param_12 = _6312;\n                        float _6326 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6326;\n                        ivec2 param_13 = _6255 + ivec2(1, -1);\n                        ivec2 param_14 = _6244;\n                        float param_15 = _6160;\n                        float param_16 = _6166;\n                        float param_17 = _6259;\n                        float param_18 = _6326;\n                        float _6340 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6340;\n                        ivec2 param_19 = _6255 + ivec2(-1, 0);\n                        ivec2 param_20 = _6244;\n                        float param_21 = _6160;\n                        float param_22 = _6166;\n                        float param_23 = _6259;\n                        float param_24 = _6340;\n                        float _6354 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6354;\n                        ivec2 param_25 = _6255 + ivec2(1, 0);\n                        ivec2 param_26 = _6244;\n                        float param_27 = _6160;\n                        float param_28 = _6166;\n                        float param_29 = _6259;\n                        float param_30 = _6354;\n                        float _6368 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6368;\n                        ivec2 param_31 = _6255 + ivec2(-1, 1);\n                        ivec2 param_32 = _6244;\n                        float param_33 = _6160;\n                        float param_34 = _6166;\n                        float param_35 = _6259;\n                        float param_36 = _6368;\n                        float _6382 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6382;\n                        ivec2 param_37 = _6255 + ivec2(0, 1);\n                        ivec2 param_38 = _6244;\n                        float param_39 = _6160;\n                        float param_40 = _6166;\n                        float param_41 = _6259;\n                        float param_42 = _6382;\n                        float _6396 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6396;\n                        ivec2 param_43 = _6255 + ivec2(1);\n                        ivec2 param_44 = _6244;\n                        float param_45 = _6160;\n                        float param_46 = _6166;\n                        float param_47 = _6259;\n                        float param_48 = _6396;\n                        float _6410 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6410;\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6413 = !traced;\n    bool _6420;\n    if (!_6413)\n    {\n        _6420 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6420 = _6413;\n    }\n    if (_6420)\n    {\n        int param_49 = li;\n        vec3 param_50 = lpos;\n        vec3 param_51 = world;\n        vec3 param_52 = n;\n        vec3 param_53 = l;\n        float _6433 = fa_shadow_local(param_49, param_50, param_51, param_52, param_53);\n        m = _6433;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8564 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8571;\n    if (!_8564)\n    {\n        _8571 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8571 = _8564;\n    }\n    if (_8571)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8584 = fa_light_texel(param);\n    float _8585 = _8584.y;\n    float len = _8585;\n    if (_8585 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8595 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8603;\n    if (_8595)\n    {\n        _8603 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8603 = _8595;\n    }\n    vec4 _8604;\n    if (_8603)\n    {\n        _8604 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8604 = fa_mesh_fs_params[0];\n    }\n    float _8615 = length(world - _8604.xyz);\n    float _8624 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8615);\n    if (_8624 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8630 = len;\n    float _8633 = min(_8630, 0.89999997615814208984375 * dist);\n    len = _8633;\n    float _8638 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8615);\n    float _8643 = _8638 + (0.5 * _8633);\n    vec3 _8649 = world + (gn * _8638);\n    float _8651 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8712;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8666 = (float(k) + _8651) * 0.083333335816860198974609375;\n        vec3 _8674 = _8649 + (l * (_8666 * len));\n        vec4 _8680 = vec4(_8674, 1.0);\n        float _8685 = dot(fa_mesh_fs_params[28], _8680);\n        if (_8685 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8703 = vec2(dot(fa_mesh_fs_params[26], _8680), dot(fa_mesh_fs_params[27], _8680)) / vec2(_8685);\n        float _8707 = _8703.x * 0.5;\n        float _8708 = _8707 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8712 = (_8703.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8712 = 0.5 - (_8703.y * 0.5);\n        }\n        bool _8728 = _8708 < 0.0;\n        bool _8735;\n        if (!_8728)\n        {\n            _8735 = _8708 >= 1.0;\n        }\n        else\n        {\n            _8735 = _8728;\n        }\n        bool _8742;\n        if (!_8735)\n        {\n            _8742 = _8712 < 0.0;\n        }\n        else\n        {\n            _8742 = _8735;\n        }\n        bool _8749;\n        if (!_8742)\n        {\n            _8749 = _8712 >= 1.0;\n        }\n        else\n        {\n            _8749 = _8742;\n        }\n        if (_8749)\n        {\n            break;\n        }\n        vec4 _8773 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8708, _8712) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8773.w < 0.5)\n        {\n            continue;\n        }\n        float _8791 = (dot(fa_mesh_fs_params[29].xyz, _8674) + fa_mesh_fs_params[29].w) - _8773.x;\n        if ((_8791 > _8638) && (_8791 < _8643))\n        {\n            occ = max(occ, (1.0 - (_8666 * _8666)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8708, 0.5 - _8707), min(_8712, 1.0 - _8712))));\n        }\n    }\n    return 1.0 - (occ * _8624);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9489 = fa_baked_keep(param);\n    if (_9489 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9515 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _17101 = _9515.color;\n    float _17102 = _9515.attenuation;\n    float _17103 = _9515.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9519 = shadow_always || fa_light_is_area;\n    bool _9526;\n    if (!_9519)\n    {\n        _9526 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9526 = _9519;\n    }\n    bool _9535;\n    if (!_9526)\n    {\n        _9535 = dot(seen, _9515.direction) > 0.0;\n    }\n    else\n    {\n        _9535 = _9526;\n    }\n    bool _9544;\n    if (!_9535)\n    {\n        _9544 = dot(coat, _9515.direction) > 0.0;\n    }\n    else\n    {\n        _9544 = _9535;\n    }\n    bool _9551;\n    if (_9544)\n    {\n        _9551 = _9515.type == 0;\n    }\n    else\n    {\n        _9551 = _9544;\n    }\n    if (_9551 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9515.direction;\n        float _9562 = fa_shadow_factor(param_5, param_6);\n        _17103 = _9562;\n        _17101 = (_17101 * _9562) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9579;\n        if (_9544)\n        {\n            _9579 = _9515.type != 0;\n        }\n        else\n        {\n            _9579 = _9544;\n        }\n        bool _9585;\n        if (_9579)\n        {\n            _9585 = _17102 > 0.0;\n        }\n        else\n        {\n            _9585 = _9579;\n        }\n        if (_9585)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9515.direction;\n            float _9604 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17103 = _9604;\n            _17101 = (_17101 * _9604) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9623;\n    if (_9544)\n    {\n        _9623 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9623 = _9544;\n    }\n    bool _9629;\n    if (_9623)\n    {\n        _9629 = _17102 > 0.0;\n    }\n    else\n    {\n        _9629 = _9623;\n    }\n    if (_9629)\n    {\n        float _9636;\n        if (_9515.type == 0)\n        {\n            _9636 = 1000000000.0;\n        }\n        else\n        {\n            _9636 = _9515._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9515.direction;\n        float param_18 = _9636;\n        float _9654 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17103 *= _9654;\n        _17101 *= _9654;\n    }\n    float _9667 = _17102;\n    float _9668 = _9667 * _9489;\n    _17102 = _9668;\n    vec3 _9672 = _17101;\n    vec3 _9673 = _9672 * _9489;\n    _17101 = _9673;\n    return LightSample(_9515.direction, _9673, _9668, _17103, _9515._distance, _9515.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9744 = v - (n * dot(v, n));\n    vec3 t = _9744;\n    float _9748 = dot(_9744, _9744);\n    float l2 = _9748;\n    if (_9748 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9758;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9758 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9758 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9758;\n        l2 = dot(_9758, _9758);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _10145;\n    if ((j == 0) || (j == 7))\n    {\n        _10145 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10155;\n        if ((j == 3) || (j == 4))\n        {\n            _10155 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10155 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10145 = _10155;\n    }\n    float _10176;\n    if ((j == 1) || (j == 2))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10185;\n        if ((j == 5) || (j == 6))\n        {\n            _10185 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10185 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10185;\n    }\n    return (pc + (ex * _10145)) + (ey * _10176);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9793 = dot(a, a);\n    float _9797 = dot(b, b);\n    if ((_9793 < 1.0000000195414813782625560981111e-24) || (_9797 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9811 = a * inversesqrt(_9793);\n    vec3 _9816 = b * inversesqrt(_9797);\n    float _9820 = dot(_9811, _9816);\n    float _9823 = abs(_9820);\n    float g = (((((((((((0.0416471660137176513671875 * _9823) - 0.1924748718738555908203125) * _9823) + 0.4179156124591827392578125) * _9823) - 0.616057217121124267578125) * _9823) + 0.777722418308258056640625) * _9823) - 0.999542415142059326171875) * _9823) + 1.570791721343994140625;\n    if (_9820 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9820 * _9820), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9811, _9816) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9880 = a.z > 0.0;\n    bool _9884 = b.z > 0.0;\n    if (_9880 && _9884)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9880 != _9884)\n        {\n            vec3 _9919 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9919.z = 0.0;\n            if (_9880)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9919;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9919;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9919;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9919;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9968 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _9994 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _10020 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _10046 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9968;\n    vec3 param_1 = _9994;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _9994;\n    vec3 param_7 = _10020;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _10020;\n    vec3 param_13 = _10046;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _10046;\n    vec3 param_19 = _9968;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _10214 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _10232;\n    for (int k = 0; k < (2 * _10214); k++)\n    {\n        bool _10229 = k >= _10214;\n        if (_10229)\n        {\n            _10232 = k - _10214;\n        }\n        else\n        {\n            _10232 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_10214 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10278 = 2 * _10232;\n            int param_4 = _10278 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10278 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10278 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _10315 = bvec4(_10229);\n        vec4 param_16 = vec4(_10315.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _10315.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _10315.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _10315.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _10326 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10229)\n        {\n            vec2 _17452 = sum;\n            _17452.y = _17452.y + _10326;\n            sum = _17452;\n        }\n        else\n        {\n            vec2 _17455 = sum;\n            _17455.x = _17455.x + _10326;\n            sum = _17455;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10350 = fa_light_base(param);\n    int param_1 = _10350;\n    int param_2 = _10350 + 1;\n    int param_3 = _10350 + 2;\n    int param_4 = _10350 + 4;\n    vec4 _10372 = fa_light_texel(param_4);\n    int param_5 = _10350 + 5;\n    vec4 _10377 = fa_light_texel(param_5);\n    int param_6 = _10350 + 6;\n    vec4 _10382 = fa_light_texel(param_6);\n    float _10383 = _10382.w;\n    vec3 _10388 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10390 = _10383 < 1.5;\n    bool _10397;\n    if (_10390)\n    {\n        _10397 = dot(normalize(fa_light_texel(param_3).xyz), _10388) >= 0.0;\n    }\n    else\n    {\n        _10397 = _10390;\n    }\n    if (_10397)\n    {\n        return vec3(0.0);\n    }\n    bool _10406 = (_10383 > 0.5) && _10390;\n    float _10410 = _10406 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10413 = _10372.xyz;\n    float _10415 = _10372.w;\n    vec3 _10421 = _10377.xyz;\n    float _10423 = _10377.w;\n    vec3 up = _10421 * (_10423 * _10410);\n    float _10429;\n    if (_10406)\n    {\n        _10429 = (3.1415927410125732421875 * _10415) * _10415;\n    }\n    else\n    {\n        _10429 = (4.0 * _10415) * _10423;\n    }\n    if (_10383 > 1.5)\n    {\n        vec3 _10455 = cross(_10413, -_10388);\n        vec3 perp = _10455;\n        float _10459 = dot(_10455, _10455);\n        vec3 _10462;\n        if (_10459 > 1.0000000133514319600180897396058e-10)\n        {\n            _10462 = perp * inversesqrt(_10459);\n        }\n        else\n        {\n            _10462 = _10421;\n        }\n        perp = _10462;\n        up = _10462 * _10423;\n    }\n    float _10483 = max(_10429, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10493 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10493;\n    vec3 param_10 = n;\n    vec3 param_11 = _10388;\n    vec3 param_12 = _10493;\n    vec3 param_13 = n;\n    vec3 param_14 = _10413 * (_10415 * _10410);\n    vec3 param_15 = _10493;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10524 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10524;\n    vec2 param_21 = _10524 + vec2(64.0, 0.0);\n    vec4 _10534 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10383;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10546 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10546.x) + (((f0 * _10534.x) + ((vec3(f90) - f0) * _10534.y)) * _10546.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_10388, _10388)) + _10483) / _10483) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8175 = 1.0 / alpha;\n    return ((2.0 + _8175) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8175)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _8210 = max(dot(L.nc, l), 0.0);\n    float _8216 = max(dot(L.nc, h), 0.0);\n    float _8225 = ((_8216 * _8216) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8225) * _8225)) * (0.5 / max(mix((2.0 * _8210) * L.coat_ndv, _8210 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8210)) * _8210;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10583;\n    if (L.sheen_on)\n    {\n        _10583 = L.sheen_scale;\n    }\n    else\n    {\n        _10583 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10583);\n    vec3 _10596 = normalize(l + v);\n    int param = li;\n    vec3 _10607 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10616 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10596), 0.0);\n        float param_3 = _10616;\n        float param_4 = ndv;\n        result += ((L.sheen * _10607) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10616)) * _10616) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10596;\n        float param_8 = max(dot(v, _10596), 0.0);\n        result += (_10607 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8078 = tdh / at;\n    float _8082 = bdh / ab;\n    float _8094 = ((_8078 * _8078) + (_8082 * _8082)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8094) * _8094);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _8278 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8282 = max(_8278 * 0.25, 1.0);\n    float _8304 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8308 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8304) * pow(sqrt(max(1.0 - (_8304 * _8304), 0.0)), _8278)) * (_8278 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8308) * pow(sqrt(max(1.0 - (_8308 * _8308), 0.0)), _8282)) * (_8282 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8355 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _8368 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8434 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8434) * _8434);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_8368 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8355);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _8368;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8368 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8355, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8355));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5780 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5787 = texelFetch(fa_screen_tex_fa_shadow_smp, _5780, 0);\n    float _5793 = abs(d - _5787.x);\n    if ((_5787.w > 0.5) && (_5793 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5793;\n        fa_rt_many_px = _5780;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5810 = vec4(world, 1.0);\n    vec2 _5829 = vec2(dot(fa_mesh_fs_params[26], _5810), dot(fa_mesh_fs_params[27], _5810)) / vec2(max(dot(fa_mesh_fs_params[28], _5810), 9.9999997473787516355514526367188e-05));\n    float _5838;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5838 = (_5829.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5838 = 0.5 - (_5829.y * 0.5);\n    }\n    ivec2 _5856 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5867 = clamp(ivec2(vec2((_5829.x * 0.5) + 0.5, _5838) * fa_mesh_fs_params[24].zw), ivec2(0), _5856 - ivec2(1));\n    float _5876 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5867;\n    ivec2 param_1 = _5856;\n    float param_2 = _5876;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5876)))\n    {\n        ivec2 param_3 = _5867 + ivec2(-1, 0);\n        ivec2 param_4 = _5856;\n        float param_5 = _5876;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5867 + ivec2(1, 0);\n        ivec2 param_7 = _5856;\n        float param_8 = _5876;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5867 + ivec2(0, -1);\n        ivec2 param_10 = _5856;\n        float param_11 = _5876;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5867 + ivec2(0, 1);\n        ivec2 param_13 = _5856;\n        float param_14 = _5876;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5867 + ivec2(-1);\n        ivec2 param_16 = _5856;\n        float param_17 = _5876;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5867 + ivec2(1, -1);\n        ivec2 param_19 = _5856;\n        float param_20 = _5876;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5867 + ivec2(-1, 1);\n        ivec2 param_22 = _5856;\n        float param_23 = _5876;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5867 + ivec2(1);\n        ivec2 param_25 = _5856;\n        float param_26 = _5876;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5867 + ivec2(-2, 0);\n        ivec2 param_28 = _5856;\n        float param_29 = _5876;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5867 + ivec2(2, 0);\n        ivec2 param_31 = _5856;\n        float param_32 = _5876;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5867 + ivec2(0, -2);\n        ivec2 param_34 = _5856;\n        float param_35 = _5876;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5867 + ivec2(0, 2);\n        ivec2 param_37 = _5856;\n        float param_38 = _5876;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5867 + ivec2(-2);\n        ivec2 param_40 = _5856;\n        float param_41 = _5876;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5867 + ivec2(2, -2);\n        ivec2 param_43 = _5856;\n        float param_44 = _5876;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5867 + ivec2(-2, 2);\n        ivec2 param_46 = _5856;\n        float param_47 = _5876;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5867 + ivec2(2);\n        ivec2 param_49 = _5856;\n        float param_50 = _5876;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5867 + ivec2(-3, 0);\n        ivec2 param_52 = _5856;\n        float param_53 = _5876;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5867 + ivec2(3, 0);\n        ivec2 param_55 = _5856;\n        float param_56 = _5876;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5867 + ivec2(0, -3);\n        ivec2 param_58 = _5856;\n        float param_59 = _5876;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5867 + ivec2(0, 3);\n        ivec2 param_61 = _5856;\n        float param_62 = _5876;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _6090 = _5856.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _6090, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_6090, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _7343 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7346 = _7343.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_7346 * _7346, exp2((-9.27999973297119140625) * ndv)) * _7346) + _7343.y)) + _7343.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6778 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6785 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6792 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6798 = dot(bx.xyz, d);\n    float _6802 = dot(by.xyz, d);\n    float _6806 = dot(bz.xyz, d);\n    float _6812;\n    if (_6798 > 9.9999999747524270787835121154785e-07)\n    {\n        _6812 = (1.0 - _6778) / _6798;\n    }\n    else\n    {\n        float _6826;\n        if (_6798 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6826 = ((-1.0) - _6778) / _6798;\n        }\n        else\n        {\n            _6826 = 1000000015047466219876688855040.0;\n        }\n        _6812 = _6826;\n    }\n    float tx = _6812;\n    float _6843;\n    if (_6802 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6785) / _6802;\n    }\n    else\n    {\n        float _6856;\n        if (_6802 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6856 = ((-1.0) - _6785) / _6802;\n        }\n        else\n        {\n            _6856 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6856;\n    }\n    float ty = _6843;\n    float _6872;\n    if (_6806 > 9.9999999747524270787835121154785e-07)\n    {\n        _6872 = (1.0 - _6792) / _6806;\n    }\n    else\n    {\n        float _6885;\n        if (_6806 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6885 = ((-1.0) - _6792) / _6806;\n        }\n        else\n        {\n            _6885 = 1000000015047466219876688855040.0;\n        }\n        _6872 = _6885;\n    }\n    float _6897 = tx;\n    float _6900 = (_6897 > 0.0) ? _6897 : 1000000015047466219876688855040.0;\n    tx = _6900;\n    float _6901 = ty;\n    float _6904 = (_6901 > 0.0) ? _6901 : 1000000015047466219876688855040.0;\n    ty = _6904;\n    float _6914 = min(_6900, min(_6904, (_6872 > 0.0) ? _6872 : 1000000015047466219876688855040.0));\n    if (_6914 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6930 = (fa_world_pos + (d * _6914)) - posw.xyz;\n    vec3 _6935;\n    if (dot(_6930, _6930) > 1.0000000133514319600180897396058e-10)\n    {\n        _6935 = normalize(_6930);\n    }\n    else\n    {\n        _6935 = d;\n    }\n    return _6935;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6611;\n    if (lv == 0)\n    {\n        _6611 = 0.0;\n    }\n    else\n    {\n        _6611 = res + 2.0;\n    }\n    float _6621;\n    if (lv == 0)\n    {\n        _6621 = 0.0;\n    }\n    else\n    {\n        _6621 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6611, _6621)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6667;\n    if (res > 64.5)\n    {\n        _6667 = 5.0;\n    }\n    else\n    {\n        _6667 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6682 = clamp(rough, 0.0, 1.0) * (_6667 - 1.0);\n    int _6689 = int(min(floor(_6682), _6667 - 2.0));\n    float _6694 = _6682 - float(_6689);\n    vec3 param = d;\n    vec2 _6698 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6689;\n    vec2 param_4 = _6698;\n    vec3 _6708 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6694 < 0.00200000009499490261077880859375)\n    {\n        return _6708;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6689 + 1;\n    vec2 param_8 = _6698;\n    return mix(_6708, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6694));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6961 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6965 = _6961 > 0.0005000000237487256526947021484375;\n    bool _6971;\n    if (_6965)\n    {\n        _6971 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _6971 = _6965;\n    }\n    if (_6971)\n    {\n        float _6977 = rough * rough;\n        float _7006 = 0.60000002384185791015625 * _6977;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _6977)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _7006, 0.0500000007450580596923828125 + _7006, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_6977 * 0.60000002384185791015625)) * _6961;\n    }\n    vec4 _7070;\n    vec4 _7091;\n    vec4 _7105;\n    vec4 _7119;\n    vec4 _7133;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6961;\n        bool _7060;\n        if (_6965)\n        {\n            _7060 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _7060 = _6965;\n        }\n        bool run = _7060;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7070 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _7070 = fa_mesh_fs_params[47];\n            }\n            origin = _7070.xy;\n            res = _7070.z;\n            wgt = _7070.w;\n            run = _7070.w > 0.0;\n            if (t == 1)\n            {\n                _7091 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _7091 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _7105 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _7105 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _7119 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _7119 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _7133 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _7133 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _7091;\n                vec4 param_2 = _7105;\n                vec4 param_3 = _7119;\n                vec4 param_4 = _7133;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7898 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7898, _7898) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7898), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7926;\n            if (L.aniso >= 0.0)\n            {\n                _7926 = L.b;\n            }\n            else\n            {\n                _7926 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7926, v), _7926), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7957 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7957.x) + (vec3(L.f90) * _7957.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _8027 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _8027.x) + _8027.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14554 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14554 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14554);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8894 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8898 = fa_xm_origin(param_1);\n    vec2 _8904 = (uv * _8894) - vec2(0.5);\n    vec2 _8907 = fract(_8904);\n    vec2 _8910 = floor(_8904);\n    vec2 param_2 = _8894;\n    vec2 param_3 = _8898;\n    vec2 param_4 = _8910;\n    vec2 param_5 = _8894;\n    vec2 param_6 = _8898;\n    vec2 param_7 = _8910 + vec2(1.0, 0.0);\n    vec2 param_8 = _8894;\n    vec2 param_9 = _8898;\n    vec2 param_10 = _8910 + vec2(0.0, 1.0);\n    vec2 param_11 = _8894;\n    vec2 param_12 = _8898;\n    vec2 param_13 = _8910 + vec2(1.0);\n    vec3 _8952 = vec3(_8907.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8952), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8952), vec3(_8907.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _8971 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _8975 = clamp(lod, 0.0, _8971);\n    int _8979 = int(floor(_8975));\n    int param = _8979;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _8989 = float(_8979);\n    float _8990 = _8975 - _8989;\n    bool _8992 = _8990 > 0.001000000047497451305389404296875;\n    bool _8999;\n    if (_8992)\n    {\n        _8999 = _8989 < _8971;\n    }\n    else\n    {\n        _8999 = _8992;\n    }\n    if (_8999)\n    {\n        int param_2 = _8979 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_8990));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _9025 = fa_env_brdf(param, param_1);\n    vec3 _9049 = ((vec3(1.0) - clamp((f0 * _9025.x) + (vec3(f90) * _9025.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _9049;\n    float _9055 = max(s.thickness, 0.0);\n    bool _9060 = _9055 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9060)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _9055);\n    }\n    bool _9085 = fa_mesh_fs_params[30].w > 1.5;\n    bool _9091;\n    if (_9085)\n    {\n        _9091 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _9091 = _9085;\n    }\n    bool _9098;\n    if (!_9091)\n    {\n        _9098 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _9098 = _9091;\n    }\n    if (_9098)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _9113 = vec4(fa_world_pos, 1.0);\n    float _9118 = dot(fa_mesh_fs_params[28], _9113);\n    vec2 uv0 = vec2(0.5);\n    if (_9118 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _9136 = vec2(dot(fa_mesh_fs_params[26], _9113), dot(fa_mesh_fs_params[27], _9113)) / vec2(_9118);\n        float _9144;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9144 = (_9136.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9144 = 0.5 - (_9136.y * 0.5);\n        }\n        uv0 = vec2((_9136.x * 0.5) + 0.5, _9144);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _9165 = fa_xm_size(param_2);\n        vec2 _9173 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _9165);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_9173), 0).w > 0.5)\n        {\n            int _9193 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9215 = abs(dx) > _9193;\n                    bool _9223;\n                    if (!_9215)\n                    {\n                        _9223 = abs(dy) > _9193;\n                    }\n                    else\n                    {\n                        _9223 = _9215;\n                    }\n                    if (_9223)\n                    {\n                        continue;\n                    }\n                    vec4 _9244 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_9173 + vec2(float(dx), float(dy)), vec2(0.0), _9165 - vec2(1.0))), 0);\n                    if (_9244.w > 0.5)\n                    {\n                        acc += _9244.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9049 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_9060)\n    {\n        vec4 _9292 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _9055), 1.0);\n        float _9297 = dot(fa_mesh_fs_params[28], _9292);\n        uv = vec2(0.5);\n        if (_9297 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _9314 = vec2(dot(fa_mesh_fs_params[26], _9292), dot(fa_mesh_fs_params[27], _9292)) / vec2(_9297);\n            float _9322;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _9322 = (_9314.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9322 = 0.5 - (_9314.y * 0.5);\n            }\n            uv = vec2((_9314.x * 0.5) + 0.5, _9322);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5425 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5428;\n            if (_5425 == 0)\n            {\n                _5428 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5436;\n                if (_5425 == 1)\n                {\n                    _5436 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5444;\n                    if (_5425 == 2)\n                    {\n                        _5444 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5452;\n                        if (_5425 == 3)\n                        {\n                            _5452 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5462 = bvec3(_5425 == 4);\n                            _5452 = vec3(_5462.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5462.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5462.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5444 = _5452;\n                    }\n                    _5436 = _5444;\n                }\n                _5428 = _5436;\n            }\n            paint = mix(_5428, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5484 = int(fa_shadows[25].x + 0.5);\n    float _5494 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5497 = _5484 > 0;\n    bool _5506;\n    if (_5497)\n    {\n        int param = _5484 - 1;\n        _5506 = _5494 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5506 = _5497;\n    }\n    if (_5506)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5510 = _5484 > 1;\n        bool _5517;\n        if (_5510)\n        {\n            _5517 = _5494 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5517 = _5510;\n        }\n        if (_5517)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5521 = _5484 > 2;\n        bool _5528;\n        if (_5521)\n        {\n            _5528 = _5494 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5528 = _5521;\n        }\n        if (_5528)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5532 = _5484 > 3;\n        bool _5539;\n        if (_5532)\n        {\n            _5539 = _5494 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5539 = _5532;\n        }\n        if (_5539)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14606 = int(fa_pv_info.x + 0.5);\n    vec3 _14610;\n    if (_14606 == 0)\n    {\n        _14610 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14617;\n        if (_14606 == 1)\n        {\n            _14617 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14627 = bvec3(_14606 == 2);\n            _14617 = vec3(_14627.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14627.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14627.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14610 = _14617;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14610 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _804 = int(g0.w);\n    vec2 _818 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _821 = ivec2(_818);\n    ivec2 _832 = min((_821 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _837 = _818 - vec2(_821);\n    ivec2 _863 = ivec2((k - ((k / _804) * _804)) * int(g0.x), ((k / _804) * int(g0.y)) + int(g1.w));\n    vec4 _894 = vec4(_837.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _863 + _821, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _863 + ivec2(_832.x, _821.y), 0), _894), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _863 + ivec2(_821.x, _832.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _863 + _832, 0), _894), vec4(_837.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _940 = clamp(r, 0.0, g1.y);\n    float _945;\n    if (_940 < g1.x)\n    {\n        _945 = _940 / g1.x;\n    }\n    else\n    {\n        _945 = 1.0 + (((g0.z - 1.0) * log(_940 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _970 = g0.z - 1.0;\n    int _972 = int(clamp(floor(_945), 0.0, _970));\n    float _976;\n    if (_972 == 0)\n    {\n        _976 = 0.0;\n    }\n    else\n    {\n        _976 = g1.x * exp((g1.z * float(_972 - 1)) / _970);\n    }\n    float _1014 = clamp((_940 - _976) / max((g1.x * exp((g1.z * float(_972)) / _970)) - _976, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_972 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _972 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _972;\n    vec2 param_7 = s;\n    vec4 _1040 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1043 = _1040.w;\n    float _1047 = max(_1043 - lo.w, 0.0);\n    float _1051;\n    if (_1047 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1055 = -_1047;\n        _1051 = (1.0 - exp(_1055 * _1014)) / (1.0 - exp(_1055));\n    }\n    else\n    {\n        _1051 = _1014;\n    }\n    return vec4(mix(lo.xyz, _1040.xyz, vec3(_1051)), exp(-mix(lo.w, _1043, _1014)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _11148 = ivec2(frag) & ivec2(3);\n    int _11151 = _11148.x;\n    int _11154 = _11148.y;\n    int _11155 = _11154 & 1;\n    int _11168 = _11154 >> 1;\n    return (float((4 * ((2 * ((_11151 & 1) ^ _11155)) + _11155)) + ((2 * ((_11151 >> 1) ^ _11168)) + _11168)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _11191 = fa_mesh_fs_params[55].z > 0.5;\n    if (_11191)\n    {\n        vec3 param = c;\n        vec3 _11196 = fa_linear_to_srgb(param);\n        c = _11196;\n    }\n    float _11201 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _11206;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _11216;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _11216 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11216 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_11216, 0.0);\n        _11206 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11206 = 0.5;\n    }\n    c = floor((c * _11201) + vec3(_11206)) / vec3(_11201);\n    if (_11191)\n    {\n        vec3 param_2 = c;\n        vec3 _11246 = fa_srgb_to_linear(param_2);\n        c = _11246;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16569 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16569 = -_16569;\n    }\n    vec2 param = fa_uv;\n    vec2 _15513 = fa_retro_uv(param);\n    bool _15520 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15528;\n    if (_15520)\n    {\n        _15528 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15528 = _15520;\n    }\n    vec4 _15529;\n    if (_15528)\n    {\n        _15529 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15529 = fa_mesh_fs_params[0];\n    }\n    vec3 _15541 = normalize(_15529.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16569, fa_world_tangent, _15513, fa_vertex_color, _15541, gl_FrontFacing);\n    Surface _15549 = fa_standard_surface(param_2);\n    vec3 _16600 = _15549.albedo;\n    float _16601 = _15549.alpha;\n    vec3 _16602 = _15549.normal;\n    float _16603 = _15549.metallic;\n    float _16604 = _15549.roughness;\n    float _16605 = _15549.occlusion;\n    vec3 _16606 = _15549.emission;\n    float _16607 = _15549.clearcoat;\n    float _16608 = _15549.clearcoat_roughness;\n    vec3 _16609 = _15549.sheen_color;\n    float _16610 = _15549.sheen_roughness;\n    float _16611 = _15549.anisotropy;\n    float _16612 = _15549.anisotropy_rotation;\n    float _16613 = _15549.specular;\n    float _16614 = _15549.ior;\n    vec3 _16615 = _15549.specular_color;\n    float _16616 = _15549.transmission;\n    float _16617 = _15549.thickness;\n    vec3 _16618 = _15549.attenuation_color;\n    float _16619 = _15549.attenuation_distance;\n    float _16620 = _15549.hair;\n    float _16621 = _15549.hair_shift;\n    float _16622 = _15549.hair_secondary_shift;\n    vec3 _16623 = _15549.hair_secondary_color;\n    float _16624 = _15549.hair_wrap;\n    vec2 _16625 = _15549.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16569, fa_world_tangent, _15513, fa_vertex_color, _15541, gl_FrontFacing);\n    Surface param_4 = _15549;\n    surface(param_3, param_4);\n    _16600 = param_4.albedo;\n    _16601 = param_4.alpha;\n    _16602 = param_4.normal;\n    _16603 = param_4.metallic;\n    _16604 = param_4.roughness;\n    _16605 = param_4.occlusion;\n    _16606 = param_4.emission;\n    _16607 = param_4.clearcoat;\n    _16608 = param_4.clearcoat_roughness;\n    _16609 = param_4.sheen_color;\n    _16610 = param_4.sheen_roughness;\n    _16611 = param_4.anisotropy;\n    _16612 = param_4.anisotropy_rotation;\n    _16613 = param_4.specular;\n    _16614 = param_4.ior;\n    _16615 = param_4.specular_color;\n    _16616 = param_4.transmission;\n    _16617 = param_4.thickness;\n    _16618 = param_4.attenuation_color;\n    _16619 = param_4.attenuation_distance;\n    _16620 = param_4.hair;\n    _16621 = param_4.hair_shift;\n    _16622 = param_4.hair_secondary_shift;\n    _16623 = param_4.hair_secondary_color;\n    _16624 = param_4.hair_wrap;\n    _16625 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625);\n        fa_ground_blend(param_5, param_6);\n        _16600 = param_6.albedo;\n        _16601 = param_6.alpha;\n        _16602 = param_6.normal;\n        _16603 = param_6.metallic;\n        _16604 = param_6.roughness;\n        _16605 = param_6.occlusion;\n        _16606 = param_6.emission;\n        _16607 = param_6.clearcoat;\n        _16608 = param_6.clearcoat_roughness;\n        _16609 = param_6.sheen_color;\n        _16610 = param_6.sheen_roughness;\n        _16611 = param_6.anisotropy;\n        _16612 = param_6.anisotropy_rotation;\n        _16613 = param_6.specular;\n        _16614 = param_6.ior;\n        _16615 = param_6.specular_color;\n        _16616 = param_6.transmission;\n        _16617 = param_6.thickness;\n        _16618 = param_6.attenuation_color;\n        _16619 = param_6.attenuation_distance;\n        _16620 = param_6.hair;\n        _16621 = param_6.hair_shift;\n        _16622 = param_6.hair_secondary_shift;\n        _16623 = param_6.hair_secondary_color;\n        _16624 = param_6.hair_wrap;\n        _16625 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16569;\n    vec3 param_9 = _16600;\n    vec3 param_10 = _16602;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16600 = param_9;\n    _16602 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625);\n        vec3 param_12 = _16569;\n        fa_apply_weather(param_11, param_12);\n        _16600 = param_11.albedo;\n        _16601 = param_11.alpha;\n        _16602 = param_11.normal;\n        _16603 = param_11.metallic;\n        _16604 = param_11.roughness;\n        _16605 = param_11.occlusion;\n        _16606 = param_11.emission;\n        _16607 = param_11.clearcoat;\n        _16608 = param_11.clearcoat_roughness;\n        _16609 = param_11.sheen_color;\n        _16610 = param_11.sheen_roughness;\n        _16611 = param_11.anisotropy;\n        _16612 = param_11.anisotropy_rotation;\n        _16613 = param_11.specular;\n        _16614 = param_11.ior;\n        _16615 = param_11.specular_color;\n        _16616 = param_11.transmission;\n        _16617 = param_11.thickness;\n        _16618 = param_11.attenuation_color;\n        _16619 = param_11.attenuation_distance;\n        _16620 = param_11.hair;\n        _16621 = param_11.hair_shift;\n        _16622 = param_11.hair_secondary_shift;\n        _16623 = param_11.hair_secondary_color;\n        _16624 = param_11.hair_wrap;\n        _16625 = param_11.hair_flow;\n    }\n    float param_13 = _16601;\n    float _15600 = fa_alpha_clip(param_13);\n    _16601 = _15600;\n    fa_lod_dither();\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16600;\n    }\n    else\n    {\n        vec3 _15619 = normalize(_16602);\n        bool _15625 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15631;\n        if (_15625)\n        {\n            _15631 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15631 = _15625;\n        }\n        if (_15631)\n        {\n            vec3 param_14 = _15619;\n            vec3 param_15 = _15541;\n            fa_pv_apply(param_14, param_15);\n        }\n        float _15642 = clamp(_16603, 0.0, 1.0);\n        float _15646 = clamp(_16604, 0.0500000007450580596923828125, 1.0);\n        float _15650 = _15646 * _15646;\n        float _15654 = _15650 * _15650;\n        float _15659 = max(dot(_15619, _15541), 9.9999997473787516355514526367188e-05);\n        float _15665 = 1.0 - _15642;\n        float _15666 = clamp(_16616, 0.0, 1.0) * _15665;\n        vec3 _15675 = (_16600 * _15665) * (1.0 - _15666);\n        vec3 _15682 = mix(vec3(0.039999999105930328369140625), _16600, vec3(_15642));\n        vec3 f0 = _15682;\n        SurfaceInput param_16 = SurfaceInput(fa_world_pos, _16569, fa_world_tangent, _15513, fa_vertex_color, _15541, gl_FrontFacing);\n        Surface param_17 = Surface(_16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625);\n        vec3 param_18 = _15619;\n        vec3 param_19 = _15541;\n        float param_20 = _15642;\n        float param_21 = _15646;\n        vec3 param_22 = _15682;\n        FaLayers _15698 = fa_layers_setup(param_16, param_17, param_18, param_19, param_20, param_21, param_22);\n        f0 = param_22;\n        vec3 param_23 = _15619;\n        vec3 lit = (fa_indirect_diffuse(param_23) * _15675) * _16605;\n        if (_15698.on)\n        {\n            lit *= _15698.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15796;\n        float _15867;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_24 = ln;\n            int _15739 = fa_cl_light(param_24);\n            int param_25 = _15739;\n            if (fa_baked_keep(param_25) <= 0.0)\n            {\n                continue;\n            }\n            bool _15753 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15760;\n            if (_15753)\n            {\n                int param_26 = _15739;\n                _15760 = !fa_light_looped(param_26);\n            }\n            else\n            {\n                _15760 = _15753;\n            }\n            if (_15760)\n            {\n                continue;\n            }\n            vec3 sgn = _16569;\n            bool _15769 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15776;\n            if (_15769)\n            {\n                int param_27 = _15739;\n                _15776 = fa_light_type(param_27) < 2.5;\n            }\n            else\n            {\n                _15776 = _15769;\n            }\n            if (_15776)\n            {\n                int param_28 = _15739;\n                vec3 param_29 = fa_world_pos;\n                vec3 param_30 = _16569;\n                sgn = fa_leaf_shadow_normal(param_28, param_29, param_30);\n            }\n            bool _15795;\n            if (_15698.on)\n            {\n                _15795 = _15698.coat > 0.0;\n            }\n            else\n            {\n                _15795 = _15698.on;\n            }\n            if (_15795)\n            {\n                _15796 = _15698.nc;\n            }\n            else\n            {\n                _15796 = _15619;\n            }\n            bool _15816;\n            if (!_15769)\n            {\n                _15816 = _15698.on && _15698.hair_on;\n            }\n            else\n            {\n                _15816 = _15769;\n            }\n            int param_31 = _15739;\n            vec3 param_32 = fa_world_pos;\n            vec3 param_33 = sgn;\n            vec3 param_34 = _15619;\n            vec3 param_35 = _15796;\n            bool param_36 = _15816;\n            LightSample _15831 = fa_light_shadowed(param_31, param_32, param_33, param_34, param_35, param_36);\n            float _15838 = dot(_15619, _15831.direction);\n            float _15839 = max(_15838, 0.0);\n            float _15845 = _15831.attenuation * _15831.shadow;\n            vec3 _15850 = normalize(_15831.direction + _15541);\n            float _15855 = max(dot(_15619, _15850), 0.0);\n            float _15860 = max(dot(_15541, _15850), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15698.on)\n                {\n                    _15867 = _15698.f90;\n                }\n                else\n                {\n                    _15867 = 1.0;\n                }\n                int param_37 = _15739;\n                vec3 param_38 = fa_world_pos;\n                vec3 param_39 = _15619;\n                vec3 param_40 = _15541;\n                vec3 param_41 = _15675;\n                vec3 param_42 = f0;\n                float param_43 = _15867;\n                float param_44 = _15646;\n                float param_45 = _15659;\n                float param_46 = _15845;\n                vec3 area = fa_area_shade(param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45, param_46);\n                if (_15698.on)\n                {\n                    FaLayers param_47 = _15698;\n                    vec3 param_48 = area;\n                    int param_49 = _15739;\n                    vec3 param_50 = _15619;\n                    vec3 param_51 = _15541;\n                    vec3 param_52 = _15831.direction;\n                    float param_53 = _15659;\n                    float param_54 = _15845;\n                    area = fa_area_layers(param_47, param_48, param_49, param_50, param_51, param_52, param_53, param_54);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15698.on)\n                {\n                    FaLayers param_55 = _15698;\n                    vec3 param_56 = _15675;\n                    vec3 param_57 = f0;\n                    vec3 param_58 = _15619;\n                    vec3 param_59 = _15541;\n                    vec3 param_60 = _15831.direction;\n                    vec3 param_61 = _15850;\n                    float param_62 = _15839;\n                    float param_63 = _15659;\n                    float param_64 = _15855;\n                    float param_65 = _15860;\n                    float param_66 = _15650;\n                    float param_67 = _15654;\n                    int param_68 = _15739;\n                    lit += (fa_layers_light(param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66, param_67) * ((fa_light_rgb(param_68) * fa_light_tint) * _15845));\n                }\n                else\n                {\n                    float _15971 = ((_15855 * _15855) * (_15654 - 1.0)) + 1.0;\n                    int param_69 = _15739;\n                    lit += (((_15675 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15860, 5.0))) * (((_15654 / ((3.1415927410125732421875 * _15971) * _15971)) * (0.5 / max(mix((2.0 * _15839) * _15659, _15839 + _15659, _15650), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15839))) * (fa_light_rgb(param_69) * fa_light_tint)) * (_15839 * _15845));\n                }\n            }\n            if (_15769 && (!fa_light_is_area))\n            {\n                float _16039 = clamp(-_15838, 0.0, 1.0);\n                if (_16039 > 0.0)\n                {\n                    int param_70 = _15739;\n                    lit += (((_15675 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_70) * fa_light_tint)) * (((_15845 * _16039) * pow(clamp(dot(_15541, -_15831.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_71 = fa_world_pos;\n            vec3 param_72 = _15675;\n            vec3 param_73 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _16090 = fa_rt_many(param_71, param_72, param_73);\n            lit += _16090;\n        }\n        FaLayers param_74 = _15698;\n        vec3 param_75 = _15619;\n        vec3 param_76 = _15541;\n        vec3 param_77 = f0;\n        float param_78 = _15646;\n        float param_79 = _16605;\n        vec3 param_80 = _15619;\n        float param_81 = _15646;\n        lit += (fa_layers_ibl(param_74, param_75, param_76, param_77, param_78, param_79) * fa_pv_reflect(param_80, param_81));\n        if (_15666 > 0.0)\n        {\n            float _16122;\n            if (_15698.on)\n            {\n                _16122 = _15698.f90;\n            }\n            else\n            {\n                _16122 = 1.0;\n            }\n            float _16130;\n            if (_15698.on)\n            {\n                _16130 = _15698.base_scale;\n            }\n            else\n            {\n                _16130 = 1.0;\n            }\n            Surface param_82 = Surface(_16600, _16601, _16602, _16603, _16604, _16605, _16606, _16607, _16608, _16609, _16610, _16611, _16612, _16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625);\n            vec3 param_83 = _15619;\n            vec3 param_84 = _15541;\n            float param_85 = _15646;\n            vec3 param_86 = f0;\n            float param_87 = _16122;\n            float param_88 = _16130;\n            float param_89 = _15666;\n            float param_90 = fa_tr_blend;\n            vec3 _16154 = fa_transmitted(param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89, param_90);\n            fa_tr_blend = param_90;\n            lit += _16154;\n            fa_fog_behind += _16154;\n            fa_fog_behind_k = _15666 * dot(clamp(_16600, vec3(0.0), vec3(1.0)), vec3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    vec3 _16171 = result;\n    vec3 _16172 = _16171 + _16606;\n    result = _16172;\n    vec3 param_91 = _16172;\n    vec3 param_92 = fa_world_pos;\n    vec3 _16178 = fa_shadow_debug(param_91, param_92);\n    result = _16178;\n    vec3 param_93 = _16178;\n    result = fa_pv_debug(param_93);\n    bool _16184 = fa_mesh_fs_params[7].w > 0.0;\n    bool _16191;\n    if (!_16184)\n    {\n        _16191 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _16191 = _16184;\n    }\n    if (_16191)\n    {\n        bool _16207;\n        if (_15520)\n        {\n            _16207 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16207 = _15520;\n        }\n        vec4 _16208;\n        if (_16207)\n        {\n            _16208 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16208 = fa_mesh_fs_params[0];\n        }\n        vec3 _16218 = fa_world_pos - _16208.xyz;\n        float _16224 = dot(_16218, fa_mesh_fs_params[9].xyz);\n        bool _16228 = fa_mesh_fs_params[9].w > 0.5;\n        float _16229;\n        if (_16228)\n        {\n            _16229 = _16224;\n        }\n        else\n        {\n            _16229 = length(_16218);\n        }\n        float _16241 = _16229 - fa_mesh_fs_params[8].x;\n        if (_16241 > 0.0)\n        {\n            float _16250 = fa_mesh_fs_params[7].w * _16241;\n            float tau = _16250 * _16250;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _16266;\n                if (_16228)\n                {\n                    _16266 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _16224);\n                }\n                else\n                {\n                    bool _16286;\n                    if (_15520)\n                    {\n                        _16286 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _16286 = _15520;\n                    }\n                    vec4 _16287;\n                    if (_16286)\n                    {\n                        _16287 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _16287 = fa_mesh_fs_params[0];\n                    }\n                    _16266 = _16287.y;\n                }\n                float _16306 = mix(_16266, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _16229, 0.0, 1.0));\n                float _16310 = fa_world_pos.y - _16306;\n                float _16315 = _16306 - fa_mesh_fs_params[8].z;\n                float _16320 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _16323 = _16315 <= 0.0;\n                bool _16324 = !_16323;\n                bool _16330;\n                if (_16324)\n                {\n                    _16330 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16330 = _16323;\n                }\n                float _16331;\n                if (_16330)\n                {\n                    _16331 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _16331 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _16315, 80.0));\n                }\n                bool _16358;\n                if (_16324)\n                {\n                    _16358 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16358 = _16323;\n                }\n                float _16359;\n                if (_16358)\n                {\n                    _16359 = fa_mesh_fs_params[8].y * _16315;\n                }\n                else\n                {\n                    _16359 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16315, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _16384 = _16320 <= 0.0;\n                bool _16391;\n                if (!_16384)\n                {\n                    _16391 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16391 = _16384;\n                }\n                float _16392;\n                if (_16391)\n                {\n                    _16392 = fa_mesh_fs_params[8].y * _16320;\n                }\n                else\n                {\n                    _16392 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16320, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16419;\n                if (abs(_16310) < 0.001000000047497451305389404296875)\n                {\n                    _16419 = _16331;\n                }\n                else\n                {\n                    _16419 = (_16392 - _16359) / _16310;\n                }\n                tau += (_16241 * max(_16419, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_16229 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16472 = 1.0 - fa_tr_blend;\n        result /= vec3(_16472);\n        _16601 *= _16472;\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _16513;\n        if (_15520)\n        {\n            _16513 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16513 = _15520;\n        }\n        vec4 _16514;\n        if (_16513)\n        {\n            _16514 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16514 = fa_mesh_fs_params[0];\n        }\n        vec4 param_94 = fa_mesh_fs_params[72];\n        vec4 param_95 = fa_mesh_fs_params[73];\n        vec2 param_96 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_97 = length(fa_world_pos - _16514.xyz);\n        vec4 _16534 = fa_fog_read(param_94, param_95, param_96, param_97);\n        result = (((result - fa_fog_behind) * _16534.w) + (_16534.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_98 = result;\n        vec3 _16557 = fa_retro_depth(param_98);\n        result = _16557;\n    }\n    fa_frag_color = vec4(result, _16601);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1166",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_3143",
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
            "inst_name": "_11070",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1166",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_3143",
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
            "inst_name": "_11070",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1166",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_3143",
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
            "inst_name": "_11070",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1166",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_3143",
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
            "inst_name": "_11070",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _752;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _752 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _752 = uv;\n    }\n    return _752;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _290;\n    if (info.x < 0.0)\n    {\n        _290 = (-1.0) - info.x;\n    }\n    else\n    {\n        _290 = info.x;\n    }\n    int _302 = int(_290);\n    int param = _302 + (level >> 1);\n    vec4 _309 = fa_vt_texel(param);\n    vec2 _314;\n    if ((level & 1) == 0)\n    {\n        _314 = _309.xy;\n    }\n    else\n    {\n        _314 = _309.zw;\n    }\n    vec2 _333 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _336 = fract(uv);\n    vec2 _351 = min(floor((_336 * _333) * vec2(0.0078125)), ceil(_333 * vec2(0.0078125)) - vec2(1.0));\n    int _367 = (int(_314.x) + (int(_351.y) * int(_314.y))) + int(_351.x);\n    int param_1 = (_302 + 8) + (_367 >> 2);\n    vec4 _376 = fa_vt_texel(param_1);\n    int _379 = _367 & 3;\n    float _383;\n    if (_379 == 0)\n    {\n        _383 = _376.x;\n    }\n    else\n    {\n        float _391;\n        if (_379 == 1)\n        {\n            _391 = _376.y;\n        }\n        else\n        {\n            float _399;\n            if (_379 == 2)\n            {\n                _399 = _376.z;\n            }\n            else\n            {\n                _399 = _376.w;\n            }\n            _391 = _399;\n        }\n        _383 = _391;\n    }\n    float _413 = max(_383 - 1.0, 0.0);\n    float _418 = floor(_413 * 0.000244140625);\n    float _423 = _413 - (_418 * 4096.0);\n    float _428 = floor(_423 * 0.015625);\n    vec2 _444 = max(floor(info.yz * exp2(-_418)), vec2(1.0));\n    return vec4((((vec2(_423 - (_428 * 64.0), _428) * 136.0) + vec2(4.0)) + clamp((_336 * _444) - (min(floor(_351 * exp2(float(level) - _418)), ceil(_444 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _444 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _501 = dx * info.yz;\n    vec2 _506 = dy * info.yz;\n    float _510 = dot(_501, _501);\n    float _514 = dot(_506, _506);\n    float _536 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _547 = clamp((0.5 * log2(max(max(min(_510, _514), max(_510, _514) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _536);\n    float _550 = floor(_547);\n    weight = _547 - _550;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_550);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_550 + 1.0, _536));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _577 = dx * tap.zw;\n    vec2 _582 = dy * tap.zw;\n    float _590 = max(length(_577), length(_582)) * side;\n    float _594;\n    if (_590 > 4.0)\n    {\n        _594 = 4.0 / _590;\n    }\n    else\n    {\n        _594 = 1.0;\n    }\n    return vec4(_577 * _594, _582 * _594);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _636 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _642 = min(_636, vec2(128.0) - _636);\n    vec3 _657 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _666 = bvec3(min(_642.x, _642.y) < 2.0);\n    return vec4(vec3(_666.x ? vec3(0.0).x : _657.x, _666.y ? vec3(0.0).y : _657.y, _666.z ? vec3(0.0).z : _657.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _736 = fa_linear_to_srgb(param);\n        c = _736;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _744 = fa_srgb_to_linear(param_1);\n            c = _744;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _118;\n    if (i.front_facing)\n    {\n        _118 = i.world_normal;\n    }\n    else\n    {\n        _118 = -i.world_normal;\n    }\n    vec3 _142 = normalize(i.world_tangent.xyz - (_118 * dot(_118, i.world_tangent.xyz)));\n    vec3 _170 = normalize(((_142 * m.x) + ((cross(_118, _142) * i.world_tangent.w) * m.y)) + (_118 * m.z));\n    vec3 _173;\n    if (i.front_facing)\n    {\n        _173 = _170;\n    }\n    else\n    {\n        _173 = -_170;\n    }\n    return _173;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _776 = dFdx(i.uv);\n    vec2 _780 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _776;\n        vec2 param_3 = _780;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _776;\n        vec2 param_9 = _780;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _822 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _776;\n        vec2 param_13 = _780;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _833 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _822.xy, _822.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _833.xy, _833.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _892 = fa_tex_fix(param_21, param_22);\n    vec4 _2005 = base_t;\n    _2005.x = _892.x;\n    _2005.y = _892.y;\n    _2005.z = _892.z;\n    base_t = _2005;\n    vec4 _907 = (_2005 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1937 = i.world_normal;\n    vec2 _1960 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _929 = dFdx(i.uv);\n        vec2 _933 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _929;\n            vec2 param_26 = _933;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _929;\n            vec2 param_32 = _933;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _972 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _929;\n            vec2 param_36 = _933;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _983 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _972.xy, _972.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _983.xy, _983.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _1042 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_1042 * 2.0) - vec3(1.0);\n        bool _1049 = fa_mesh_fs_params[58].w > 0.5;\n        bool _1056;\n        if (_1049)\n        {\n            _1056 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _1056 = _1049;\n        }\n        if (_1056)\n        {\n            _1960 = m.xy;\n        }\n        else\n        {\n            vec3 _1065 = m;\n            vec2 _1067 = _1065.xy * fa_mesh_fs_params[6].x;\n            vec3 _2014 = _1065;\n            _2014.x = _1067.x;\n            _2014.y = _1067.y;\n            m = _2014;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _2014;\n            _1937 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1081 = dFdx(i.uv);\n    vec2 _1085 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1081;\n        vec2 param_51 = _1085;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1081;\n        vec2 param_57 = _1085;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1124 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1081;\n        vec2 param_61 = _1085;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1135 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1124.xy, _1124.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1135.xy, _1135.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1193 = fa_tex_fix(param_69, param_70);\n    vec4 _2018 = mrt;\n    _2018.x = _1193.x;\n    _2018.y = _1193.y;\n    _2018.z = _1193.z;\n    mrt = _2018;\n    vec2 _1219 = dFdx(i.uv);\n    vec2 _1223 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1219;\n        vec2 param_74 = _1223;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1219;\n        vec2 param_80 = _1223;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1262 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1219;\n        vec2 param_84 = _1223;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1273 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1262.xy, _1262.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1273.xy, _1273.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1333 = fa_tex_fix(param_92, param_93);\n    vec2 _1345 = dFdx(i.uv);\n    vec2 _1349 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1345;\n        vec2 param_97 = _1349;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1345;\n        vec2 param_103 = _1349;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1388 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1345;\n        vec2 param_107 = _1349;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1399 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1388.xy, _1388.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1399.xy, _1399.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1469 = fa_tex_fix(param_115, param_116);\n    float _1942 = fa_mesh_fs_params[20].x;\n    float _1943 = fa_mesh_fs_params[20].y;\n    float _1946 = fa_mesh_fs_params[20].z;\n    float _1945 = fa_mesh_fs_params[21].w;\n    float _1948 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1942 *= _1333.y;\n            _1943 *= _1333.z;\n            _1945 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1946 *= mrt.x;\n            _1948 *= mrt.w;\n        }\n    }\n    return Surface(_907.xyz, _907.w, _1937, clamp(fa_mesh_fs_params[5].x * _1193.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1193.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1333.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1469), _1942, _1943, fa_mesh_fs_params[21].xyz, _1945, _1946, fa_mesh_fs_params[20].w, _1948, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1960);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_alpha_clip(float alpha)\n{\n    if (alpha < fa_material[0].x)\n    {\n        discard;\n    }\n    return alpha;\n}\n\nfloat fa_dither_noise()\n{\n    float _204;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _204 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _204 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_204, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvoid fa_lod_dither()\n{\n    if (fa_mesh_fs_params[52].w != 0.0)\n    {\n        float _232 = fa_dither_noise();\n        bool _235;\n        if (fa_mesh_fs_params[52].w > 0.0)\n        {\n            _235 = _232 >= fa_mesh_fs_params[52].w;\n        }\n        else\n        {\n            _235 = _232 < (-fa_mesh_fs_params[52].w);\n        }\n        if (_235)\n        {\n            discard;\n        }\n    }\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1808 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1808 = -_1808;\n    }\n    vec2 param = fa_uv;\n    vec2 _1637 = fa_retro_uv(param);\n    bool _1644 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1652;\n    if (_1644)\n    {\n        _1652 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1652 = _1644;\n    }\n    vec4 _1653;\n    if (_1652)\n    {\n        _1653 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1653 = fa_mesh_fs_params[0];\n    }\n    vec3 _1666 = normalize(_1653.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1808, fa_world_tangent, _1637, fa_vertex_color, _1666, gl_FrontFacing);\n    Surface _1671 = fa_standard_surface(param_1);\n    vec3 _1832 = _1671.normal;\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1808, fa_world_tangent, _1637, fa_vertex_color, _1666, gl_FrontFacing);\n    Surface param_3 = _1671;\n    surface(param_2, param_3);\n    _1832 = param_3.normal;\n    float param_4 = param_3.alpha;\n    float _1681 = fa_alpha_clip(param_4);\n    fa_lod_dither();\n    vec3 _1687 = normalize(_1832);\n    vec3 _1702 = normalize(vec3(dot(fa_pre_r0, _1687), dot(fa_pre_r1, _1687), dot(fa_pre_r2, _1687)));\n    float _1714 = _1702.z;\n    vec2 e = _1702.xy / vec2((abs(_1702.x) + abs(_1702.y)) + abs(_1714));\n    if (_1714 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1757 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1764;\n    if (_1757)\n    {\n        _1764 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1764 = _1757;\n    }\n    if (_1764)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_678",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_678",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_678",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_198",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_678",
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
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_material[1];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D mask_mask_smp;\n\nlayout(location = 5) in vec3 fa_hash_pos;\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _215;\n    if (info.x < 0.0)\n    {\n        _215 = (-1.0) - info.x;\n    }\n    else\n    {\n        _215 = info.x;\n    }\n    int _227 = int(_215);\n    int param = _227 + (level >> 1);\n    vec4 _234 = fa_vt_texel(param);\n    vec2 _239;\n    if ((level & 1) == 0)\n    {\n        _239 = _234.xy;\n    }\n    else\n    {\n        _239 = _234.zw;\n    }\n    vec2 _258 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _261 = fract(uv);\n    vec2 _276 = min(floor((_261 * _258) * vec2(0.0078125)), ceil(_258 * vec2(0.0078125)) - vec2(1.0));\n    int _292 = (int(_239.x) + (int(_276.y) * int(_239.y))) + int(_276.x);\n    int param_1 = (_227 + 8) + (_292 >> 2);\n    vec4 _301 = fa_vt_texel(param_1);\n    int _304 = _292 & 3;\n    float _308;\n    if (_304 == 0)\n    {\n        _308 = _301.x;\n    }\n    else\n    {\n        float _316;\n        if (_304 == 1)\n        {\n            _316 = _301.y;\n        }\n        else\n        {\n            float _324;\n            if (_304 == 2)\n            {\n                _324 = _301.z;\n            }\n            else\n            {\n                _324 = _301.w;\n            }\n            _316 = _324;\n        }\n        _308 = _316;\n    }\n    float _338 = max(_308 - 1.0, 0.0);\n    float _343 = floor(_338 * 0.000244140625);\n    float _348 = _338 - (_343 * 4096.0);\n    float _353 = floor(_348 * 0.015625);\n    vec2 _369 = max(floor(info.yz * exp2(-_343)), vec2(1.0));\n    return vec4((((vec2(_348 - (_353 * 64.0), _353) * 136.0) + vec2(4.0)) + clamp((_261 * _369) - (min(floor(_276 * exp2(float(level) - _343)), ceil(_369 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _369 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _426 = dx * info.yz;\n    vec2 _431 = dy * info.yz;\n    float _435 = dot(_426, _426);\n    float _439 = dot(_431, _431);\n    float _461 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _472 = clamp((0.5 * log2(max(max(min(_435, _439), max(_435, _439) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _461);\n    float _475 = floor(_472);\n    weight = _472 - _475;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_475);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_475 + 1.0, _461));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _502 = dx * tap.zw;\n    vec2 _507 = dy * tap.zw;\n    float _515 = max(length(_502), length(_507)) * side;\n    float _519;\n    if (_515 > 4.0)\n    {\n        _519 = 4.0 / _515;\n    }\n    else\n    {\n        _519 = 1.0;\n    }\n    return vec4(_502 * _519, _507 * _519);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _561 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _567 = min(_561, vec2(128.0) - _561);\n    vec3 _582 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _591 = bvec3(min(_567.x, _567.y) < 2.0);\n    return vec4(vec3(_591.x ? vec3(0.0).x : _582.x, _591.y ? vec3(0.0).y : _582.y, _591.z ? vec3(0.0).z : _582.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _648 = fa_linear_to_srgb(param);\n        c = _648;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _656 = fa_srgb_to_linear(param_1);\n            c = _656;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _672 = dFdx(i.uv);\n    vec2 _676 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _672;\n        vec2 param_3 = _676;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _672;\n        vec2 param_9 = _676;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _726 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _672;\n        vec2 param_13 = _676;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _737 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _726.xy, _726.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _737.xy, _737.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _796 = fa_tex_fix(param_21, param_22);\n    vec4 _1932 = base_t;\n    _1932.x = _796.x;\n    _1932.y = _796.y;\n    _1932.z = _796.z;\n    base_t = _1932;\n    vec4 _811 = (_1932 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1870 = i.world_normal;\n    vec2 _1893 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _833 = dFdx(i.uv);\n        vec2 _837 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _833;\n            vec2 param_26 = _837;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _833;\n            vec2 param_32 = _837;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _876 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _833;\n            vec2 param_36 = _837;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _887 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _876.xy, _876.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _887.xy, _887.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _946 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_946 * 2.0) - vec3(1.0);\n        bool _953 = fa_mesh_fs_params[58].w > 0.5;\n        bool _960;\n        if (_953)\n        {\n            _960 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _960 = _953;\n        }\n        if (_960)\n        {\n            _1893 = m.xy;\n        }\n        else\n        {\n            vec3 _969 = m;\n            vec2 _971 = _969.xy * fa_mesh_fs_params[6].x;\n            vec3 _1941 = _969;\n            _1941.x = _971.x;\n            _1941.y = _971.y;\n            m = _1941;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1941;\n            _1870 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _985 = dFdx(i.uv);\n    vec2 _989 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _985;\n        vec2 param_51 = _989;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _985;\n        vec2 param_57 = _989;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1028 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _985;\n        vec2 param_61 = _989;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1039 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1028.xy, _1028.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1039.xy, _1039.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1097 = fa_tex_fix(param_69, param_70);\n    vec4 _1945 = mrt;\n    _1945.x = _1097.x;\n    _1945.y = _1097.y;\n    _1945.z = _1097.z;\n    mrt = _1945;\n    vec2 _1123 = dFdx(i.uv);\n    vec2 _1127 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1123;\n        vec2 param_74 = _1127;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1123;\n        vec2 param_80 = _1127;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1166 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1123;\n        vec2 param_84 = _1127;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1177 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1166.xy, _1166.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1177.xy, _1177.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1237 = fa_tex_fix(param_92, param_93);\n    vec2 _1249 = dFdx(i.uv);\n    vec2 _1253 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1249;\n        vec2 param_97 = _1253;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1249;\n        vec2 param_103 = _1253;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1292 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1249;\n        vec2 param_107 = _1253;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1303 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1292.xy, _1292.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1303.xy, _1303.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1374 = fa_tex_fix(param_115, param_116);\n    float _1875 = fa_mesh_fs_params[20].x;\n    float _1876 = fa_mesh_fs_params[20].y;\n    float _1879 = fa_mesh_fs_params[20].z;\n    float _1878 = fa_mesh_fs_params[21].w;\n    float _1881 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1875 *= _1237.y;\n            _1876 *= _1237.z;\n            _1878 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1879 *= mrt.x;\n            _1881 *= mrt.w;\n        }\n    }\n    return Surface(_811.xyz, _811.w, _1870, clamp(fa_mesh_fs_params[5].x * _1097.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1097.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1237.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1374), _1875, _1876, fa_mesh_fs_params[21].xyz, _1878, _1879, fa_mesh_fs_params[20].w, _1881, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1893);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.alpha = texture(mask_mask_smp, i.uv * 2.0).x;\n}\n\nfloat fa_shadow_hash3(inout vec3 p)\n{\n    p = fract(p * 0.103100001811981201171875);\n    p += vec3(dot(p, p.zyx + vec3(31.31999969482421875)));\n    return fract((p.x + p.y) * p.z);\n}\n\nfloat fa_shadow_threshold()\n{\n    vec3 _1533 = dFdx(fa_hash_pos);\n    vec3 _1536 = dFdy(fa_hash_pos);\n    float _1541 = log2(max(max(length(_1533), length(_1536)), 9.9999999747524270787835121154785e-07));\n    float _1544 = fract(_1541);\n    vec3 _1553 = fa_hash_pos * exp2(-floor(_1541));\n    vec3 param = floor(_1553 + vec3(0.37000000476837158203125));\n    float _1559 = fa_shadow_hash3(param);\n    vec3 param_1 = floor((_1553 * 0.5) + vec3(0.37000000476837158203125));\n    float _1568 = fa_shadow_hash3(param_1);\n    float _1570 = mix(_1559, _1568, _1544);\n    float _1577 = clamp(min(_1544, 1.0 - _1544), 9.9999997473787516355514526367188e-05, 0.5);\n    if (_1570 < _1577)\n    {\n        return (_1570 * _1570) / ((2.0 * _1577) * (1.0 - _1577));\n    }\n    float _1595 = 1.0 - _1577;\n    if (_1570 < _1595)\n    {\n        return (_1570 - (0.5 * _1577)) / _1595;\n    }\n    float _1608 = 1.0 - _1570;\n    return 1.0 - ((_1608 * _1608) / ((2.0 * _1577) * _1595));\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    vec3 _1741 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1741 = -_1741;\n    }\n    bool _1657 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1667;\n    if (_1657)\n    {\n        _1667 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1667 = _1657;\n    }\n    vec4 _1668;\n    if (_1667)\n    {\n        _1668 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1668 = fa_mesh_fs_params[0];\n    }\n    vec3 _1681 = normalize(_1668.xyz - fa_world_pos);\n    SurfaceInput param = SurfaceInput(fa_world_pos, _1741, fa_world_tangent, fa_uv, fa_vertex_color, _1681, gl_FrontFacing);\n    Surface _1686 = fa_standard_surface(param);\n    float _1764 = _1686.alpha;\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1741, fa_world_tangent, fa_uv, fa_vertex_color, _1681, gl_FrontFacing);\n    Surface param_2 = _1686;\n    surface(param_1, param_2);\n    _1764 = param_2.alpha;\n    float threshold = fa_material[0].x;\n    float _1700 = fa_shadow_threshold();\n    if (fa_mesh_fs_params[22].w > 1.5)\n    {\n        threshold += ((((_1700 * 0.99800002574920654296875) + (-0.499000012874603271484375)) * 2.0) * min(fa_material[0].x, 1.0 - fa_material[0].x));\n    }\n    if (_1764 < threshold)\n    {\n        discard;\n    }\n    fa_frag_color = vec4(gl_FragCoord.z, 0.0, 0.0, 1.0);\n}\n\n",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_1696",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_1696",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_1696",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_683",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
            "inst_name": "_1696",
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
