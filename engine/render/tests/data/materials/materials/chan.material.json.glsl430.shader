{
  "format": "factoria.shader/1",
  "engine": "0.81.0",
  "template": "dc56803b60578d3063d7b5cbffa18f395ed5eb28e9797dc9c5f6ff3584c12019",
  "slang": "glsl430",
  "params": [],
  "textures": [],
  "vertexAttributes": [
    "color1",
    "uv1"
  ],
  "programs": {
    "mesh": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _144 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_144 >> 16) & 255), float((_144 >> 8) & 255), float(_144 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _203 = cross(model[1].xyz, model[2].xyz);\n    float _207 = (dot(model[0].xyz, _203) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_203 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _207, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _207), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _71 = fa_mesh_vs_params[11].x > 0.0;\n    bool _78;\n    if (_71)\n    {\n        _78 = p.w > 0.0;\n    }\n    else\n    {\n        _78 = _71;\n    }\n    if (_78)\n    {\n        vec2 _92 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _93 = p;\n        float _96 = p.w;\n        float _107 = p.w;\n        vec2 _108 = (floor(((_93.xy / vec2(_96)) * _92) + vec2(0.5)) / _92) * _107;\n        p.x = _108.x;\n        p.y = _108.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _120;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _120 = uv * p.w;\n    }\n    else\n    {\n        _120 = uv;\n    }\n    return _120;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _290 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _451 = _290.uv;\n    VertexData param_6 = _290;\n    vertex(param_6);\n    _451 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _321 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _321;\n    vec4 param_7 = _321;\n    vec4 _324 = fa_retro_snap(param_7);\n    clip = _324;\n    vec2 param_8 = _451;\n    vec4 param_9 = _324;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    fa_shade_vertex(param, param_1, param_2, param_3, param_4, param_5);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct LightSample\n{\n    vec3 direction;\n    vec3 color;\n    float attenuation;\n    float shadow;\n    float _distance;\n    int type;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nstruct FaLayers\n{\n    bool on;\n    float f90;\n    float keep;\n    float base_scale;\n    float coat;\n    float coat_rough;\n    float coat_alpha;\n    float coat_a2;\n    vec3 nc;\n    float coat_ndv;\n    bool sheen_on;\n    vec3 sheen;\n    float sheen_rough;\n    float sheen_alpha;\n    float sheen_scale;\n    float sheen_e;\n    float aniso;\n    vec3 t;\n    vec3 b;\n    float at;\n    float ab;\n    bool hair_on;\n    float hair;\n    vec3 ht;\n    float hair_shift;\n    float hair_shift2;\n    vec3 hair_color2;\n    float hair_wrap;\n};\n\nconst float _7484[63] = float[](1.0, 1.0, 1.0, 0.4790000021457672119140625, 0.11699999868869781494140625, 0.01200000010430812835693359375, 0.0, 0.0, 0.0, 1.0, 1.0, 1.0, 0.578000009059906005859375, 0.19300000369548797607421875, 0.0350000001490116119384765625, 0.0030000000260770320892333984375, 0.0, 0.0, 1.0, 1.0, 1.0, 0.6740000247955322265625, 0.3459999859333038330078125, 0.1319999992847442626953125, 0.032999999821186065673828125, 0.0040000001899898052215576171875, 0.0, 0.971000015735626220703125, 0.954999983310699462890625, 0.828999996185302734375, 0.63999998569488525390625, 0.42599999904632568359375, 0.24500000476837158203125, 0.115000002086162567138671875, 0.037000000476837158203125, 0.0030000000260770320892333984375, 0.7469999790191650390625, 0.737999975681304931640625, 0.670000016689300537109375, 0.563000023365020751953125, 0.4309999942779541015625, 0.3039999902248382568359375, 0.1940000057220458984375, 0.1019999980926513671875, 0.0309999994933605194091796875, 0.614000022411346435546875, 0.609000027179718017578125, 0.566999971866607666015625, 0.499000012874603271484375, 0.412000000476837158203125, 0.32400000095367431640625, 0.240999996662139892578125, 0.162000000476837158203125, 0.087999999523162841796875, 0.538999974727630615234375, 0.535000026226043701171875, 0.505999982357025146484375, 0.4569999873638153076171875, 0.393999993801116943359375, 0.328999996185302734375, 0.2660000026226043701171875, 0.203999996185302734375, 0.14200000464916229248046875);\n\nuniform vec4 fa_mesh_fs_params[75];\nuniform vec4 fa_shadows[47];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\nlayout(binding = 6) uniform sampler2D fa_decal_tex_fa_env_smp;\nlayout(binding = 7) uniform sampler2D fa_probe_atlas_fa_env_smp;\nlayout(binding = 8) uniform sampler2D fa_lightmap_fa_env_smp;\nlayout(binding = 9) uniform sampler2D fa_light_atlas_fa_env_smp;\nlayout(binding = 10) uniform sampler2D fa_screen_tex_fa_shadow_smp;\nlayout(binding = 11) uniform sampler2D fa_shadow_tex_fa_shadow_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 5) in vec3 fa_lm;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 0) out vec4 fa_frag_color;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_shadow_rmax;\nfloat fa_shadow_want;\nint fa_vsm_level;\nfloat fa_vsm_fresh;\nfloat fa_rt_slope;\nvec3 fa_rt_tint;\nivec2 fa_rt_tap_px;\nivec2 fa_rt_many_px;\nfloat fa_rt_many_err;\nfloat fa_footprint;\nvec3 fa_light_tint;\nbool fa_light_is_area;\nint fa_cl_ndir;\nint fa_cl_slot;\nint fa_cl_local;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _11150;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _11150 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _11150 = uv;\n    }\n    return _11150;\n}\n\nvec4 fa_light_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_cluster_texel(vec3 world_pos)\n{\n    bool _2351 = fa_mesh_fs_params[19].x < 0.0;\n    bool _2358;\n    if (!_2351)\n    {\n        _2358 = fa_mesh_fs_params[19].w < 1.0;\n    }\n    else\n    {\n        _2358 = _2351;\n    }\n    bool _2366;\n    if (!_2358)\n    {\n        _2366 = fa_mesh_fs_params[18].x < 1.0;\n    }\n    else\n    {\n        _2366 = _2358;\n    }\n    bool _2373;\n    if (!_2366)\n    {\n        _2373 = fa_mesh_fs_params[18].y < 1.0;\n    }\n    else\n    {\n        _2373 = _2366;\n    }\n    bool _2380;\n    if (!_2373)\n    {\n        _2380 = fa_mesh_fs_params[19].y < 1.0;\n    }\n    else\n    {\n        _2380 = _2373;\n    }\n    if (_2380)\n    {\n        return vec4(0.0);\n    }\n    vec4 _2389 = vec4(world_pos, 1.0);\n    float _2395 = dot(fa_mesh_fs_params[16], _2389);\n    if (!(_2395 > 9.9999999747524270787835121154785e-07))\n    {\n        return vec4(0.0);\n    }\n    vec2 _2417 = vec2(dot(fa_mesh_fs_params[14], _2389), dot(fa_mesh_fs_params[15], _2389)) / vec2(_2395);\n    int _2421 = int(fa_mesh_fs_params[18].x);\n    int _2425 = int(fa_mesh_fs_params[18].y);\n    int param = (int(fa_mesh_fs_params[19].x) + (((clamp(int(floor(log2(max(dot(fa_mesh_fs_params[17].xyz, world_pos) + fa_mesh_fs_params[17].w, fa_mesh_fs_params[18].w) / fa_mesh_fs_params[18].w) * fa_mesh_fs_params[18].z)), 0, int(fa_mesh_fs_params[19].y) - 1) * _2425) + clamp(int(floor(((_2417.y * 0.5) + 0.5) * fa_mesh_fs_params[18].y)), 0, _2425 - 1)) * _2421)) + clamp(int(floor(((_2417.x * 0.5) + 0.5) * fa_mesh_fs_params[18].x)), 0, _2421 - 1);\n    return fa_light_texel(param);\n}\n\nivec2 fa_cluster_lookup(vec3 world_pos)\n{\n    vec3 param = world_pos;\n    vec4 _2501 = fa_cluster_texel(param);\n    return ivec2(int(_2501.x), int(_2501.y));\n}\n\nvoid fa_cluster_begin(vec3 world_pos)\n{\n    float _9466 = dot(fa_mesh_fs_params[29].xyz, world_pos) + fa_mesh_fs_params[29].w;\n    float _9469 = fwidth(_9466);\n    bool _9472 = fa_mesh_fs_params[25].y > 0.5;\n    bool _9479;\n    if (!_9472)\n    {\n        _9479 = fa_mesh_fs_params[25].w > 0.5;\n    }\n    else\n    {\n        _9479 = _9472;\n    }\n    if (_9479)\n    {\n        fa_rt_slope = min(1.5 * _9469, 0.100000001490116119384765625 * _9466);\n    }\n    fa_cl_ndir = int(fa_mesh_fs_params[19].z);\n    vec3 param = world_pos;\n    ivec2 _9494 = fa_cluster_lookup(param);\n    fa_cl_slot = _9494.x;\n    fa_cl_local = _9494.y;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _10729;\n    if (info.x < 0.0)\n    {\n        _10729 = (-1.0) - info.x;\n    }\n    else\n    {\n        _10729 = info.x;\n    }\n    int _10740 = int(_10729);\n    int param = _10740 + (level >> 1);\n    vec4 _10747 = fa_vt_texel(param);\n    vec2 _10752;\n    if ((level & 1) == 0)\n    {\n        _10752 = _10747.xy;\n    }\n    else\n    {\n        _10752 = _10747.zw;\n    }\n    vec2 _10770 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _10773 = fract(uv);\n    vec2 _10787 = min(floor((_10773 * _10770) * vec2(0.0078125)), ceil(_10770 * vec2(0.0078125)) - vec2(1.0));\n    int _10803 = (int(_10752.x) + (int(_10787.y) * int(_10752.y))) + int(_10787.x);\n    int param_1 = (_10740 + 8) + (_10803 >> 2);\n    vec4 _10811 = fa_vt_texel(param_1);\n    int _10814 = _10803 & 3;\n    float _10818;\n    if (_10814 == 0)\n    {\n        _10818 = _10811.x;\n    }\n    else\n    {\n        float _10826;\n        if (_10814 == 1)\n        {\n            _10826 = _10811.y;\n        }\n        else\n        {\n            float _10834;\n            if (_10814 == 2)\n            {\n                _10834 = _10811.z;\n            }\n            else\n            {\n                _10834 = _10811.w;\n            }\n            _10826 = _10834;\n        }\n        _10818 = _10826;\n    }\n    float _10848 = max(_10818 - 1.0, 0.0);\n    float _10852 = floor(_10848 * 0.000244140625);\n    float _10857 = _10848 - (_10852 * 4096.0);\n    float _10861 = floor(_10857 * 0.015625);\n    vec2 _10877 = max(floor(info.yz * exp2(-_10852)), vec2(1.0));\n    return vec4((((vec2(_10857 - (_10861 * 64.0), _10861) * 136.0) + vec2(4.0)) + clamp((_10773 * _10877) - (min(floor(_10787 * exp2(float(level) - _10852)), ceil(_10877 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _10877 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _10930 = dx * info.yz;\n    vec2 _10935 = dy * info.yz;\n    float _10939 = dot(_10930, _10930);\n    float _10943 = dot(_10935, _10935);\n    float _10964 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _10973 = clamp((0.5 * log2(max(max(min(_10939, _10943), max(_10939, _10943) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _10964);\n    float _10976 = floor(_10973);\n    weight = _10973 - _10976;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_10976);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_10976 + 1.0, _10964));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _11003 = dx * tap.zw;\n    vec2 _11008 = dy * tap.zw;\n    float _11016 = max(length(_11003), length(_11008)) * side;\n    float _11020;\n    if (_11016 > 4.0)\n    {\n        _11020 = 4.0 / _11016;\n    }\n    else\n    {\n        _11020 = 1.0;\n    }\n    return vec4(_11003 * _11020, _11008 * _11020);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _11062 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _11068 = min(_11062, vec2(128.0) - _11062);\n    vec3 _11081 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _11089 = bvec3(min(_11068.x, _11068.y) < 2.0);\n    return vec4(vec3(_11089.x ? vec3(0.0).x : _11081.x, _11089.y ? vec3(0.0).y : _11081.y, _11089.z ? vec3(0.0).z : _11081.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _11134 = fa_linear_to_srgb(param);\n        c = _11134;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _11142 = fa_srgb_to_linear(param_1);\n            c = _11142;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _1089;\n    if (i.front_facing)\n    {\n        _1089 = i.world_normal;\n    }\n    else\n    {\n        _1089 = -i.world_normal;\n    }\n    vec3 _1112 = normalize(i.world_tangent.xyz - (_1089 * dot(_1089, i.world_tangent.xyz)));\n    vec3 _1135 = normalize(((_1112 * m.x) + ((cross(_1089, _1112) * i.world_tangent.w) * m.y)) + (_1089 * m.z));\n    vec3 _1138;\n    if (i.front_facing)\n    {\n        _1138 = _1135;\n    }\n    else\n    {\n        _1138 = -_1135;\n    }\n    return _1138;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _11279 = dFdx(i.uv);\n    vec2 _11283 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _11279;\n        vec2 param_3 = _11283;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _11279;\n        vec2 param_9 = _11283;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _11323 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _11279;\n        vec2 param_13 = _11283;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _11334 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _11323.xy, _11323.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _11334.xy, _11334.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _11393 = fa_tex_fix(param_21, param_22);\n    vec4 _17503 = base_t;\n    _17503.x = _11393.x;\n    _17503.y = _11393.y;\n    _17503.z = _11393.z;\n    base_t = _17503;\n    vec4 _11407 = (_17503 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _17134 = i.world_normal;\n    vec2 _17157 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _11427 = dFdx(i.uv);\n        vec2 _11431 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _11427;\n            vec2 param_26 = _11431;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _11427;\n            vec2 param_32 = _11431;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _11470 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _11427;\n            vec2 param_36 = _11431;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _11481 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _11470.xy, _11470.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _11481.xy, _11481.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _11540 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_11540 * 2.0) - vec3(1.0);\n        bool _11547 = fa_mesh_fs_params[58].w > 0.5;\n        bool _11554;\n        if (_11547)\n        {\n            _11554 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _11554 = _11547;\n        }\n        if (_11554)\n        {\n            _17157 = m.xy;\n        }\n        else\n        {\n            vec3 _11563 = m;\n            vec2 _11565 = _11563.xy * fa_mesh_fs_params[6].x;\n            vec3 _17512 = _11563;\n            _17512.x = _11565.x;\n            _17512.y = _11565.y;\n            m = _17512;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _17512;\n            _17134 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _11579 = dFdx(i.uv);\n    vec2 _11583 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _11579;\n        vec2 param_51 = _11583;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _11579;\n        vec2 param_57 = _11583;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _11622 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _11579;\n        vec2 param_61 = _11583;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _11633 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _11622.xy, _11622.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _11633.xy, _11633.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _11691 = fa_tex_fix(param_69, param_70);\n    vec4 _17516 = mrt;\n    _17516.x = _11691.x;\n    _17516.y = _11691.y;\n    _17516.z = _11691.z;\n    mrt = _17516;\n    vec2 _11715 = dFdx(i.uv);\n    vec2 _11719 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _11715;\n        vec2 param_74 = _11719;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _11715;\n        vec2 param_80 = _11719;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _11758 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _11715;\n        vec2 param_84 = _11719;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _11769 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _11758.xy, _11758.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _11769.xy, _11769.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _11828 = fa_tex_fix(param_92, param_93);\n    vec2 _11840 = dFdx(i.uv);\n    vec2 _11844 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _11840;\n        vec2 param_97 = _11844;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _11840;\n        vec2 param_103 = _11844;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _11883 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _11840;\n        vec2 param_107 = _11844;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _11894 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _11883.xy, _11883.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _11894.xy, _11894.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _11964 = fa_tex_fix(param_115, param_116);\n    float _17139 = fa_mesh_fs_params[20].x;\n    float _17140 = fa_mesh_fs_params[20].y;\n    float _17143 = fa_mesh_fs_params[20].z;\n    float _17142 = fa_mesh_fs_params[21].w;\n    float _17145 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _17139 *= _11828.y;\n            _17140 *= _11828.z;\n            _17142 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _17143 *= mrt.x;\n            _17145 *= mrt.w;\n        }\n    }\n    return Surface(_11407.xyz, _11407.w, _17134, clamp(fa_mesh_fs_params[5].x * _11691.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _11691.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_11828.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _11964), _17139, _17140, fa_mesh_fs_params[21].xyz, _17142, _17143, fa_mesh_fs_params[20].w, _17145, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _17157);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvec4 fa_ground_page(vec4 g0, int base_levels, vec2 uv, int level)\n{\n    int param = base_levels + (level >> 1);\n    vec4 _14857 = fa_light_texel(param);\n    vec2 _14862;\n    if ((level & 1) == 0)\n    {\n        _14862 = _14857.xy;\n    }\n    else\n    {\n        _14862 = _14857.zw;\n    }\n    vec2 _14880 = max(floor(g0.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _14894 = min(floor((uv * _14880) * vec2(0.0078125)), ceil(_14880 * vec2(0.0078125)) - vec2(1.0));\n    int _14910 = (int(_14862.x) + (int(_14894.y) * int(_14862.y))) + int(_14894.x);\n    int param_1 = (base_levels + 8) + (_14910 >> 2);\n    vec4 _14918 = fa_light_texel(param_1);\n    int _14921 = _14910 & 3;\n    float _14925;\n    if (_14921 == 0)\n    {\n        _14925 = _14918.x;\n    }\n    else\n    {\n        float _14933;\n        if (_14921 == 1)\n        {\n            _14933 = _14918.y;\n        }\n        else\n        {\n            float _14941;\n            if (_14921 == 2)\n            {\n                _14941 = _14918.z;\n            }\n            else\n            {\n                _14941 = _14918.w;\n            }\n            _14933 = _14941;\n        }\n        _14925 = _14933;\n    }\n    float _14955 = max(_14925 - 1.0, 0.0);\n    float _14959 = floor(_14955 * 0.000244140625);\n    float _14964 = _14955 - (_14959 * 4096.0);\n    float _14968 = floor(_14964 * 0.015625);\n    vec2 _14984 = max(floor(g0.yz * exp2(-_14959)), vec2(1.0));\n    return vec4(((vec2(_14964 - (_14968 * 64.0), _14968) * 136.0) + vec2(4.0)) + clamp((uv * _14984) - (min(floor(_14894 * exp2(float(level) - _14959)), ceil(_14984 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.0), vec2(131.0)), _14984);\n}\n\nvoid fa_ground_blend(vec3 world, inout Surface s)\n{\n    int _15031 = int(fa_mesh_fs_params[56].w + 0.5);\n    int param = _15031 - 1;\n    vec4 _15036 = fa_light_texel(param);\n    int param_1 = _15031;\n    vec4 _15041 = fa_light_texel(param_1);\n    int param_2 = _15031 + 1;\n    vec4 _15046 = fa_light_texel(param_2);\n    int param_3 = _15031 + 2;\n    vec4 _15051 = fa_light_texel(param_3);\n    int param_4 = _15031 + 3;\n    vec4 _15056 = fa_light_texel(param_4);\n    int param_5 = _15031 + 4;\n    vec4 _15061 = fa_light_texel(param_5);\n    vec4 _15067 = vec4(world, 1.0);\n    float _15074 = dot(_15041, _15067);\n    vec3 _15081 = dFdx(world);\n    vec3 _15084 = dFdy(world);\n    vec2 _15089 = _15056.xy;\n    vec2 _15092 = (vec3(dot(_15036, _15067), _15074, dot(_15046, _15067)).xz * _15089) + vec2(0.5);\n    bool _15096 = any(lessThan(_15092, vec2(0.0)));\n    bool _15103;\n    if (!_15096)\n    {\n        _15103 = any(greaterThan(_15092, vec2(1.0)));\n    }\n    else\n    {\n        _15103 = _15096;\n    }\n    if (_15103)\n    {\n        return;\n    }\n    vec3 _15109 = _15036.xyz;\n    vec3 _15113 = _15046.xyz;\n    vec2 _15121 = _15051.yz;\n    vec2 _15122 = (vec2(dot(_15109, _15081), dot(_15113, _15081)) * _15089) * _15121;\n    vec2 _15138 = (vec2(dot(_15109, _15084), dot(_15113, _15084)) * _15089) * _15121;\n    float _15142 = dot(_15122, _15122);\n    float _15146 = dot(_15138, _15138);\n    vec4 param_6 = _15051;\n    int param_7 = int(_15051.x + 0.5);\n    vec2 param_8 = _15092;\n    int param_9 = int(clamp((0.5 * log2(max(max(min(_15142, _15146), max(_15142, _15146) * 0.0625), 9.9999999392252902907785028219223e-09))) + 0.5, 0.0, _15056.z - 1.0));\n    vec4 _15179 = fa_ground_page(param_6, param_7, param_8, param_9);\n    vec2 _15184 = _15179.xy - vec2(0.5);\n    vec2 _15187 = floor(_15184);\n    ivec2 _15188 = ivec2(_15187);\n    vec2 _15199 = _15184 - _15187;\n    vec4 _15206 = texelFetch(fa_emissive_tex_fa_smp, _15188, 0);\n    vec4 _15214 = texelFetch(fa_emissive_tex_fa_smp, _15188 + ivec2(1, 0), 0);\n    vec4 _15222 = texelFetch(fa_emissive_tex_fa_smp, _15188 + ivec2(0, 1), 0);\n    vec4 _15230 = texelFetch(fa_emissive_tex_fa_smp, _15188 + ivec2(1), 0);\n    ivec2 _15237 = _15188 + ivec2(int(_15051.w + 0.5), 0);\n    vec4 _15239 = texelFetch(fa_emissive_tex_fa_smp, _15237, 0);\n    vec4 _15249 = texelFetch(fa_emissive_tex_fa_smp, _15237 + ivec2(1, 0), 0);\n    vec4 _15259 = texelFetch(fa_emissive_tex_fa_smp, _15237 + ivec2(0, 1), 0);\n    vec4 _15269 = texelFetch(fa_emissive_tex_fa_smp, _15237 + ivec2(1), 0);\n    float _15280 = ((_15206.w * 65280.0) + (_15239.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15289 = ((_15214.w * 65280.0) + (_15249.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15298 = ((_15222.w * 65280.0) + (_15259.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15307 = ((_15230.w * 65280.0) + (_15269.w * 255.0)) * 1.525902189314365386962890625e-05;\n    float _15314 = _15199.x;\n    float _15322 = _15199.y;\n    float _15325 = _15061.y;\n    float _15340 = 1.0 - smoothstep(0.0, fa_mesh_fs_params[60].w, (_15074 - (_15061.x + (mix(mix(_15280, _15289, _15314), mix(_15298, _15307, _15314), _15322) * _15325))) * _15061.z);\n    if (_15340 <= 0.0)\n    {\n        return;\n    }\n    vec4 _15351 = vec4(_15314);\n    vec4 _15361 = vec4(_15322);\n    vec4 _15362 = mix(mix(_15206, _15214, _15351), mix(_15222, _15230, _15351), _15361);\n    vec4 _15379 = mix(mix(_15239, _15249, _15351), mix(_15259, _15269, _15351), _15361);\n    vec2 _15389 = vec2(1.0) / max(_15089 * _15179.zw, vec2(9.9999999747524270787835121154785e-07));\n    vec2 _15427 = (_15379.xy * 2.0) - vec2(1.0);\n    vec3 _15447 = (normalize(vec3(-((mix(_15289 - _15280, _15307 - _15298, _15322) * _15325) / _15389.x), 1.0, -((mix(_15298 - _15280, _15307 - _15289, _15314) * _15325) / _15389.y))) * sqrt(max(1.0 - dot(_15427, _15427), 0.0))) + vec3(_15427.x, 0.0, _15427.y);\n    vec3 _15472;\n    if (_15056.w > 0.5)\n    {\n        vec3 param_10 = _15362.xyz;\n        float param_11 = 1.0;\n        vec3 _15479 = fa_tex_fix(param_10, param_11);\n        _15472 = _15479;\n    }\n    else\n    {\n        _15472 = _15362.xyz;\n    }\n    vec3 _15485 = vec3(_15340);\n    s.albedo = mix(s.albedo, _15472, _15485);\n    s.normal = normalize(mix(s.normal, normalize(((_15109 * _15447.x) + (_15041.xyz * _15447.y)) + (_15113 * _15447.z)), _15485));\n    s.roughness = mix(s.roughness, _15379.z, _15340);\n}\n\nvec4 fa_decal_tile(vec4 rect, vec2 uv, vec2 atlas, vec2 ddx, vec2 ddy)\n{\n    vec2 _2581 = rect.zw - rect.xy;\n    vec2 _2585 = _2581 * atlas;\n    vec2 _2589 = ddx * _2585;\n    vec2 _2593 = ddy * _2585;\n    return textureLod(fa_decal_tex_fa_env_smp, rect.xy + (clamp(uv, vec2(0.0), vec2(1.0)) * _2581), clamp(0.5 * log2(max(max(dot(_2589, _2589), dot(_2593, _2593)), 9.9999999392252902907785028219223e-09)), 0.0, 3.0));\n}\n\nvec3 fa_dc_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_dc_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvoid fa_apply_decals(vec3 world_pos, vec3 geo_normal, inout vec3 albedo, inout vec3 normal)\n{\n    bool _2626 = fa_mesh_fs_params[10].y < 0.5;\n    bool _2633;\n    if (!_2626)\n    {\n        _2633 = fa_mesh_fs_params[10].w < 0.5;\n    }\n    else\n    {\n        _2633 = _2626;\n    }\n    if (_2633)\n    {\n        return;\n    }\n    vec3 _2639 = dFdx(world_pos);\n    vec3 _2642 = dFdy(world_pos);\n    vec3 param = world_pos;\n    vec4 _2646 = fa_cluster_texel(param);\n    int _2650 = int(_2646.w);\n    if (_2650 < 1)\n    {\n        return;\n    }\n    int _2660 = int(fa_mesh_fs_params[10].y + 0.5);\n    int param_1 = _2660;\n    vec4 _2664 = fa_light_texel(param_1);\n    vec2 _2667 = _2664.yz;\n    int _2671 = int(_2664.w);\n    int param_2 = _2660 + 1;\n    vec4 _2676 = fa_light_texel(param_2);\n    float _2677 = _2676.x;\n    int _2683 = int(fa_mesh_fs_params[10].w + 0.5) - 1;\n    int _2687 = int(_2646.z);\n    vec3 _2952;\n    for (int k = 0; k < _2650; k++)\n    {\n        int _2700 = _2687 + k;\n        int param_3 = _2671 + (_2700 >> 2);\n        int _2717 = (_2660 + 2) + (int(fa_light_texel(param_3)[_2700 & 3]) * 7);\n        int param_4 = _2717 + 6;\n        vec4 _2722 = fa_light_texel(param_4);\n        if (((int(_2722.w + 0.5) >> _2683) & 1) == 0)\n        {\n            continue;\n        }\n        int param_5 = _2717;\n        vec4 _2737 = fa_light_texel(param_5);\n        int param_6 = _2717 + 1;\n        vec4 _2742 = fa_light_texel(param_6);\n        int param_7 = _2717 + 2;\n        vec4 _2747 = fa_light_texel(param_7);\n        vec3 _2750 = _2737.xyz;\n        float _2755 = dot(_2750, world_pos) + _2737.w;\n        vec3 _2757 = _2742.xyz;\n        float _2762 = dot(_2757, world_pos) + _2742.w;\n        vec3 _2764 = _2747.xyz;\n        float _2769 = dot(_2764, world_pos) + _2747.w;\n        bool _2774 = abs(_2755) > 0.5;\n        bool _2782;\n        if (!_2774)\n        {\n            _2782 = abs(_2762) > 0.5;\n        }\n        else\n        {\n            _2782 = _2774;\n        }\n        bool _2790;\n        if (!_2782)\n        {\n            _2790 = abs(_2769) > 0.5;\n        }\n        else\n        {\n            _2790 = _2782;\n        }\n        if (_2790)\n        {\n            continue;\n        }\n        float _2805 = clamp(dot(geo_normal, normalize(_2764)) * _2722.z, 0.0, 1.0);\n        if (_2805 <= 0.0)\n        {\n            continue;\n        }\n        float _2825 = (clamp((0.5 - abs(_2769)) * 10.0, 0.0, 1.0) * _2805) * _2722.x;\n        vec2 _2833 = vec2(_2755 + 0.5, 0.5 - _2762);\n        vec2 _2843 = vec2(dot(_2750, _2639), dot(_2757, _2639));\n        vec2 _2853 = vec2(dot(_2750, _2642), dot(_2757, _2642));\n        int param_8 = _2717 + 5;\n        vec4 _2858 = fa_light_texel(param_8);\n        int param_9 = _2717 + 3;\n        vec4 _2863 = fa_light_texel(param_9);\n        int param_10 = _2717 + 4;\n        vec4 _2868 = fa_light_texel(param_10);\n        float tex_a = 1.0;\n        vec3 col = _2858.xyz;\n        bool _2878 = _2863.z > _2863.x;\n        if (_2878)\n        {\n            vec4 param_11 = _2863;\n            vec2 param_12 = _2833;\n            vec2 param_13 = _2667;\n            vec2 param_14 = _2843;\n            vec2 param_15 = _2853;\n            vec4 tx = fa_decal_tile(param_11, param_12, param_13, param_14, param_15);\n            if ((_2677 > 0.5) && (_2677 < 1.5))\n            {\n                vec3 param_16 = tx.xyz;\n                vec3 _2904 = fa_dc_to_linear(param_16);\n                vec4 _17253 = tx;\n                _17253.x = _2904.x;\n                _17253.y = _2904.y;\n                _17253.z = _2904.z;\n                tx = _17253;\n            }\n            col *= tx.xyz;\n            tex_a = tx.w;\n        }\n        albedo = mix(albedo, col, vec3(clamp((_2825 * tex_a) * _2858.w, 0.0, 1.0)));\n        if (_2868.z > _2868.x)\n        {\n            vec4 param_17 = _2868;\n            vec2 param_18 = _2833;\n            vec2 param_19 = _2667;\n            vec2 param_20 = _2843;\n            vec2 param_21 = _2853;\n            vec4 _2948 = fa_decal_tile(param_17, param_18, param_19, param_20, param_21);\n            if (_2677 > 1.5)\n            {\n                vec3 param_22 = _2948.xyz;\n                vec3 _2958 = fa_dc_to_srgb(param_22);\n                _2952 = _2958;\n            }\n            else\n            {\n                _2952 = _2948.xyz;\n            }\n            vec3 _2967 = (_2952 * 2.0) - vec3(1.0);\n            vec2 _2972 = _2967.xy * _2722.y;\n            vec3 _2994 = (normalize(_2750) * _2972.x) + (normalize(_2757) * _2972.y);\n            vec3 _2997 = normalize(normal);\n            normal = normalize(mix(_2997, normalize((_2997 * max(_2967.z, 0.0500000007450580596923828125)) + (_2994 - (_2997 * dot(_2997, _2994)))), vec3(clamp(_2825 * (_2878 ? tex_a : 1.0), 0.0, 1.0))));\n        }\n    }\n}\n\nfloat fa_cover_cell(int ix, int iz, float y, int base, ivec2 org)\n{\n    bool _12293 = ix < org.x;\n    bool _12302;\n    if (!_12293)\n    {\n        _12302 = ix >= (org.x + 32);\n    }\n    else\n    {\n        _12302 = _12293;\n    }\n    bool _12310;\n    if (!_12302)\n    {\n        _12310 = iz < org.y;\n    }\n    else\n    {\n        _12310 = _12302;\n    }\n    bool _12319;\n    if (!_12310)\n    {\n        _12319 = iz >= (org.y + 32);\n    }\n    else\n    {\n        _12319 = _12310;\n    }\n    if (_12319)\n    {\n        return 0.0;\n    }\n    int _12329 = ((ix & 31) * 32) + (iz & 31);\n    int _12334 = base + (_12329 >> 2);\n    vec4 _12345 = texelFetch(fa_light_tex_fa_shadow_smp, ivec2(_12334 & 1023, _12334 >> 10), 0);\n    int _12348 = _12329 & 3;\n    float _12352;\n    if (_12348 == 0)\n    {\n        _12352 = _12345.x;\n    }\n    else\n    {\n        float _12360;\n        if (_12348 == 1)\n        {\n            _12360 = _12345.y;\n        }\n        else\n        {\n            float _12368;\n            if (_12348 == 2)\n            {\n                _12368 = _12345.z;\n            }\n            else\n            {\n                _12368 = _12345.w;\n            }\n            _12360 = _12368;\n        }\n        _12352 = _12360;\n    }\n    return float(y < (_12352 - 0.0500000007450580596923828125));\n}\n\nfloat fa_shelter(vec3 geo_n)\n{\n    if (fa_mesh_fs_params[68].x < 0.0)\n    {\n        return 0.0;\n    }\n    vec3 _12398 = fa_world_pos + (normalize(geo_n) * 0.300000011920928955078125);\n    vec2 _12403 = _12398.xz - vec2(0.5);\n    vec2 _12406 = floor(_12403);\n    vec2 _12410 = _12403 - _12406;\n    int _12414 = int(_12406.x);\n    int _12418 = int(_12406.y);\n    int _12422 = int(fa_mesh_fs_params[68].x);\n    ivec2 _12430 = ivec2(int(fa_mesh_fs_params[68].y), int(fa_mesh_fs_params[68].z));\n    int param = _12414;\n    int param_1 = _12418;\n    float _12438 = _12398.y;\n    float param_2 = _12438;\n    int param_3 = _12422;\n    ivec2 param_4 = _12430;\n    int _12446 = _12414 + 1;\n    int param_5 = _12446;\n    int param_6 = _12418;\n    float param_7 = _12438;\n    int param_8 = _12422;\n    ivec2 param_9 = _12430;\n    int _12460 = _12418 + 1;\n    int param_10 = _12414;\n    int param_11 = _12460;\n    float param_12 = _12438;\n    int param_13 = _12422;\n    ivec2 param_14 = _12430;\n    int param_15 = _12446;\n    int param_16 = _12460;\n    float param_17 = _12438;\n    int param_18 = _12422;\n    ivec2 param_19 = _12430;\n    float _12490 = _12410.x;\n    return smoothstep(0.25, 0.75, mix(mix(fa_cover_cell(param, param_1, param_2, param_3, param_4), fa_cover_cell(param_5, param_6, param_7, param_8, param_9), _12490), mix(fa_cover_cell(param_10, param_11, param_12, param_13, param_14), fa_cover_cell(param_15, param_16, param_17, param_18, param_19), _12490), _12410.y));\n}\n\nvec2 fa_weather_origin()\n{\n    return fa_mesh_fs_params[69].xy;\n}\n\nfloat fa_hash21(vec2 p)\n{\n    vec3 _12080 = fract(p.xyx * 0.103100001811981201171875);\n    vec3 _12090 = _12080 + vec3(dot(_12080, _12080.yzx + vec3(33.3300018310546875)));\n    return fract((_12090.x + _12090.y) * _12090.z);\n}\n\nfloat fa_vnoise(vec2 p, float period)\n{\n    vec2 _12104 = floor(p);\n    vec2 _12107 = fract(p);\n    vec2 _12115 = (_12107 * _12107) * (vec2(3.0) - (_12107 * 2.0));\n    vec2 _12120 = mod(_12104, vec2(period));\n    vec2 _12127 = mod(_12104 + vec2(1.0), vec2(period));\n    vec2 param = _12120;\n    vec2 param_1 = vec2(_12127.x, _12120.y);\n    float _12139 = _12115.x;\n    vec2 param_2 = vec2(_12120.x, _12127.y);\n    vec2 param_3 = _12127;\n    return mix(mix(fa_hash21(param), fa_hash21(param_1), _12139), mix(fa_hash21(param_2), fa_hash21(param_3), _12139), _12115.y);\n}\n\nvec2 fa_ripples(vec2 xz, float rain, float footprint)\n{\n    float _12182 = 1.0 - smoothstep(0.022500000894069671630859375, 0.04500000178813934326171875, footprint * 3.0);\n    if (_12182 <= 0.0)\n    {\n        return vec2(0.0);\n    }\n    vec2 _12190 = xz * 3.0;\n    vec2 _12196 = mod(floor(_12190), vec2(3840.0));\n    vec2 param = _12196 + vec2(71.0);\n    if (fa_hash21(param) > (0.300000011920928955078125 + (0.699999988079071044921875 * rain)))\n    {\n        return vec2(0.0);\n    }\n    vec2 _12214 = fract(_12190) - vec2(0.5);\n    vec2 param_1 = _12196 + vec2(3.0);\n    vec2 param_2 = _12196 + vec2(29.0);\n    vec2 _12232 = _12214 - ((vec2(fa_hash21(param_1), fa_hash21(param_2)) - vec2(0.5)) * 0.300000011920928955078125);\n    vec2 param_3 = _12196 + vec2(17.0);\n    float _12244 = fract((fa_mesh_fs_params[13].x * 0.75) + fa_hash21(param_3));\n    float _12247 = length(_12232);\n    float _12252 = _12247 - (_12244 * 0.3499999940395355224609375);\n    return (_12232 / vec2(max(_12247, 9.9999997473787516355514526367188e-05))) * ((sin(_12252 * 70.0) * (((1.0 - _12244) * (1.0 - smoothstep(0.0, 0.14000000059604644775390625, abs(_12252)))) * smoothstep(0.0, 0.1500000059604644775390625, 0.5 - max(abs(_12214.x), abs(_12214.y))))) * _12182);\n}\n\nvoid fa_apply_weather(inout Surface s, vec3 geo_n)\n{\n    float _12506 = clamp(fa_mesh_fs_params[61].x, 0.0, 1.0);\n    float wet = _12506;\n    float _12510 = clamp(fa_mesh_fs_params[61].y, 0.0, 1.0);\n    float snow = _12510;\n    float _12514 = clamp(fa_mesh_fs_params[61].w, 0.0, 1.0);\n    float pud = _12514;\n    if (((_12506 <= 0.0) && (_12510 <= 0.0)) && (_12514 <= 0.0))\n    {\n        return;\n    }\n    vec3 param = geo_n;\n    float _12532 = 1.0 - fa_shelter(param);\n    float _12534 = wet;\n    float _12535 = _12534 * _12532;\n    wet = _12535;\n    float _12537 = snow;\n    float _12538 = _12537 * _12532;\n    snow = _12538;\n    float _12540 = pud;\n    float _12541 = _12540 * _12532;\n    pud = _12541;\n    if (((_12535 <= 0.0) && (_12538 <= 0.0)) && (_12541 <= 0.0))\n    {\n        return;\n    }\n    vec3 _12556 = s.normal;\n    float _12560 = snow * smoothstep(0.3499999940395355224609375, 0.75, normalize(_12556).y);\n    float _12563 = s.metallic;\n    float _12565 = 1.0 - clamp(_12563, 0.0, 1.0);\n    float _12569 = 1.0 - _12560;\n    float _12570 = wet * _12569;\n    s.albedo *= (1.0 - ((0.4000000059604644775390625 * _12570) * _12565));\n    s.roughness = mix(s.roughness, min(s.roughness, 0.25), _12570);\n    float _12593 = (0.300000011920928955078125 * _12570) * _12565;\n    if (_12593 > s.clearcoat)\n    {\n        s.clearcoat = _12593;\n        s.clearcoat_roughness = 0.100000001490116119384765625;\n    }\n    float _12606;\n    if (pud > 0.0)\n    {\n        _12606 = smoothstep(0.930000007152557373046875, 0.98500001430511474609375, geo_n.y);\n    }\n    else\n    {\n        _12606 = 0.0;\n    }\n    if (_12606 > 0.0)\n    {\n        vec2 _12624 = fa_world_pos.xz + fa_weather_origin();\n        vec2 param_1 = _12624 * 0.4000000059604644775390625;\n        float param_2 = 512.0;\n        vec2 param_3 = (_12624 * 1.2999999523162841796875) + vec2(7.099999904632568359375);\n        float param_4 = 1664.0;\n        float _12656 = (smoothstep(0.0, 0.07999999821186065673828125, (pud * 0.5) - smoothstep(0.25, 0.75, (fa_vnoise(param_1, param_2) * 0.64999997615814208984375) + (fa_vnoise(param_3, param_4) * 0.3499999940395355224609375))) * _12606) * _12569;\n        if (_12656 > 0.0)\n        {\n            vec3 n = mix(s.normal, vec3(0.0, 1.0, 0.0), vec3(_12656));\n            float _12671 = clamp(fa_mesh_fs_params[62].x, 0.0, 1.0);\n            if (_12671 > 0.0)\n            {\n                vec2 param_5 = _12624;\n                float param_6 = _12671;\n                float param_7 = fa_footprint;\n                vec2 _12683 = fa_ripples(param_5, param_6, param_7);\n                n += (vec3(_12683.x, 0.0, _12683.y) * _12656);\n            }\n            s.normal = normalize(n);\n            s.albedo *= (1.0 - (0.449999988079071044921875 * _12656));\n            s.metallic *= (1.0 - _12656);\n            s.roughness = mix(s.roughness, 0.0199999995529651641845703125, _12656);\n            s.clearcoat_roughness = mix(s.clearcoat_roughness, 0.02999999932944774627685546875, _12656);\n            s.clearcoat = max(s.clearcoat, _12656);\n        }\n    }\n    s.albedo = mix(s.albedo, vec3((fa_mesh_fs_params[55].z > 0.5) ? 0.85000002384185791015625 : 0.920000016689300537109375), vec3(_12560 * 0.949999988079071044921875));\n    s.metallic *= _12569;\n    s.roughness = mix(s.roughness, 0.89999997615814208984375, _12560);\n    s.clearcoat *= _12569;\n}\n\nint fa_pv_find(int base, vec3 rel, vec3 dims, int rootLevel)\n{\n    float _13385 = float(3 << rootLevel);\n    float span = _13385;\n    vec3 _13391 = floor(rel / vec3(_13385));\n    bool _13394 = any(lessThan(_13391, vec3(0.0)));\n    bool _13402;\n    if (!_13394)\n    {\n        _13402 = any(greaterThanEqual(_13391, dims));\n    }\n    else\n    {\n        _13402 = _13394;\n    }\n    if (_13402)\n    {\n        return 0;\n    }\n    int _13422 = int((_13391.x + (dims.x * (_13391.y + (dims.y * _13391.z)))) + 0.5);\n    int param = base + (_13422 / 4);\n    int code = int(fa_light_texel(param)[_13422 & 3]);\n    vec3 org = _13391 * span;\n    int _13440 = rootLevel + 2;\n    for (int k = 0; (k < _13440) && (code > 0); k++)\n    {\n        float _13453 = span;\n        float _13454 = _13453 * 0.5;\n        span = _13454;\n        vec3 _13456 = org;\n        vec3 _13461 = step(_13456 + vec3(_13454), rel);\n        org = _13456 + (_13461 * _13454);\n        int _13479 = int(((_13461.x + (2.0 * _13461.y)) + (4.0 * _13461.z)) + 0.5);\n        int param_1 = (base + code) + (_13479 / 4);\n        code = int(fa_light_texel(param_1)[_13479 & 3]);\n    }\n    int _13496;\n    if (code < 0)\n    {\n        _13496 = -code;\n    }\n    else\n    {\n        _13496 = 0;\n    }\n    return _13496;\n}\n\nvec2 fa_atlas_size()\n{\n    return vec2(textureSize(fa_probe_atlas_fa_env_smp, 0));\n}\n\nvec4 fa_gi_fetch(vec2 texel)\n{\n    return textureLod(fa_probe_atlas_fa_env_smp, texel / fa_atlas_size(), 0.0);\n}\n\nvec2 fa_oct_encode(vec3 d)\n{\n    vec3 _6590 = d / vec3(max((abs(d.x) + abs(d.y)) + abs(d.z), 9.9999999600419720025001879548654e-13));\n    float _6593 = _6590.x;\n    float _6595 = _6590.z;\n    vec2 e = vec2(_6593, _6595);\n    if (_6590.y < 0.0)\n    {\n        e = vec2((1.0 - abs(_6595)) * ((_6593 < 0.0) ? (-1.0) : 1.0), (1.0 - abs(_6593)) * ((_6595 < 0.0) ? (-1.0) : 1.0));\n    }\n    return e;\n}\n\nvec4 fa_pv_volume(int region, int vol, vec3 n, vec3 v, out float spacing, out vec3 info)\n{\n    spacing = 0.0;\n    info = vec3(0.0);\n    int param = region + (5 * vol);\n    vec4 _13511 = fa_light_texel(param);\n    int param_1 = (region + (5 * vol)) + 1;\n    vec4 _13519 = fa_light_texel(param_1);\n    int param_2 = (region + (5 * vol)) + 2;\n    vec4 _13527 = fa_light_texel(param_2);\n    float _13531 = max(_13511.w, 9.9999997473787516355514526367188e-05);\n    vec3 _13539 = (fa_world_pos - _13511.xyz) / vec3(_13531);\n    int _13546 = region + int(_13527.x + 0.5);\n    int param_3 = _13546;\n    vec3 param_4 = _13539;\n    vec3 param_5 = _13519.xyz;\n    int param_6 = int(_13519.w + 0.5);\n    int _13560 = fa_pv_find(param_3, param_4, param_5, param_6);\n    if (_13560 == 0)\n    {\n        return vec4(0.0);\n    }\n    vec3 _13574 = _13539 + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * 0.20000000298023223876953125);\n    int _13578 = _13546 + _13560;\n    int param_7 = _13578;\n    vec4 _13580 = fa_light_texel(param_7);\n    bool _13584 = _13580.x < 0.0;\n    int _13587;\n    if (_13584)\n    {\n        _13587 = min(int(_13580.y + 0.5), 8);\n    }\n    else\n    {\n        _13587 = 1;\n    }\n    float _13601 = 0.3257350027561187744140625 * n.y;\n    float _13605 = 0.3257350027561187744140625 * n.z;\n    float _13609 = 0.3257350027561187744140625 * n.x;\n    float _13616 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _13623 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _13632 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _13639 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _13652 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float weights = 0.0;\n    float pulls = 0.0;\n    float reach = 0.0;\n    float strongest = 0.0;\n    int _13662 = 8 + int(_13527.w);\n    int _13674;\n    float _13830;\n    float _13843;\n    float _13857;\n    for (int i = 0; i < _13587; i++)\n    {\n        if (_13584)\n        {\n            int param_8 = (_13578 + 1) + (i / 4);\n            _13674 = int(fa_light_texel(param_8)[i & 3]);\n        }\n        else\n        {\n            _13674 = _13560;\n        }\n        vec4 brick = _13580;\n        if (_13584)\n        {\n            int param_9 = _13546 + _13674;\n            brick = fa_light_texel(param_9);\n        }\n        int _13707 = int(brick.x + 0.5);\n        int _13710 = _13707 & 15;\n        float _13714 = float(1 << _13710);\n        bool _13717 = !_13584;\n        bool _13723;\n        if (_13717)\n        {\n            _13723 = (_13707 & 16) != 0;\n        }\n        else\n        {\n            _13723 = _13717;\n        }\n        bool _13727 = (_13707 & 32) != 0;\n        vec3 spot = _13539;\n        float within = 1.0;\n        float pull = 1.0;\n        if (_13584)\n        {\n            vec3 _13736 = spot;\n            vec3 _13745 = clamp(_13736, brick.yzw, brick.yzw + vec3(3.0 * _13714));\n            float _13752 = 1.0 - (length(_13736 - _13745) / _13714);\n            within = _13752;\n            spot = _13745;\n            if (!(_13752 > 0.0))\n            {\n                continue;\n            }\n            float _13762 = 1.0 - within;\n            pull = within / max(_13762 * _13762, 1.0000000133514319600180897396058e-10);\n        }\n        else\n        {\n            spacing = _13531 * _13714;\n            info.x = float(_13710);\n        }\n        reach = max(reach, within);\n        pulls += pull;\n        vec3 _13789 = (spot - brick.yzw) / vec3(_13714);\n        vec3 _13792 = floor(_13789);\n        vec3 _13793 = clamp(_13792, vec3(0.0), vec3(2.0));\n        vec3 _13798 = clamp(_13789 - _13793, vec3(0.0), vec3(1.0));\n        vec3 here = vec3(0.0);\n        float total = 0.0;\n        float present = 0.0;\n        vec4 blocks = vec4(-1.0);\n        for (int k = 0; k < _13662; k++)\n        {\n            float _13816 = float(k & 1);\n            float _13820 = float((k >> 1) & 1);\n            float _13824 = float((k >> 2) & 1);\n            if (_13816 > 0.5)\n            {\n                _13830 = _13798.x;\n            }\n            else\n            {\n                _13830 = 1.0 - _13798.x;\n            }\n            if (_13820 > 0.5)\n            {\n                _13843 = _13798.y;\n            }\n            else\n            {\n                _13843 = 1.0 - _13798.y;\n            }\n            if (_13824 > 0.5)\n            {\n                _13857 = _13798.z;\n            }\n            else\n            {\n                _13857 = 1.0 - _13798.z;\n            }\n            float w = (_13830 * _13843) * _13857;\n            vec3 _13871 = _13793 + vec3(_13816, _13820, _13824);\n            int _13884 = int(((_13871.x + (4.0 * _13871.y)) + (16.0 * _13871.z)) + 0.5);\n            if ((k & 1) == 0)\n            {\n                int param_10 = ((_13546 + _13674) + 1) + (_13884 / 4);\n                blocks = fa_light_texel(param_10);\n            }\n            int _13904 = int(blocks[_13884 & 3]);\n            if (_13904 >= 0)\n            {\n                present += 0.125;\n            }\n            if ((!(w > 0.0)) || (_13904 < 0))\n            {\n                continue;\n            }\n            vec2 _13931 = vec2(float(_13904 % 102) * 10.0, 1024.0 + (float(_13904 / 102) * 11.0));\n            vec3 moved = vec3(0.0);\n            if (!_13727)\n            {\n                vec2 param_11 = _13931 + vec2(9.5, 10.5);\n                moved = fa_gi_fetch(param_11).xyz;\n            }\n            vec3 _13954 = ((_13574 - (brick.yzw + (_13871 * _13714))) * _13531) - moved;\n            float _13957 = length(_13954);\n            if (_13957 > 9.9999997473787516355514526367188e-05)\n            {\n                vec3 _13966 = _13954 / vec3(_13957);\n                float _13973 = max(9.9999997473787516355514526367188e-05, (1.0 - dot(_13966, n)) * 0.5);\n                w *= (_13973 * _13973);\n                if (!_13723)\n                {\n                    vec3 param_12 = _13966;\n                    vec2 param_13 = (_13931 + vec2(1.0)) + (((fa_oct_encode(param_12) * 0.5) + vec2(0.5)) * 8.0);\n                    vec4 _13994 = fa_gi_fetch(param_13);\n                    float _14001 = min(_13957 / _13527.y, 1.0);\n                    float _14004 = _13994.x;\n                    if (_14001 > _14004)\n                    {\n                        float _14017 = max(_13994.y - (_14004 * _14004), 0.0);\n                        float _14022 = _14001 - _14004;\n                        float _14031 = _14017 / max(_14017 + (_14022 * _14022), 9.9999999600419720025001879548654e-13);\n                        w *= ((_14031 * _14031) * _14031);\n                    }\n                }\n            }\n            if (!(w > 0.0))\n            {\n                continue;\n            }\n            vec2 param_14 = _13931 + vec2(0.5, 10.5);\n            vec4 _14051 = fa_gi_fetch(param_14);\n            vec2 param_15 = _13931 + vec2(1.5, 10.5);\n            vec4 _14056 = fa_gi_fetch(param_15);\n            vec2 param_16 = _13931 + vec2(2.5, 10.5);\n            vec4 _14061 = fa_gi_fetch(param_16);\n            vec2 param_17 = _13931 + vec2(3.5, 10.5);\n            vec4 _14066 = fa_gi_fetch(param_17);\n            vec2 param_18 = _13931 + vec2(4.5, 10.5);\n            vec4 _14071 = fa_gi_fetch(param_18);\n            vec2 param_19 = _13931 + vec2(5.5, 10.5);\n            vec4 _14076 = fa_gi_fetch(param_19);\n            vec2 param_20 = _13931 + vec2(6.5, 10.5);\n            here += ((((((((((_14051.xyz * 0.2820948064327239990234375) + (vec3(_14051.w, _14056.xy) * _13601)) + (vec3(_14056.zw, _14061.x) * _13605)) + (_14061.yzw * _13609)) + (_14066.xyz * _13616)) + (vec3(_14066.w, _14071.xy) * _13623)) + (vec3(_14071.zw, _14076.x) * _13632)) + (_14076.yzw * _13639)) + (fa_gi_fetch(param_20).xyz * _13652)) * w);\n            total += w;\n        }\n        if (!(total > 9.9999997473787516355514526367188e-06))\n        {\n            continue;\n        }\n        float _14167 = pull * smoothstep(0.0, 0.0199999995529651641845703125, total);\n        if (!(_14167 > 0.0))\n        {\n            continue;\n        }\n        acc += (here * (_14167 / total));\n        weights += _14167;\n        if (_13717 || (_14167 > strongest))\n        {\n            info.y = present;\n            info.z = mod(dot(_13792, vec3(1.0)), 2.0);\n        }\n        if (_13584 && (_14167 > strongest))\n        {\n            strongest = _14167;\n            spacing = _13531 * _13714;\n            info.x = float(_13710);\n        }\n    }\n    if (!(weights > 0.0))\n    {\n        return vec4(0.0);\n    }\n    return vec4(max(acc / vec3(weights), vec3(0.0)) * _13527.z, reach * (weights / pulls));\n}\n\nvoid fa_pv_sift(inout vec4 slot, inout float slotSpacing, inout vec4 one, inout float spacing, inout bool moving)\n{\n    bool _14241 = !moving;\n    bool _14248;\n    if (_14241)\n    {\n        _14248 = !(spacing < slotSpacing);\n    }\n    else\n    {\n        _14248 = _14241;\n    }\n    if (_14248)\n    {\n        return;\n    }\n    vec4 _14253 = slot;\n    float _14255 = slotSpacing;\n    slot = one;\n    slotSpacing = spacing;\n    one = _14253;\n    spacing = _14255;\n    moving = true;\n}\n\nvoid fa_pv_over(vec4 layer, inout vec3 acc, inout float left)\n{\n    float _14264 = left * layer.w;\n    bool _14267 = !(left > 0.001000000047497451305389404296875);\n    bool _14274;\n    if (!_14267)\n    {\n        _14274 = !(_14264 > 0.0);\n    }\n    else\n    {\n        _14274 = _14267;\n    }\n    if (_14274)\n    {\n        return;\n    }\n    acc += (layer.xyz * _14264);\n    left -= _14264;\n}\n\nvoid fa_pv_apply(vec3 n, vec3 v)\n{\n    int _14292 = int(fa_mesh_fs_params[54].x + 0.5);\n    int _14297 = int(fa_mesh_fs_params[54].y + 0.5);\n    vec4 f0 = vec4(0.0);\n    vec4 f1 = vec4(0.0);\n    vec4 f2 = vec4(0.0);\n    vec4 f3 = vec4(0.0);\n    vec4 f4 = vec4(0.0);\n    vec4 f5 = vec4(0.0);\n    vec4 f6 = vec4(0.0);\n    vec4 f7 = vec4(0.0);\n    float s0 = 1000000015047466219876688855040.0;\n    float s1 = 1000000015047466219876688855040.0;\n    float s2 = 1000000015047466219876688855040.0;\n    float s3 = 1000000015047466219876688855040.0;\n    float s4 = 1000000015047466219876688855040.0;\n    float s5 = 1000000015047466219876688855040.0;\n    float s6 = 1000000015047466219876688855040.0;\n    float s7 = 1000000015047466219876688855040.0;\n    float param_4;\n    vec3 param_5;\n    for (int i = 0; (i < _14297) && (i < 8); i++)\n    {\n        int param = _14292;\n        int param_1 = i;\n        vec3 param_2 = n;\n        vec3 param_3 = v;\n        vec4 _14339 = fa_pv_volume(param, param_1, param_2, param_3, param_4, param_5);\n        float spacing = param_4;\n        vec4 one = _14339;\n        if (!(_14339.w > 0.0))\n        {\n            continue;\n        }\n        if (spacing < s0)\n        {\n            fa_pv_info = param_5;\n        }\n        if (_14297 == 1)\n        {\n            f0 = one;\n            continue;\n        }\n        vec4 param_6 = f0;\n        float param_7 = s0;\n        vec4 param_8 = one;\n        float param_9 = spacing;\n        bool param_10 = false;\n        fa_pv_sift(param_6, param_7, param_8, param_9, param_10);\n        f0 = param_6;\n        s0 = param_7;\n        one = param_8;\n        spacing = param_9;\n        vec4 param_11 = f1;\n        float param_12 = s1;\n        vec4 param_13 = param_8;\n        float param_14 = param_9;\n        bool param_15 = param_10;\n        fa_pv_sift(param_11, param_12, param_13, param_14, param_15);\n        f1 = param_11;\n        s1 = param_12;\n        one = param_13;\n        spacing = param_14;\n        vec4 param_16 = f2;\n        float param_17 = s2;\n        vec4 param_18 = param_13;\n        float param_19 = param_14;\n        bool param_20 = param_15;\n        fa_pv_sift(param_16, param_17, param_18, param_19, param_20);\n        f2 = param_16;\n        s2 = param_17;\n        one = param_18;\n        spacing = param_19;\n        vec4 param_21 = f3;\n        float param_22 = s3;\n        vec4 param_23 = param_18;\n        float param_24 = param_19;\n        bool param_25 = param_20;\n        fa_pv_sift(param_21, param_22, param_23, param_24, param_25);\n        f3 = param_21;\n        s3 = param_22;\n        one = param_23;\n        spacing = param_24;\n        vec4 param_26 = f4;\n        float param_27 = s4;\n        vec4 param_28 = param_23;\n        float param_29 = param_24;\n        bool param_30 = param_25;\n        fa_pv_sift(param_26, param_27, param_28, param_29, param_30);\n        f4 = param_26;\n        s4 = param_27;\n        one = param_28;\n        spacing = param_29;\n        vec4 param_31 = f5;\n        float param_32 = s5;\n        vec4 param_33 = param_28;\n        float param_34 = param_29;\n        bool param_35 = param_30;\n        fa_pv_sift(param_31, param_32, param_33, param_34, param_35);\n        f5 = param_31;\n        s5 = param_32;\n        one = param_33;\n        spacing = param_34;\n        vec4 param_36 = f6;\n        float param_37 = s6;\n        vec4 param_38 = param_33;\n        float param_39 = param_34;\n        bool param_40 = param_35;\n        fa_pv_sift(param_36, param_37, param_38, param_39, param_40);\n        f6 = param_36;\n        s6 = param_37;\n        one = param_38;\n        spacing = param_39;\n        vec4 param_41 = f7;\n        float param_42 = s7;\n        vec4 param_43 = param_38;\n        float param_44 = param_39;\n        bool param_45 = param_40;\n        fa_pv_sift(param_41, param_42, param_43, param_44, param_45);\n        f7 = param_41;\n        s7 = param_42;\n        one = param_43;\n        spacing = param_44;\n    }\n    vec4 param_46 = f0;\n    vec3 param_47 = vec3(0.0);\n    float param_48 = 1.0;\n    fa_pv_over(param_46, param_47, param_48);\n    vec4 param_49 = f1;\n    vec3 param_50 = param_47;\n    float param_51 = param_48;\n    fa_pv_over(param_49, param_50, param_51);\n    vec4 param_52 = f2;\n    vec3 param_53 = param_50;\n    float param_54 = param_51;\n    fa_pv_over(param_52, param_53, param_54);\n    vec4 param_55 = f3;\n    vec3 param_56 = param_53;\n    float param_57 = param_54;\n    fa_pv_over(param_55, param_56, param_57);\n    vec4 param_58 = f4;\n    vec3 param_59 = param_56;\n    float param_60 = param_57;\n    fa_pv_over(param_58, param_59, param_60);\n    vec4 param_61 = f5;\n    vec3 param_62 = param_59;\n    float param_63 = param_60;\n    fa_pv_over(param_61, param_62, param_63);\n    vec4 param_64 = f6;\n    vec3 param_65 = param_62;\n    float param_66 = param_63;\n    fa_pv_over(param_64, param_65, param_66);\n    vec4 param_67 = f7;\n    vec3 param_68 = param_65;\n    float param_69 = param_66;\n    fa_pv_over(param_67, param_68, param_69);\n    fa_pv_light = param_68;\n    fa_pv_cover = 1.0 - param_69;\n}\n\nfloat fa_sheen_albedo(float ndv, float rough)\n{\n    float _7410 = min(sqrt(max(rough - 0.100000001490116119384765625, 0.0) * 1.111111164093017578125) * 6.0, 5.999000072479248046875);\n    float _7418 = min(sqrt(clamp(ndv, 0.0, 1.0)) * 8.0, 7.999000072479248046875);\n    int _7421 = int(_7410);\n    int _7424 = int(_7418);\n    float _7434 = _7418 - float(_7424);\n    int _7488 = (_7421 * 9) + _7424;\n    int _7508 = ((_7421 + 1) * 9) + _7424;\n    return mix(mix(_7484[_7488], _7484[_7488 + 1], _7434), mix(_7484[_7508], _7484[_7508 + 1], _7434), _7410 - float(_7421));\n}\n\nFaLayers fa_layers_setup(SurfaceInput i, Surface s, vec3 n, vec3 v, float metallic, float roughness, inout vec3 f0)\n{\n    bool _17043 = false;\n    float _17044 = 1.0;\n    float _17045 = 1.0;\n    float _17046 = 1.0;\n    float _17047 = 0.0;\n    float _17048 = 0.0;\n    float _17049 = 0.0;\n    float _17050 = 0.0;\n    float _17052 = 1.0;\n    bool _17053 = false;\n    vec3 _17054 = vec3(0.0);\n    float _17055 = 1.0;\n    float _17056 = 1.0;\n    float _17057 = 1.0;\n    float _17058 = 0.0;\n    float _17059 = 0.0;\n    vec3 _17060 = vec3(1.0, 0.0, 0.0);\n    vec3 _17061 = vec3(0.0, 0.0, 1.0);\n    float _17062 = 1.0;\n    float _17063 = 1.0;\n    bool _17064 = false;\n    float _17065 = 0.0;\n    vec3 _17066 = vec3(1.0, 0.0, 0.0);\n    float _17067 = 0.0;\n    float _17068 = 0.0;\n    vec3 _17069 = vec3(1.0);\n    float _17070 = 0.0;\n    float _7567 = clamp(s.specular, 0.0, 1.0);\n    float _7571 = clamp(s.ior, 1.0, 3.0);\n    bool _7576 = (_7567 != 1.0) || (_7571 != 1.5);\n    bool _7584;\n    if (!_7576)\n    {\n        _7584 = any(notEqual(s.specular_color, vec3(1.0)));\n    }\n    else\n    {\n        _7584 = _7576;\n    }\n    if (_7584)\n    {\n        float _7592 = (_7571 - 1.0) / (_7571 + 1.0);\n        f0 = mix(min(vec3(_7592 * _7592) * max(s.specular_color, vec3(0.0)), vec3(1.0)) * _7567, s.albedo, vec3(metallic));\n        _17044 = mix(_7567, 1.0, metallic);\n        _17043 = true;\n    }\n    float _7619 = clamp(s.clearcoat, 0.0, 1.0);\n    if (_7619 > 0.0)\n    {\n        float _7627 = clamp(s.clearcoat_roughness, 0.0500000007450580596923828125, 1.0);\n        _17047 = _7619;\n        _17048 = _7627;\n        float _7634 = _7627 * _7627;\n        _17049 = _7634;\n        _17050 = _7634 * _7634;\n        float _7646 = max(dot(i.world_normal, v), 9.9999997473787516355514526367188e-05);\n        _17052 = _7646;\n        _17045 = 1.0 - (_7619 * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - _7646, 0.0, 1.0), 5.0))));\n        _17043 = true;\n    }\n    vec3 _7665 = max(s.sheen_color, vec3(0.0));\n    float _7674 = max(_7665.x, max(_7665.y, _7665.z));\n    if (_7674 > 0.0)\n    {\n        float _7682 = clamp(s.sheen_roughness, 0.100000001490116119384765625, 1.0);\n        _17053 = true;\n        _17054 = _7665;\n        _17055 = _7682;\n        _17056 = _7682 * _7682;\n        float param = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n        float param_1 = _7682;\n        float _7699 = fa_sheen_albedo(param, param_1);\n        _17058 = _7699;\n        _17057 = 1.0 - min(_7674 * _7699, 1.0);\n        _17043 = true;\n    }\n    _17046 = _17045 * _17057;\n    float _7718 = clamp(s.anisotropy, -1.0, 1.0);\n    if (_7718 != 0.0)\n    {\n        vec3 _7733 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t = _7733;\n        if (dot(_7733, _7733) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7745 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t = cross(vec3(_7745.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7745.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7745.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7749 = t;\n        vec3 _7750 = normalize(_7749);\n        t = _7750;\n        vec3 _7775 = normalize((_7750 * cos(s.anisotropy_rotation)) + ((cross(n, _7750) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0)) * sin(s.anisotropy_rotation)));\n        _17060 = _7775;\n        _17061 = cross(n, _7775);\n        float _7785 = roughness * roughness;\n        float _7791 = mix(_7785, 1.0, _7718 * _7718);\n        bool _7793 = _7718 > 0.0;\n        _17062 = _7793 ? _7791 : _7785;\n        _17063 = _7793 ? _7785 : _7791;\n        _17059 = _7718;\n        _17043 = true;\n    }\n    float _7810 = clamp(s.hair, 0.0, 1.0);\n    if (_7810 > 0.0)\n    {\n        vec3 _7825 = i.world_tangent.xyz - (n * dot(n, i.world_tangent.xyz));\n        vec3 t_1 = _7825;\n        if (dot(_7825, _7825) < 9.9999999392252902907785028219223e-09)\n        {\n            bvec3 _7836 = bvec3(abs(n.y) < 0.9900000095367431640625);\n            t_1 = cross(vec3(_7836.x ? vec3(0.0, 1.0, 0.0).x : vec3(1.0, 0.0, 0.0).x, _7836.y ? vec3(0.0, 1.0, 0.0).y : vec3(1.0, 0.0, 0.0).y, _7836.z ? vec3(0.0, 1.0, 0.0).z : vec3(1.0, 0.0, 0.0).z), n);\n        }\n        vec3 _7840 = t_1;\n        vec3 _7841 = normalize(_7840);\n        t_1 = _7841;\n        vec3 _7850 = cross(n, _7841) * ((i.world_tangent.w < 0.0) ? (-1.0) : 1.0);\n        if (dot(s.hair_flow, s.hair_flow) > 9.9999999747524270787835121154785e-07)\n        {\n            _17066 = normalize((t_1 * s.hair_flow.x) + (_7850 * s.hair_flow.y));\n        }\n        else\n        {\n            _17066 = normalize((t_1 * cos(s.anisotropy_rotation)) + (_7850 * sin(s.anisotropy_rotation)));\n        }\n        _17064 = true;\n        _17065 = _7810;\n        _17067 = clamp(s.hair_shift, -1.0, 1.0);\n        _17068 = clamp(s.hair_secondary_shift, -1.0, 1.0);\n        _17069 = clamp(s.hair_secondary_color, vec3(0.0), vec3(4.0));\n        _17070 = clamp(s.hair_wrap, 0.0, 1.0) * _7810;\n        _17043 = true;\n    }\n    return FaLayers(_17043, _17044, _17045, _17046, _17047, _17048, _17049, _17050, i.world_normal, _17052, _17053, _17054, _17055, _17056, _17057, _17058, _17059, _17060, _17061, _17062, _17063, _17064, _17065, _17066, _17067, _17068, _17069, _17070);\n}\n\nvec3 fa_probe_sh_coef(vec2 origin, float res, int k)\n{\n    vec3 v = textureLod(fa_probe_atlas_fa_env_smp, (origin + vec2(float(k) + 0.5, res + 2.5)) / fa_atlas_size(), 0.0).xyz;\n    if (fa_mesh_fs_params[41].y > 0.5)\n    {\n        v = ((v * 255.0) - vec3(128.0)) * 0.03149606287479400634765625;\n    }\n    return v;\n}\n\nvec3 fa_sh_eval(vec3 c[9], vec3 n)\n{\n    vec3 _6570 = max((((c[0] * 0.2820948064327239990234375) + (((c[1] * (0.3257350027561187744140625 * n.y)) + (c[2] * (0.3257350027561187744140625 * n.z))) + (c[3] * (0.3257350027561187744140625 * n.x)))) + (((c[4] * ((0.2731371223926544189453125 * n.x) * n.y)) + (c[5] * ((0.2731371223926544189453125 * n.y) * n.z))) + (c[6] * (0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0))))) + ((c[7] * ((0.2731371223926544189453125 * n.x) * n.z)) + (c[8] * (0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y))))), vec3(0.0));\n    return _6570;\n}\n\nfloat fa_flash_gain()\n{\n    return 1.0 + (3.0 * clamp(fa_mesh_fs_params[61].z, 0.0, 1.0));\n}\n\nvec3 fa_ambient_light(vec3 n)\n{\n    float _7222 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 amb = vec3(0.0);\n    bool _7227 = fa_mesh_fs_params[11].w > 0.5;\n    vec3 c[9];\n    for (int k = 0; k < 9; k++)\n    {\n        c[k] = vec3(0.0);\n    }\n    if (_7222 > 0.0005000000237487256526947021484375)\n    {\n        if (_7227)\n        {\n            for (int k_1 = 0; k_1 < 9; k_1++)\n            {\n                vec2 param = fa_mesh_fs_params[41].zw;\n                float param_1 = 128.0;\n                int param_2 = k_1;\n                c[k_1] = fa_probe_sh_coef(param, param_1, param_2) * _7222;\n            }\n        }\n        else\n        {\n            amb = fa_mesh_fs_params[1].xyz * _7222;\n        }\n    }\n    bool _7277 = fa_mesh_fs_params[42].w > 0.0;\n    if (_7277)\n    {\n        for (int k_2 = 0; k_2 < 9; k_2++)\n        {\n            vec2 param_3 = fa_mesh_fs_params[42].xy;\n            float param_4 = fa_mesh_fs_params[42].z;\n            int param_5 = k_2;\n            c[k_2] += (fa_probe_sh_coef(param_3, param_4, param_5) * fa_mesh_fs_params[42].w);\n        }\n    }\n    bool _7308 = fa_mesh_fs_params[47].w > 0.0;\n    if (_7308)\n    {\n        for (int k_3 = 0; k_3 < 9; k_3++)\n        {\n            vec2 param_6 = fa_mesh_fs_params[47].xy;\n            float param_7 = fa_mesh_fs_params[47].z;\n            int param_8 = k_3;\n            c[k_3] += (fa_probe_sh_coef(param_6, param_7, param_8) * fa_mesh_fs_params[47].w);\n        }\n    }\n    if ((_7227 || _7277) || _7308)\n    {\n        vec3 param_9[9] = c;\n        vec3 param_10 = n;\n        amb += fa_sh_eval(param_9, param_10);\n    }\n    return amb * fa_flash_gain();\n}\n\nvec3 fa_gi_grid(int rec, vec3 n, vec3 v, out float cover)\n{\n    cover = 0.0;\n    int param = rec;\n    vec4 _12771 = fa_light_texel(param);\n    int param_1 = rec + 1;\n    vec4 _12776 = fa_light_texel(param_1);\n    int param_2 = rec + 2;\n    vec4 _12781 = fa_light_texel(param_2);\n    int param_3 = rec + 3;\n    vec4 _12786 = fa_light_texel(param_3);\n    bool _12789 = _12786.z < 0.5;\n    bool _12797;\n    if (!_12789)\n    {\n        _12797 = fa_atlas_size().y < 1155.0;\n    }\n    else\n    {\n        _12797 = _12789;\n    }\n    if (_12797)\n    {\n        return vec3(0.0);\n    }\n    float _12804 = max(_12771.w, 9.9999997473787516355514526367188e-05);\n    vec3 _12807 = _12776.xyz;\n    vec3 _12811 = _12771.xyz;\n    vec3 _12815 = (fa_world_pos - _12811) / vec3(_12804);\n    vec3 _12824 = min(_12815 + vec3(0.5), (_12807 - vec3(0.5)) - _12815);\n    float _12833 = min(_12824.x, min(_12824.y, _12824.z));\n    if (!(_12833 > 0.0))\n    {\n        return vec3(0.0);\n    }\n    vec3 _12848 = _12807 - vec3(1.0);\n    vec3 _12849 = clamp(_12815, vec3(0.0), _12848);\n    vec3 _12857 = min(floor(_12849), max(_12807 - vec3(2.0), vec3(0.0)));\n    vec3 _12861 = _12849 - _12857;\n    vec3 _12872 = fa_world_pos + (((n * 0.800000011920928955078125) + (v * 0.20000000298023223876953125)) * (0.20000000298023223876953125 * _12804));\n    int _12877 = int(_12781.y + 0.5);\n    float _12882 = 0.3257350027561187744140625 * n.y;\n    float _12886 = 0.3257350027561187744140625 * n.z;\n    float _12890 = 0.3257350027561187744140625 * n.x;\n    float _12897 = (0.2731371223926544189453125 * n.x) * n.y;\n    float _12904 = (0.2731371223926544189453125 * n.y) * n.z;\n    float _12913 = 0.078847892582416534423828125 * (((3.0 * n.z) * n.z) - 1.0);\n    float _12920 = (0.2731371223926544189453125 * n.x) * n.z;\n    float _12933 = 0.13656856119632720947265625 * ((n.x * n.x) - (n.y * n.y));\n    vec3 acc = vec3(0.0);\n    float wsum = 0.0;\n    int _12940 = 8 + int(_12786.w);\n    float _12967;\n    float _12980;\n    float _12994;\n    for (int k = 0; k < _12940; k++)\n    {\n        float _12953 = float(k & 1);\n        float _12957 = float((k >> 1) & 1);\n        float _12961 = float((k >> 2) & 1);\n        if (_12953 > 0.5)\n        {\n            _12967 = _12861.x;\n        }\n        else\n        {\n            _12967 = 1.0 - _12861.x;\n        }\n        if (_12957 > 0.5)\n        {\n            _12980 = _12861.y;\n        }\n        else\n        {\n            _12980 = 1.0 - _12861.y;\n        }\n        if (_12961 > 0.5)\n        {\n            _12994 = _12861.z;\n        }\n        else\n        {\n            _12994 = 1.0 - _12861.z;\n        }\n        float _13004 = (_12967 * _12980) * _12994;\n        if (!(_13004 > 0.0))\n        {\n            continue;\n        }\n        vec3 _13017 = min(_12857 + vec3(_12953, _12957, _12961), _12848);\n        int _13037 = int(((_12781.x + _13017.x) + (_12776.x * (_13017.y + (_12776.y * _13017.z)))) + 0.5);\n        vec2 _13051 = vec2(float(_13037 % _12877) * 10.0, 1024.0 + (float(_13037 / _12877) * 11.0));\n        vec2 param_4 = _13051 + vec2(9.5, 10.5);\n        vec4 _13059 = fa_gi_fetch(param_4);\n        bool _13062 = _13059.y < 0.5;\n        bool _13071;\n        if (!_13062)\n        {\n            _13071 = _13059.x > _12786.y;\n        }\n        else\n        {\n            _13071 = _13062;\n        }\n        if (_13071)\n        {\n            continue;\n        }\n        vec3 _13083 = _12872 - (_12811 + (_13017 * _12804));\n        float _13086 = length(_13083);\n        vec3 _13092 = _13083 / vec3(max(_13086, 9.9999997473787516355514526367188e-05));\n        float _13102 = max(9.9999997473787516355514526367188e-05, (dot(-_13092, n) + 1.0) * 0.5);\n        float w = _13004 * (_13102 * _13102);\n        vec3 param_5 = _13092;\n        vec2 param_6 = (_13051 + vec2(1.0)) + (((fa_oct_encode(param_5) * 0.5) + vec2(0.5)) * 8.0);\n        vec4 _13121 = fa_gi_fetch(param_6);\n        float _13128 = _13086 / max(_12781.z, 9.9999997473787516355514526367188e-05);\n        float _13131 = _13121.x;\n        if (_13128 > _13131)\n        {\n            float _13144 = max(_13121.y - (_13131 * _13131), 0.0);\n            float _13149 = _13128 - _13131;\n            float _13158 = _13144 / max(_13144 + (_13149 * _13149), 9.9999999600419720025001879548654e-13);\n            w *= ((_13158 * _13158) * _13158);\n        }\n        if (!(w > 0.0))\n        {\n            continue;\n        }\n        vec2 param_7 = _13051 + vec2(0.5, 10.5);\n        vec2 param_8 = _13051 + vec2(1.5, 10.5);\n        vec2 param_9 = _13051 + vec2(2.5, 10.5);\n        vec2 param_10 = _13051 + vec2(3.5, 10.5);\n        vec2 param_11 = _13051 + vec2(4.5, 10.5);\n        vec2 param_12 = _13051 + vec2(5.5, 10.5);\n        vec2 param_13 = _13051 + vec2(6.5, 10.5);\n        vec2 param_14 = _13051 + vec2(7.5, 10.5);\n        vec2 param_15 = _13051 + vec2(8.5, 10.5);\n        acc += ((((((((((fa_gi_fetch(param_7).xyz * 0.2820948064327239990234375) + (fa_gi_fetch(param_8).xyz * _12882)) + (fa_gi_fetch(param_9).xyz * _12886)) + (fa_gi_fetch(param_10).xyz * _12890)) + (fa_gi_fetch(param_11).xyz * _12897)) + (fa_gi_fetch(param_12).xyz * _12904)) + (fa_gi_fetch(param_13).xyz * _12913)) + (fa_gi_fetch(param_14).xyz * _12920)) + (fa_gi_fetch(param_15).xyz * _12933)) * w);\n        wsum += w;\n    }\n    if (!(wsum > 9.9999997473787516355514526367188e-06))\n    {\n        return vec3(0.0);\n    }\n    cover = smoothstep(0.0, 1.0, clamp(_12833 * 2.0, 0.0, 1.0)) * smoothstep(0.0, 0.0199999995529651641845703125, wsum);\n    float _13282;\n    if (fa_mesh_fs_params[52].z > 0.5)\n    {\n        _13282 = _12786.x;\n    }\n    else\n    {\n        _13282 = 1.0;\n    }\n    return max(acc / vec3(wsum), vec3(0.0)) * (_12781.w * _13282);\n}\n\nvec3 fa_gi_light(vec3 n, inout vec3 acc, inout float left)\n{\n    bool _13302 = fa_mesh_fs_params[71].x > 0.0;\n    bool _13310;\n    if (_13302)\n    {\n        _13310 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _13310 = _13302;\n    }\n    vec4 _13311;\n    if (_13310)\n    {\n        _13311 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _13311 = fa_mesh_fs_params[0];\n    }\n    vec3 _13323 = normalize(_13311.xyz - fa_world_pos);\n    int _13328 = int(fa_mesh_fs_params[52].x + 0.5);\n    int _13333 = int(fa_mesh_fs_params[52].y + 0.5);\n    float param_3;\n    for (int k = 0; (k < _13333) && (k < 8); k++)\n    {\n        int param = _13328 + (4 * k);\n        vec3 param_1 = n;\n        vec3 param_2 = _13323;\n        vec3 _13358 = fa_gi_grid(param, param_1, param_2, param_3);\n        float _13363 = param_3 * left;\n        acc += (_13358 * _13363);\n        left -= _13363;\n        if (left < 0.001000000047497451305389404296875)\n        {\n            left = 0.0;\n            break;\n        }\n    }\n    return acc;\n}\n\nvec3 fa_realtime_or_ambient(vec3 n)\n{\n    vec3 gi = fa_pv_light;\n    float _14676 = 1.0 - fa_pv_cover;\n    float left = _14676;\n    if ((fa_mesh_fs_params[52].y > 0.5) && (_14676 > 0.0))\n    {\n        vec3 param = n;\n        vec3 param_1 = gi;\n        float param_2 = left;\n        vec3 _14691 = fa_gi_light(param, param_1, param_2);\n        left = param_2;\n        gi = _14691;\n    }\n    if (left <= 0.0)\n    {\n        return gi;\n    }\n    vec3 param_3 = n;\n    return gi + (fa_ambient_light(param_3) * left);\n}\n\nvec3 fa_indirect_diffuse(vec3 n)\n{\n    if (fa_lm.z > 0.5)\n    {\n        return textureLod(fa_lightmap_fa_env_smp, fa_lm.xy, 0.0).xyz;\n    }\n    if (fa_mesh_fs_params[53].x > 0.5)\n    {\n        vec4 _14732 = vec4(fa_world_pos, 1.0);\n        vec2 _14751 = vec2(dot(fa_mesh_fs_params[26], _14732), dot(fa_mesh_fs_params[27], _14732)) / vec2(max(dot(fa_mesh_fs_params[28], _14732), 9.9999997473787516355514526367188e-05));\n        float _14760;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _14760 = (_14751.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _14760 = 0.5 - (_14751.y * 0.5);\n        }\n        return fa_pv_light + (texelFetch(fa_lightmap_fa_env_smp, clamp(ivec2(vec2((_14751.x * 0.5) + 0.5, _14760) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0).xyz * (1.0 - fa_pv_cover));\n    }\n    if (fa_mesh_fs_params[32].w > 0.0)\n    {\n        vec3 c[9];\n        for (int k = 0; k < 9; k++)\n        {\n            c[k] = fa_mesh_fs_params[k * 1 + 32].xyz;\n        }\n        vec3 param = n;\n        vec3 param_1[9] = c;\n        vec3 param_2 = n;\n        return fa_pv_light + (mix(fa_ambient_light(param), fa_sh_eval(param_1, param_2), vec3(clamp(fa_mesh_fs_params[32].w, 0.0, 1.0))) * (1.0 - fa_pv_cover));\n    }\n    vec3 param_3 = n;\n    return fa_realtime_or_ambient(param_3);\n}\n\nint fa_cluster_index(int slot, int n)\n{\n    int param = (int(fa_mesh_fs_params[19].x) + int(fa_mesh_fs_params[19].w)) + ((slot + n) >> 2);\n    vec4 t = fa_light_texel(param);\n    return int(t[(slot + n) & 3]);\n}\n\nint fa_cl_light(int n)\n{\n    if (n < fa_cl_ndir)\n    {\n        return n;\n    }\n    int param = fa_cl_slot;\n    int param_1 = n - fa_cl_ndir;\n    return fa_cluster_index(param, param_1);\n}\n\nint fa_light_base(int li)\n{\n    return li * ((fa_mesh_fs_params[1].w > 4.5) ? 8 : 4);\n}\n\nfloat fa_baked_keep(int li)\n{\n    float _9396;\n    if (fa_lm.z > 0.5)\n    {\n        _9396 = 0.0;\n    }\n    else\n    {\n        _9396 = (1.0 - clamp(fa_mesh_fs_params[32].w, 0.0, 1.0)) * (1.0 - fa_pv_cover);\n    }\n    bool _9412 = fa_mesh_fs_params[53].y > 0.5;\n    if ((_9396 >= 1.0) && (!_9412))\n    {\n        return 1.0;\n    }\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    vec4 _9427 = fa_light_texel(param_1);\n    bool _9442;\n    if (_9412)\n    {\n        _9442 = (int(_9427.y + 0.5) & (int(fa_mesh_fs_params[53].y + 0.5) - 1)) == 0;\n    }\n    else\n    {\n        _9442 = _9412;\n    }\n    if (_9442)\n    {\n        return 0.0;\n    }\n    bool _9447 = _9396 < 1.0;\n    bool _9453;\n    if (_9447)\n    {\n        _9453 = _9427.w > 0.5;\n    }\n    else\n    {\n        _9453 = _9447;\n    }\n    return _9453 ? _9396 : 1.0;\n}\n\nbool fa_light_looped(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 3;\n    return fa_light_texel(param_1).w > 0.100000001490116119384765625;\n}\n\nfloat fa_light_type(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).w;\n}\n\nvec3 fa_leaf_shadow_normal(int li, vec3 world_pos, vec3 gn)\n{\n    int param = li;\n    int param_1 = fa_light_base(param);\n    vec3 _9715 = fa_light_texel(param_1).xyz;\n    int param_2 = li;\n    vec3 _9721;\n    if (fa_light_type(param_2) < 0.5)\n    {\n        _9721 = normalize(_9715);\n    }\n    else\n    {\n        _9721 = normalize(_9715 - world_pos);\n    }\n    vec3 _9736;\n    if (dot(gn, _9721) < 0.0)\n    {\n        _9736 = -gn;\n    }\n    else\n    {\n        _9736 = gn;\n    }\n    return _9736;\n}\n\nvec4 fa_atlas_fetch(vec2 texel)\n{\n    return textureLod(fa_light_atlas_fa_env_smp, texel / vec2(textureSize(fa_light_atlas_fa_env_smp, 0)), 0.0);\n}\n\nvec3 fa_cookie_sample(vec2 tile_origin, vec2 uv)\n{\n    vec2 param = (tile_origin + vec2(1.0)) + (clamp(uv, vec2(0.0), vec2(1.0)) * 254.0);\n    return fa_atlas_fetch(param).xyz;\n}\n\nvec3 fa_cloud_shadow(vec4 e, vec2 centre, vec3 p, vec3 l)\n{\n    vec2 _1390 = ((p.xz - ((l.xz / vec2(max(l.y, 0.07999999821186065673828125))) * p.y)) * vec2(e.w, -e.w)) + vec2(0.5);\n    vec2 _1403 = abs(_1390 - ((centre * vec2(e.w, -e.w)) + vec2(0.5)));\n    float _1409 = floor(e.z * 0.000244140625);\n    vec2 param = vec2(e.z - (_1409 * 4096.0), _1409);\n    vec2 param_1 = fract(_1390);\n    return mix(mix(fa_cookie_sample(param, param_1), vec3(e.x), vec3(clamp((max(_1403.x, _1403.y) - 0.4199999868869781494140625) * 12.5, 0.0, 1.0))), vec3(1.0), vec3(clamp((p.y - e.y) * 0.0024999999441206455230712890625, 0.0, 1.0)));\n}\n\nvec3 fa_area_point(vec3 c, vec3 axis, vec3 ru, vec3 uu, float hx, float hy, float shape, vec3 p, vec3 r)\n{\n    bool _1544 = dot(r, r) > 0.5;\n    if (shape > 1.5)\n    {\n        vec3 _1557 = (c - (ru * hx)) - p;\n        vec3 _1563 = ru * (2.0 * hx);\n        float _1569 = max(dot(_1563, _1563), 9.9999999392252902907785028219223e-09);\n        float _1573 = dot(_1557, _1563);\n        float t = clamp((-_1573) / _1569, 0.0, 1.0);\n        if (_1544)\n        {\n            float _1588 = dot(r, _1563);\n            float _1594 = _1569 - (_1588 * _1588);\n            if (abs(_1594) > (9.9999997473787516355514526367188e-06 * _1569))\n            {\n                t = clamp(((dot(r, _1557) * _1588) - _1573) / _1594, 0.0, 1.0);\n            }\n        }\n        return (p + _1557) + (_1563 * t);\n    }\n    vec3 q = p;\n    float _1626 = dot(r, axis);\n    bool _1633;\n    if (_1544)\n    {\n        _1633 = abs(_1626) > 9.9999997473787516355514526367188e-05;\n    }\n    else\n    {\n        _1633 = _1544;\n    }\n    if (_1633)\n    {\n        float _1643 = dot(c - p, axis) / _1626;\n        if (_1643 > 0.0)\n        {\n            q = p + (r * _1643);\n        }\n    }\n    vec3 _1656 = q - c;\n    vec2 xy = vec2(dot(_1656, ru), dot(_1656, uu));\n    if (shape > 0.5)\n    {\n        float _1671 = length(xy);\n        if (_1671 > hx)\n        {\n            xy *= (hx / _1671);\n        }\n    }\n    else\n    {\n        xy = clamp(xy, vec2(-hx, -hy), vec2(hx, hy));\n    }\n    return (c + (ru * xy.x)) + (uu * xy.y);\n}\n\nint fa_cube_face(vec3 d)\n{\n    vec3 _1150 = abs(d);\n    float _1152 = _1150.x;\n    float _1154 = _1150.y;\n    bool _1155 = _1152 >= _1154;\n    bool _1163;\n    if (_1155)\n    {\n        _1163 = _1152 >= _1150.z;\n    }\n    else\n    {\n        _1163 = _1155;\n    }\n    int _1164;\n    if (_1163)\n    {\n        _1164 = (d.x > 0.0) ? 0 : 1;\n    }\n    else\n    {\n        int _1177;\n        if (_1154 >= _1150.z)\n        {\n            _1177 = (d.y > 0.0) ? 2 : 3;\n        }\n        else\n        {\n            _1177 = (d.z > 0.0) ? 4 : 5;\n        }\n        _1164 = _1177;\n    }\n    return _1164;\n}\n\nvoid fa_cube_face_basis(int f, out vec3 fwd, out vec3 up)\n{\n    if (f == 0)\n    {\n        fwd = vec3(1.0, 0.0, 0.0);\n        up = vec3(0.0, 1.0, 0.0);\n    }\n    else\n    {\n        if (f == 1)\n        {\n            fwd = vec3(-1.0, 0.0, 0.0);\n            up = vec3(0.0, 1.0, 0.0);\n        }\n        else\n        {\n            if (f == 2)\n            {\n                fwd = vec3(0.0, 1.0, 0.0);\n                up = vec3(0.0, 0.0, 1.0);\n            }\n            else\n            {\n                if (f == 3)\n                {\n                    fwd = vec3(0.0, -1.0, 0.0);\n                    up = vec3(0.0, 0.0, -1.0);\n                }\n                else\n                {\n                    if (f == 4)\n                    {\n                        fwd = vec3(0.0, 0.0, 1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                    else\n                    {\n                        fwd = vec3(0.0, 0.0, -1.0);\n                        up = vec3(0.0, 1.0, 0.0);\n                    }\n                }\n            }\n        }\n    }\n}\n\nfloat fa_ies_sample(vec2 tile_origin, vec3 d, vec3 axis, vec3 right, vec3 up)\n{\n    float _1464 = dot(d, right);\n    float _1468 = dot(d, up);\n    float _1479;\n    if (((_1464 * _1464) + (_1468 * _1468)) > 1.0000000133514319600180897396058e-10)\n    {\n        _1479 = atan(_1468, _1464) * 0.15915493667125701904296875;\n    }\n    else\n    {\n        _1479 = 0.0;\n    }\n    vec2 param = tile_origin + vec2(1.0 + ((_1479 - floor(_1479)) * 64.0), 1.0 + (acos(clamp(dot(d, axis), -1.0, 1.0)) * 10.18591594696044921875));\n    return fa_atlas_fetch(param).x;\n}\n\nLightSample fa_light_sample_n(int li, vec3 world_pos, vec3 n)\n{\n    int param = li;\n    int _1709 = fa_light_base(param);\n    bool _1713 = fa_mesh_fs_params[1].w > 4.5;\n    int param_1 = _1709;\n    vec4 _1717 = fa_light_texel(param_1);\n    int param_2 = _1709 + 1;\n    vec4 _1722 = fa_light_texel(param_2);\n    float _1725 = _1722.w;\n    float atten = 1.0;\n    float dist = 0.0;\n    fa_light_tint = vec3(1.0);\n    bool _1735 = _1713 && (_1725 > 2.5);\n    fa_light_is_area = _1735;\n    bool _1737 = _1725 < 0.5;\n    vec3 l;\n    if (_1737)\n    {\n        l = normalize(_1717.xyz);\n        if (_1713)\n        {\n            int param_3 = _1709 + 6;\n            vec4 _1751 = fa_light_texel(param_3);\n            float _1753 = _1751.z;\n            if (_1753 > 0.5)\n            {\n                int param_4 = _1709 + 4;\n                vec4 _1761 = fa_light_texel(param_4);\n                int param_5 = _1709 + 5;\n                vec4 _1766 = fa_light_texel(param_5);\n                bool _1787 = _1753 < 1.5;\n                bool _1794;\n                if (!_1787)\n                {\n                    _1794 = _1753 > 2.5;\n                }\n                else\n                {\n                    _1794 = _1787;\n                }\n                if (_1794)\n                {\n                    vec2 param_6 = _1751.xy;\n                    vec2 param_7 = fract(vec2(dot(world_pos, _1761.xyz) * _1761.w, (-dot(world_pos, _1766.xyz)) * _1766.w) + vec2(0.5));\n                    fa_light_tint = fa_cookie_sample(param_6, param_7);\n                }\n                if (_1753 > 1.5)\n                {\n                    int param_8 = _1709 + 7;\n                    int param_9 = _1709 + 2;\n                    vec4 param_10 = fa_light_texel(param_8);\n                    vec2 param_11 = vec2(_1751.w, fa_light_texel(param_9).w);\n                    vec3 param_12 = world_pos;\n                    vec3 param_13 = l;\n                    fa_light_tint *= fa_cloud_shadow(param_10, param_11, param_12, param_13);\n                }\n            }\n        }\n    }\n    else\n    {\n        vec3 _1834 = _1717.xyz;\n        vec3 _1836 = _1834 - world_pos;\n        vec3 to_light = _1836;\n        float _1839 = length(_1836);\n        float reach = _1839;\n        bool front = true;\n        if (_1735)\n        {\n            int param_14 = _1709 + 7;\n            reach = max(_1839 - fa_light_texel(param_14).w, 0.0);\n            int param_15 = _1709 + 4;\n            vec4 _1862 = fa_light_texel(param_15);\n            int param_16 = _1709 + 5;\n            vec4 _1867 = fa_light_texel(param_16);\n            int param_17 = _1709 + 6;\n            vec4 _1872 = fa_light_texel(param_17);\n            float _1873 = _1872.w;\n            int param_18 = _1709 + 2;\n            vec3 _1880 = normalize(fa_light_texel(param_18).xyz);\n            bool _1882 = _1873 > 1.5;\n            bool _1890;\n            if (!_1882)\n            {\n                _1890 = dot(_1880, to_light) < 0.0;\n            }\n            else\n            {\n                _1890 = _1882;\n            }\n            front = _1890;\n            vec3 r = vec3(0.0);\n            bool _1896 = fa_mesh_fs_params[71].x > 0.0;\n            bool _1907;\n            if (_1896)\n            {\n                _1907 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n            }\n            else\n            {\n                _1907 = _1896;\n            }\n            vec4 _1908;\n            if (_1907)\n            {\n                _1908 = fa_mesh_fs_params[70];\n            }\n            else\n            {\n                _1908 = fa_mesh_fs_params[0];\n            }\n            vec3 _1921 = _1908.xyz - world_pos;\n            bool _1925 = dot(n, n) > 0.5;\n            bool _1933;\n            if (_1925)\n            {\n                _1933 = dot(_1921, _1921) > 9.9999999600419720025001879548654e-13;\n            }\n            else\n            {\n                _1933 = _1925;\n            }\n            if (_1933)\n            {\n                r = reflect(-normalize(_1921), normalize(n));\n            }\n            vec3 param_19 = _1834;\n            vec3 param_20 = _1880;\n            vec3 param_21 = _1862.xyz;\n            vec3 param_22 = _1867.xyz;\n            float param_23 = _1862.w;\n            float param_24 = _1867.w;\n            float param_25 = _1873;\n            vec3 param_26 = world_pos;\n            vec3 param_27 = r;\n            to_light = fa_area_point(param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27) - world_pos;\n        }\n        float _1969 = length(to_light);\n        dist = _1969;\n        l = to_light / vec3(max(_1969, 9.9999997473787516355514526367188e-05));\n        float _1983 = reach / max(_1717.w, 0.001000000047497451305389404296875);\n        float _1989 = clamp(1.0 - (_1983 * _1983), 0.0, 1.0);\n        float _1991;\n        if (front)\n        {\n            _1991 = _1989 * _1989;\n        }\n        else\n        {\n            _1991 = 0.0;\n        }\n        atten = _1991;\n        bool _2002 = _1725 < 2.5;\n        if ((_1725 > 1.5) && _2002)\n        {\n            int param_28 = _1709 + 2;\n            vec4 _2010 = fa_light_texel(param_28);\n            float _2020 = _2010.w;\n            int param_29 = _1709 + 3;\n            vec4 _2025 = fa_light_texel(param_29);\n            float _2026 = _2025.x;\n            float cos_inner = _2026;\n            if (_2026 > 1.5)\n            {\n                cos_inner = mix(_2020, 1.0, 0.25);\n            }\n            atten *= smoothstep(_2020, cos_inner, dot(-l, normalize(_2010.xyz)));\n        }\n        if (_1713 && (_1725 < 1.5))\n        {\n            int param_30 = _1709 + 6;\n            vec4 _2050 = fa_light_texel(param_30);\n            if (_2050.z > 0.5)\n            {\n                vec3 _2058 = -to_light;\n                int param_31 = _1709 + 4;\n                int param_32 = _1709 + 5;\n                vec3 _2072 = fa_light_texel(param_31).xyz;\n                vec3 _2076 = fa_light_texel(param_32).xyz;\n                vec3 _2085 = vec3(dot(_2058, _2072), dot(_2058, _2076), dot(_2058, cross(_2072, _2076)));\n                vec3 param_33 = _2085;\n                int _2089 = fa_cube_face(param_33);\n                int param_34 = _2089;\n                vec3 param_35;\n                vec3 param_36;\n                fa_cube_face_basis(param_34, param_35, param_36);\n                vec2 _2116 = vec2(dot(_2085, cross(param_35, param_36)), dot(_2085, param_36)) / vec2(max(dot(_2085, param_35), 9.9999997473787516355514526367188e-05));\n                int _2120 = _2089 / 3;\n                vec2 param_37 = _2050.xy + (vec2(float(_2089 - (_2120 * 3)), float(_2120)) * 256.0);\n                vec2 param_38 = vec2(0.5 + (0.5 * _2116.x), 0.5 - (0.5 * _2116.y));\n                fa_light_tint = fa_cookie_sample(param_37, param_38);\n            }\n            int param_39 = _1709 + 7;\n            vec4 _2150 = fa_light_texel(param_39);\n            if (_2150.z > 0.5)\n            {\n                int param_40 = _1709 + 2;\n                int param_41 = _1709 + 4;\n                int param_42 = _1709 + 5;\n                vec2 param_43 = _2150.xy;\n                vec3 param_44 = -l;\n                vec3 param_45 = normalize(fa_light_texel(param_40).xyz);\n                vec3 param_46 = fa_light_texel(param_41).xyz;\n                vec3 param_47 = fa_light_texel(param_42).xyz;\n                atten *= fa_ies_sample(param_43, param_44, param_45, param_46, param_47);\n            }\n        }\n        else\n        {\n            if (_1713 && _2002)\n            {\n                int param_48 = _1709 + 6;\n                vec4 _2197 = fa_light_texel(param_48);\n                int param_49 = _1709 + 7;\n                vec4 _2202 = fa_light_texel(param_49);\n                bool _2205 = _2197.z > 0.5;\n                bool _2212;\n                if (!_2205)\n                {\n                    _2212 = _2202.z > 0.5;\n                }\n                else\n                {\n                    _2212 = _2205;\n                }\n                if (_2212)\n                {\n                    int param_50 = _1709 + 2;\n                    vec4 _2219 = fa_light_texel(param_50);\n                    vec3 _2223 = normalize(_2219.xyz);\n                    int param_51 = _1709 + 4;\n                    vec4 _2228 = fa_light_texel(param_51);\n                    int param_52 = _1709 + 5;\n                    vec4 _2233 = fa_light_texel(param_52);\n                    if (_2205)\n                    {\n                        vec3 _2241 = -to_light;\n                        float _2248 = _2219.w;\n                        float _2264 = 0.5 / max(dot(_2241, _2223) * (sqrt(max(1.0 - (_2248 * _2248), 0.0)) / max(_2248, 0.001000000047497451305389404296875)), 9.9999997473787516355514526367188e-05);\n                        vec2 param_53 = _2197.xy;\n                        vec2 param_54 = vec2(0.5 + (dot(_2241, _2228.xyz) * _2264), 0.5 - (dot(_2241, _2233.xyz) * _2264));\n                        fa_light_tint = fa_cookie_sample(param_53, param_54);\n                    }\n                    if (_2202.z > 0.5)\n                    {\n                        vec2 param_55 = _2202.xy;\n                        vec3 param_56 = -l;\n                        vec3 param_57 = _2223;\n                        vec3 param_58 = _2228.xyz;\n                        vec3 param_59 = _2233.xyz;\n                        atten *= fa_ies_sample(param_55, param_56, param_57, param_58, param_59);\n                    }\n                }\n            }\n        }\n    }\n    vec3 _17031 = _1722.xyz * atten;\n    if (_1713)\n    {\n        _17031 *= fa_light_tint;\n    }\n    int _2333;\n    if (_1737)\n    {\n        _2333 = 0;\n    }\n    else\n    {\n        _2333 = ((_1725 > 1.5) && (_1725 < 2.5)) ? 2 : 1;\n    }\n    return LightSample(l, _17031, atten, 1.0, dist, _2333);\n}\n\nvec3 fa_rt_unpack(float v)\n{\n    return vec3(mod(v, 256.0), mod(floor(v * 0.00390625), 256.0), floor(v * 1.52587890625e-05)) * vec3(0.0039215688593685626983642578125);\n}\n\nfloat fa_shadow_split_at(int i)\n{\n    float _3076;\n    if (i == 0)\n    {\n        _3076 = fa_shadows[24].x;\n    }\n    else\n    {\n        float _3094;\n        if (i == 1)\n        {\n            _3094 = fa_shadows[24].y;\n        }\n        else\n        {\n            float _3102;\n            if (i == 2)\n            {\n                _3102 = fa_shadows[24].z;\n            }\n            else\n            {\n                _3102 = fa_shadows[24].w;\n            }\n            _3094 = _3102;\n        }\n        _3076 = _3094;\n    }\n    return _3076;\n}\n\nvec4 fa_vsm_texel(int i)\n{\n    int param = (int(fa_shadows[29].y + 0.5) - 1) + i;\n    return fa_light_texel(param);\n}\n\nfloat fa_vsm_entry(int level, int entry)\n{\n    int param = (1024 * level) + (entry >> 2);\n    vec4 _3544 = fa_vsm_texel(param);\n    int _3547 = entry & 3;\n    float _3550;\n    if (_3547 == 0)\n    {\n        _3550 = _3544.x;\n    }\n    else\n    {\n        float _3558;\n        if (_3547 == 1)\n        {\n            _3558 = _3544.y;\n        }\n        else\n        {\n            float _3566;\n            if (_3547 == 2)\n            {\n                _3566 = _3544.z;\n            }\n            else\n            {\n                _3566 = _3544.w;\n            }\n            _3558 = _3566;\n        }\n        _3550 = _3558;\n    }\n    return _3550;\n}\n\nvec4 fa_vsm_ancestor(int level, int got, vec2 page)\n{\n    float _3593 = 0.125 * exp2(float(level));\n    float _3599 = exp2(float(got - level));\n    float _3622 = _3593 * _3599;\n    return vec4(fa_shadows[got * 1 + 30].xy + (floor((page + floor(((fa_shadows[level * 1 + 30].xy - fa_shadows[got * 1 + 30].xy) / vec2(_3593)) + vec2(0.5))) / vec2(_3599)) * _3622), _3622, 0.0);\n}\n\nvec4 fa_vsm_page_at(int level, vec2 at)\n{\n    float _3641 = 0.125 * exp2(float(level));\n    vec2 _3650 = floor((at - fa_shadows[level * 1 + 30].xy) / vec2(_3641));\n    float _3652 = _3650.x;\n    bool _3653 = _3652 < 0.0;\n    bool _3660;\n    if (!_3653)\n    {\n        _3660 = _3650.y < 0.0;\n    }\n    else\n    {\n        _3660 = _3653;\n    }\n    bool _3667;\n    if (!_3660)\n    {\n        _3667 = _3652 >= 64.0;\n    }\n    else\n    {\n        _3667 = _3660;\n    }\n    bool _3674;\n    if (!_3667)\n    {\n        _3674 = _3650.y >= 64.0;\n    }\n    else\n    {\n        _3674 = _3667;\n    }\n    if (_3674)\n    {\n        return vec4(0.0, 0.0, 1.0, -2.0);\n    }\n    ivec2 _3690 = (ivec2(fa_shadows[level * 1 + 30].zw + vec2(0.5)) + ivec2(_3650)) & ivec2(63);\n    int param = level;\n    int param_1 = (_3690.y * 64) + _3690.x;\n    float _3702 = fa_vsm_entry(param, param_1);\n    if (_3702 < 0.5)\n    {\n        return vec4(0.0, 0.0, 1.0, -1.0);\n    }\n    int _3714 = (int(_3702 + 0.5) >> 14) & 15;\n    if (_3714 != level)\n    {\n        int param_2 = level;\n        int param_3 = _3714;\n        vec2 param_4 = _3650;\n        return vec4(fa_vsm_ancestor(param_2, param_3, param_4).xyz, _3702);\n    }\n    return vec4(fa_shadows[level * 1 + 30].xy + (_3650 * _3641), _3641, _3702);\n}\n\nint fa_vsm_lookup(vec4 found, vec4 a, vec4 b, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    int _3751 = int(found.w + 0.5);\n    int _3759 = (_3751 & 16383) - 1;\n    int _3765 = int(fa_shadows[44].w + 0.5);\n    float _3769 = found.z * 0.0078125;\n    float _3774;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3774 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3774 = found.z * 0.01171875;\n    }\n    float _3787 = _3774 * b.z;\n    int _3813 = _3759 / _3765;\n    vec2 _3824 = vec2(float(_3759 - (_3813 * _3765)), float(_3813)) * 136.0;\n    uv = ((_3824 + vec2(4.0)) + clamp((((a.xy + (a.zw * _3787)) - found.xy) / vec2(found.z)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_3824 + vec2(0.5)) / fa_shadows[46].xy, (_3824 + vec2(135.5)) / fa_shadows[46].xy);\n    float _3858 = max(fa_shadows[46].z, 0.001000000047497451305389404296875);\n    float _3863;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3863 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3863 = found.z * 0.01171875;\n    }\n    z = vec4(clamp(((b.x + (b.y * _3787)) - fa_shadows[42].w) * fa_shadows[43].w, 0.0, 1.0) - ((_3863 * (1.0 + (0.5 * b.w))) / _3858), _3769, _3858, ((_3769 * min(b.w, 3.0)) * 0.5) / _3858);\n    fa_vsm_fresh = float(_3751 >> 18);\n    return (_3751 >> 14) & 15;\n}\n\nbool fa_shadow_cascade_at(int ci, vec3 world, vec3 n, vec3 l, out vec2 uv, inout vec4 rect, out vec4 z)\n{\n    float _3391 = max(fa_shadows[ci * 1 + 20].y, 0.001000000047497451305389404296875);\n    float _3396 = clamp(dot(n, l), 0.0, 1.0);\n    float _3402 = sqrt(1.0 - (_3396 * _3396));\n    float _3410 = min(_3402 / max(_3396, 0.20000000298023223876953125), 4.0);\n    float _3415;\n    if (fa_shadows[26].y > 0.0)\n    {\n        _3415 = fa_shadows[26].y;\n    }\n    else\n    {\n        _3415 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    vec4 _3440 = mat4(fa_shadows[ci * 4 + 0], fa_shadows[ci * 4 + 1], fa_shadows[ci * 4 + 2], fa_shadows[ci * 4 + 3]) * vec4(world + (n * (_3415 * _3402)), 1.0);\n    rect = fa_shadows[ci * 1 + 16];\n    uv = _3440.xy;\n    z = vec4(0.0);\n    float _3448 = _3440.x;\n    bool _3451 = _3448 < rect.x;\n    bool _3460;\n    if (!_3451)\n    {\n        _3460 = _3448 > rect.z;\n    }\n    else\n    {\n        _3460 = _3451;\n    }\n    bool _3469;\n    if (!_3460)\n    {\n        _3469 = _3440.y < rect.y;\n    }\n    else\n    {\n        _3469 = _3460;\n    }\n    bool _3478;\n    if (!_3469)\n    {\n        _3478 = _3440.y > rect.w;\n    }\n    else\n    {\n        _3478 = _3469;\n    }\n    bool _3485;\n    if (!_3478)\n    {\n        _3485 = _3440.z > 1.0;\n    }\n    else\n    {\n        _3485 = _3478;\n    }\n    if (_3485)\n    {\n        return false;\n    }\n    float _3494;\n    if (fa_shadows[26].x > 0.0)\n    {\n        _3494 = fa_shadows[26].x;\n    }\n    else\n    {\n        _3494 = 1.5 * fa_shadows[ci * 1 + 20].x;\n    }\n    z = vec4(_3440.z - ((_3494 * (1.0 + (0.5 * _3410))) / _3391), fa_shadows[ci * 1 + 20].x, _3391, ((fa_shadows[ci * 1 + 20].x * min(_3410, 3.0)) * 0.5) / _3391);\n    return true;\n}\n\nfloat fa_shadow_depth(inout vec2 uv, vec4 rect)\n{\n    uv = clamp(uv, rect.xy, rect.zw);\n    return textureLod(fa_shadow_tex_fa_shadow_smp, uv, 0.0).x;\n}\n\nfloat fa_shadow_fetch(vec2 uv, vec4 rect, vec3 conv)\n{\n    vec2 param = uv;\n    vec4 param_1 = rect;\n    float _3135 = fa_shadow_depth(param, param_1);\n    float _3139;\n    if (conv.x < 0.5)\n    {\n        _3139 = _3135;\n    }\n    else\n    {\n        _3139 = (conv.y * conv.z) / (conv.z - (_3135 * (conv.z - conv.y)));\n    }\n    return _3139;\n}\n\nfloat fa_shadow_noise()\n{\n    float _3037;\n    if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n    {\n        _3037 = fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _3037 = 0.0;\n    }\n    return fract(52.98291778564453125 * fract(dot(gl_FragCoord.xy - vec2(_3037, 0.0), vec2(0.067110560834407806396484375, 0.005837149918079376220703125))));\n}\n\nvec2 fa_shadow_vogel_turn(vec2 d)\n{\n    return vec2((d.x * (-0.737368881702423095703125)) - (d.y * 0.675490319728851318359375), (d.y * (-0.737368881702423095703125)) + (d.x * 0.675490319728851318359375));\n}\n\nfloat fa_shadow_filter(vec2 uv, vec4 rect, float zr, float texel_m, float unit, float reach, float plane, vec3 conv, int mode, float k, float need)\n{\n    if (mode == 1)\n    {\n        vec2 param = uv;\n        vec4 param_1 = rect;\n        vec3 param_2 = conv;\n        return float(zr <= fa_shadow_fetch(param, param_1, param_2));\n    }\n    float _3185 = fa_shadow_noise() * 6.283185482025146484375;\n    vec2 _3191 = vec2(cos(_3185), sin(_3185));\n    vec2 dir = _3191;\n    float radius = 1.5;\n    if (mode == 2)\n    {\n        float _3200;\n        if (k < 0.0)\n        {\n            _3200 = (-k) / max(zr, 0.100000001490116119384765625);\n        }\n        else\n        {\n            _3200 = k;\n        }\n        float _3222 = clamp((_3200 * reach) / texel_m, min(3.0, fa_shadow_rmax), min(12.0, fa_shadow_rmax));\n        fa_shadow_want = 0.0;\n        float sum = 0.0;\n        float cnt = 0.0;\n        for (int i = 0; i < 16; i++)\n        {\n            float _3240 = sqrt((float(i) + 0.5) * 0.0625) * _3222;\n            vec2 param_3 = uv + (dir * (fa_shadows[26].zw * _3240));\n            vec4 param_4 = rect;\n            vec3 param_5 = conv;\n            float _3254 = fa_shadow_fetch(param_3, param_4, param_5);\n            if (_3254 < (zr - (_3240 * plane)))\n            {\n                sum += _3254;\n                cnt += 1.0;\n            }\n            vec2 param_6 = dir;\n            dir = fa_shadow_vogel_turn(param_6);\n        }\n        if (cnt < 0.5)\n        {\n            return 1.0;\n        }\n        float _3282 = sum / cnt;\n        float _3292;\n        if (k < 0.0)\n        {\n            _3292 = (-k) / max(_3282, 0.0500000007450580596923828125);\n        }\n        else\n        {\n            _3292 = k;\n        }\n        fa_shadow_want = ((max(zr - _3282, 0.0) * unit) * _3292) / texel_m;\n        if (fa_shadow_want <= need)\n        {\n            return 1.0;\n        }\n        radius = clamp(fa_shadow_want, 1.5, fa_shadow_rmax);\n        dir = _3191;\n    }\n    float lit = 0.0;\n    int _3326 = (mode == 2) ? 24 : 16;\n    for (int i_1 = 0; i_1 < _3326; i_1++)\n    {\n        float _3345 = sqrt((float(i_1) + 0.5) / float(_3326)) * radius;\n        vec2 param_7 = uv + (dir * (fa_shadows[26].zw * _3345));\n        vec4 param_8 = rect;\n        vec3 param_9 = conv;\n        lit += float((zr - (_3345 * plane)) <= fa_shadow_fetch(param_7, param_8, param_9));\n        vec2 param_10 = dir;\n        dir = fa_shadow_vogel_turn(param_10);\n    }\n    return lit / float(_3326);\n}\n\nfloat fa_shadow_sun(vec3 world, vec3 n, vec3 l)\n{\n    if (fa_mesh_fs_params[5].z < 0.5)\n    {\n        return 1.0;\n    }\n    int _4846 = int(fa_shadows[25].x + 0.5);\n    if (_4846 < 1)\n    {\n        return 1.0;\n    }\n    bool _4855 = fa_shadows[29].y > 0.5;\n    float _4865 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    float _4868;\n    if (_4855)\n    {\n        _4868 = fa_shadows[24].x;\n    }\n    else\n    {\n        int param = _4846 - 1;\n        _4868 = fa_shadow_split_at(param);\n    }\n    if (_4865 > _4868)\n    {\n        return 1.0;\n    }\n    int _4890 = int(fa_shadows[25].z + 0.5);\n    float t = 0.0;\n    int m = 0;\n    int end = 0;\n    int tries = 0;\n    int own = 0;\n    bool wide = false;\n    if (_4855)\n    {\n        int _4907 = int(fa_shadows[45].w + 0.5);\n        float _4922 = log2(max(((fa_shadows[45].x * _4865) + fa_shadows[45].y) * 1024.0, 9.9999999747524270787835121154785e-07)) + fa_shadows[45].z;\n        int _4927 = clamp(int(floor(_4922)), 0, _4907);\n        own = _4927;\n        if (((fa_shadows[25].y > 0.0) && (_4922 > 0.0)) && (_4927 < _4907))\n        {\n            t = clamp((fract(_4922) - (1.0 - fa_shadows[25].y)) / fa_shadows[25].y, 0.0, 1.0);\n        }\n        bool _4952 = (_4890 == 2) && (own < _4907);\n        wide = _4952;\n        int _4954;\n        if (_4952)\n        {\n            _4954 = min((own + 2), _4907);\n        }\n        else\n        {\n            _4954 = own;\n        }\n        m = _4954;\n        end = _4907 + 1;\n        tries = _4907 + 3;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        bool _4970 = _4846 > 1;\n        bool _4977;\n        if (_4970)\n        {\n            _4977 = _4865 > fa_shadows[24].x;\n        }\n        else\n        {\n            _4977 = _4970;\n        }\n        if (_4977)\n        {\n            m = 1;\n        }\n        bool _4981 = _4846 > 2;\n        bool _4988;\n        if (_4981)\n        {\n            _4988 = _4865 > fa_shadows[24].y;\n        }\n        else\n        {\n            _4988 = _4981;\n        }\n        if (_4988)\n        {\n            m = 2;\n        }\n        bool _4992 = _4846 > 3;\n        bool _4999;\n        if (_4992)\n        {\n            _4999 = _4865 > fa_shadows[24].z;\n        }\n        else\n        {\n            _4999 = _4992;\n        }\n        if (_4999)\n        {\n            m = 3;\n        }\n        int _5003 = min(_4846, 4);\n        end = _5003;\n        tries = _5003;\n    }\n    float s = -1.0;\n    float s2 = -1.0;\n    int found = -1;\n    float found_fresh = 0.0;\n    vec4 pa = vec4(0.0);\n    vec4 pb = vec4(0.0);\n    if (_4855)\n    {\n        pa = vec4(dot(world, fa_shadows[42].xyz), dot(world, fa_shadows[43].xyz), dot(n, fa_shadows[42].xyz), dot(n, fa_shadows[43].xyz));\n        float _5039 = clamp(dot(n, l), 0.0, 1.0);\n        float _5045 = sqrt(1.0 - (_5039 * _5039));\n        pb = vec4(dot(world, fa_shadows[44].xyz), dot(n, fa_shadows[44].xyz), _5045, min(_5045 / max(_5039, 0.20000000298023223876953125), 4.0));\n    }\n    vec2 param_6;\n    vec4 param_7;\n    vec4 param_8;\n    vec2 param_13;\n    vec4 param_14;\n    vec4 param_15;\n    float _5138;\n    int _5209;\n    float _5237;\n    for (int i = 0; i < tries; i++)\n    {\n        if (m >= end)\n        {\n            break;\n        }\n        vec2 uv = vec2(0.0);\n        vec4 rect = vec4(0.0);\n        vec4 z = vec4(0.0);\n        bool has = false;\n        bool none = false;\n        if (_4855)\n        {\n            int param_1 = m;\n            vec2 param_2 = pa.xy;\n            vec4 _5092 = fa_vsm_page_at(param_1, param_2);\n            float _5094 = _5092.w;\n            bool _5095 = _5094 >= 0.0;\n            has = _5095;\n            none = (_5094 > (-1.5)) && (!_5095);\n            if (_5095)\n            {\n                vec4 param_3 = _5092;\n                vec4 param_4 = pa;\n                vec4 param_5 = pb;\n                int _5115 = fa_vsm_lookup(param_3, param_4, param_5, param_6, param_7, param_8);\n                uv = param_6;\n                rect = param_7;\n                z = param_8;\n                m = _5115;\n            }\n        }\n        else\n        {\n            int param_9 = m;\n            vec3 param_10 = world;\n            vec3 param_11 = n;\n            vec3 param_12 = l;\n            bool _5131 = fa_shadow_cascade_at(param_9, param_10, param_11, param_12, param_13, param_14, param_15);\n            uv = param_13;\n            rect = param_14;\n            z = param_15;\n            has = _5131;\n        }\n        float v = -1.0;\n        if (wide)\n        {\n            _5138 = 3.5 * exp2(float(own - m));\n        }\n        else\n        {\n            _5138 = -1.0;\n        }\n        if (has)\n        {\n            vec2 param_16 = uv;\n            vec4 param_17 = rect;\n            float param_18 = z.x;\n            float param_19 = z.y;\n            float param_20 = z.z;\n            float param_21 = z.z * 0.25;\n            float param_22 = z.w;\n            vec3 param_23 = vec3(0.0);\n            int param_24 = _4890;\n            float param_25 = fa_shadows[25].w;\n            float param_26 = _5138;\n            float _5180 = fa_shadow_filter(param_16, param_17, param_18, param_19, param_20, param_21, param_22, param_23, param_24, param_25, param_26);\n            v = _5180;\n        }\n        if (wide)\n        {\n            wide = false;\n            if (!((v >= 0.0) && (v < 1.0)))\n            {\n                m = own;\n                continue;\n            }\n            s = v;\n            found = m;\n            found_fresh = fa_vsm_fresh;\n            t = 0.0;\n            break;\n        }\n        if (s >= 0.0)\n        {\n            s2 = v;\n            break;\n        }\n        if (v < 0.0)\n        {\n            if (none)\n            {\n                _5209 = end;\n            }\n            else\n            {\n                _5209 = m + 1;\n            }\n            m = _5209;\n            continue;\n        }\n        s = v;\n        found = m;\n        if (_4855)\n        {\n            found_fresh = fa_vsm_fresh;\n            if (m != own)\n            {\n                t = 0.0;\n            }\n        }\n        else\n        {\n            if (fa_shadows[25].y > 0.0)\n            {\n                if (m > 0)\n                {\n                    int param_27 = m - 1;\n                    _5237 = fa_shadow_split_at(param_27);\n                }\n                else\n                {\n                    _5237 = fa_shadows[28].w;\n                }\n                int param_28 = m;\n                float _5256 = fa_shadows[25].y * max(fa_shadow_split_at(param_28) - _5237, 9.9999997473787516355514526367188e-05);\n                int param_29 = m;\n                t = clamp((_4865 - (fa_shadow_split_at(param_29) - _5256)) / _5256, 0.0, 1.0);\n            }\n        }\n        if (t <= 0.0)\n        {\n            break;\n        }\n        m++;\n    }\n    fa_shadow_rmax = 16.0;\n    if (_4855)\n    {\n        fa_vsm_level = found;\n        fa_vsm_fresh = found_fresh;\n    }\n    if (s < 0.0)\n    {\n        return 1.0;\n    }\n    if (_4855)\n    {\n        if (s2 >= 0.0)\n        {\n            s = mix(s, s2, t);\n        }\n        float _5305 = max(fa_shadows[25].y, 0.0199999995529651641845703125) * fa_shadows[24].x;\n        return mix(s, 1.0, clamp((_4865 - (fa_shadows[24].x - _5305)) / _5305, 0.0, 1.0));\n    }\n    if (t > 0.0)\n    {\n        float _5326;\n        if ((found + 1) < _4846)\n        {\n            _5326 = (s2 < 0.0) ? s : s2;\n        }\n        else\n        {\n            _5326 = 1.0;\n        }\n        s = mix(s, _5326, t);\n    }\n    return s;\n}\n\nfloat fa_shadow_factor(vec3 n, vec3 l)\n{\n    bool rt_hit = false;\n    float rt_vis = 1.0;\n    fa_rt_tint = vec3(1.0);\n    bool _5516 = fa_mesh_fs_params[25].y > 0.5;\n    bool _5522;\n    if (_5516)\n    {\n        _5522 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _5522 = _5516;\n    }\n    if (_5522)\n    {\n        float _5536 = dot(fa_mesh_fs_params[29].xyz, fa_world_pos) + fa_mesh_fs_params[29].w;\n        vec4 _5544 = vec4(fa_world_pos, 1.0);\n        float _5550 = dot(fa_mesh_fs_params[28], _5544);\n        if (_5550 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _5569 = vec2(dot(fa_mesh_fs_params[26], _5544), dot(fa_mesh_fs_params[27], _5544)) / vec2(_5550);\n            float _5574 = (_5569.x * 0.5) + 0.5;\n            float _5578;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _5578 = (_5569.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _5578 = 0.5 - (_5569.y * 0.5);\n            }\n            bool _5594 = _5574 >= 0.0;\n            bool _5600;\n            if (_5594)\n            {\n                _5600 = _5574 < 1.0;\n            }\n            else\n            {\n                _5600 = _5594;\n            }\n            bool _5606;\n            if (_5600)\n            {\n                _5606 = _5578 >= 0.0;\n            }\n            else\n            {\n                _5606 = _5600;\n            }\n            bool _5612;\n            if (_5606)\n            {\n                _5612 = _5578 < 1.0;\n            }\n            else\n            {\n                _5612 = _5606;\n            }\n            if (_5612)\n            {\n                ivec2 _5628 = clamp(ivec2(vec2(_5574, _5578) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1));\n                vec4 _5635 = texelFetch(fa_screen_tex_fa_shadow_smp, _5628, 0);\n                bool _5638 = _5635.w > 0.5;\n                bool _5654;\n                if (_5638)\n                {\n                    _5654 = abs(_5536 - _5635.x) <= (((0.00200000009499490261077880859375 * _5536) + 0.00999999977648258209228515625) + fa_rt_slope);\n                }\n                else\n                {\n                    _5654 = _5638;\n                }\n                if (_5654)\n                {\n                    rt_hit = true;\n                    rt_vis = _5635.y;\n                    if (fa_mesh_fs_params[25].y > 1.5)\n                    {\n                        vec4 _5674 = texelFetch(fa_screen_tex_fa_shadow_smp, _5628 + ivec2(int(fa_mesh_fs_params[24].z), 0), 0);\n                        float _5675 = _5674.x;\n                        if (_5675 < 16777214.0)\n                        {\n                            float param = _5675;\n                            fa_rt_tint = fa_rt_unpack(param);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float sun = 1.0;\n    bool _5688 = fa_mesh_fs_params[25].z > 0.5;\n    if ((!rt_hit) || _5688)\n    {\n        vec3 param_1 = fa_world_pos;\n        vec3 param_2 = n;\n        vec3 param_3 = l;\n        float _5701 = fa_shadow_sun(param_1, param_2, param_3);\n        sun = _5701;\n    }\n    if (rt_hit)\n    {\n        float _5706;\n        if (_5688)\n        {\n            _5706 = min(rt_vis, sun);\n        }\n        else\n        {\n            _5706 = rt_vis;\n        }\n        return _5706;\n    }\n    return sun;\n}\n\nfloat fa_rt_local_tap(ivec2 p, ivec2 size, float d, float tol, float div, inout float best)\n{\n    ivec2 _5724 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5731 = texelFetch(fa_screen_tex_fa_shadow_smp, _5724, 0);\n    bool _5734 = _5731.w > 0.5;\n    bool _5744;\n    if (_5734)\n    {\n        _5744 = abs(d - _5731.x) <= tol;\n    }\n    else\n    {\n        _5744 = _5734;\n    }\n    if (_5744)\n    {\n        best = min(best, mod(floor(_5731.z / div), 256.0) * 0.0039215688593685626983642578125);\n        fa_rt_tap_px = _5724;\n    }\n    return best;\n}\n\nvec3 fa_vsm_face_coords(int face, vec3 v)\n{\n    if (face == 0)\n    {\n        return vec3(v.z, v.y, v.x);\n    }\n    if (face == 1)\n    {\n        return vec3(-v.z, v.y, -v.x);\n    }\n    if (face == 2)\n    {\n        return vec3(v.x, v.z, v.y);\n    }\n    if (face == 3)\n    {\n        return vec3(v.x, -v.z, -v.y);\n    }\n    if (face == 4)\n    {\n        return vec3(-v.x, v.y, v.z);\n    }\n    return vec3(v.x, v.y, -v.z);\n}\n\nint fa_vsm_light_lookup(int want, vec4 face, vec3 q, vec3 dq, vec4 biases, out vec2 uv, out vec4 rect, out vec4 z)\n{\n    uv = vec2(0.0);\n    rect = vec4(0.0);\n    z = vec4(0.0);\n    int _3921 = int(face.y + 0.5);\n    int _3932 = 32 >> _3921;\n    int _3935 = 32 >> ((want < _3921) ? _3921 : want);\n    int n = _3935;\n    vec2 _3947 = (q.xy / vec2((2.0 * face.z) * q.z)) + vec2(0.5);\n    ivec2 _3959 = ivec2(clamp(floor(_3947 * float(_3935)), vec2(0.0), vec2(float(_3935 - 1))));\n    ivec2 page = _3959;\n    int _3977 = (((((_3932 * _3932) - (_3935 * _3935)) * 4) / 3) + (_3959.y * _3935)) + _3959.x;\n    int param = int(face.x + 0.5) + (_3977 >> 2);\n    vec4 _3987 = fa_light_texel(param);\n    int _3990 = _3977 & 3;\n    float _3994;\n    if (_3990 == 0)\n    {\n        _3994 = _3987.x;\n    }\n    else\n    {\n        float _4002;\n        if (_3990 == 1)\n        {\n            _4002 = _3987.y;\n        }\n        else\n        {\n            float _4010;\n            if (_3990 == 2)\n            {\n                _4010 = _3987.z;\n            }\n            else\n            {\n                _4010 = _3987.w;\n            }\n            _4002 = _4010;\n        }\n        _3994 = _4002;\n    }\n    if (_3994 < 0.5)\n    {\n        return -1;\n    }\n    int _4029 = int(_3994 + 0.5);\n    int _4033 = (_4029 >> 14) & 15;\n    int _4035 = 32 >> _4033;\n    n = _4035;\n    float _4038 = float(_4035);\n    page = ivec2(clamp(floor(_3947 * _4038), vec2(0.0), vec2(float(_4035 - 1))));\n    int _4050 = (_4029 & 16383) - 1;\n    int _4055 = int(fa_shadows[44].w + 0.5);\n    float _4066 = ((2.0 * face.z) * q.z) / (_4038 * 128.0);\n    float _4071;\n    if (biases.y > 0.0)\n    {\n        _4071 = biases.y;\n    }\n    else\n    {\n        _4071 = 1.5 * _4066;\n    }\n    vec3 _4085 = q + (dq * _4071);\n    float _4093 = _4085.z;\n    int _4113 = _4050 / _4055;\n    vec2 _4123 = vec2(float(_4050 - (_4113 * _4055)), float(_4113)) * 136.0;\n    uv = ((_4123 + vec2(4.0)) + clamp(((((_4085.xy / vec2((2.0 * face.z) * max(_4093, 9.9999997473787516355514526367188e-05))) + vec2(0.5)) * float(n)) - vec2(page)) * 128.0, vec2(-4.0), vec2(132.0))) / fa_shadows[46].xy;\n    rect = vec4((_4123 + vec2(0.5)) / fa_shadows[46].xy, (_4123 + vec2(135.5)) / fa_shadows[46].xy);\n    float _4153;\n    if (biases.x > 0.0)\n    {\n        _4153 = biases.x;\n    }\n    else\n    {\n        _4153 = 1.5 * _4066;\n    }\n    z = vec4(_4093 - (_4153 * (1.0 + (0.5 * biases.z))), _4066, (_4066 * min(biases.z, 3.0)) * 0.5, 0.0);\n    fa_vsm_fresh = float(_4029 >> 18);\n    return _4033;\n}\n\nfloat fa_shadow_local(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool _4187 = fa_mesh_fs_params[5].z < 0.5;\n    bool _4194;\n    if (!_4187)\n    {\n        _4194 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _4194 = _4187;\n    }\n    if (_4194)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _4207 = fa_light_texel(param);\n    float _4208 = _4207.x;\n    if (_4208 < 0.0)\n    {\n        return 1.0;\n    }\n    int _4217 = int(_4208 + 0.5);\n    int param_1 = _4217;\n    vec4 _4221 = fa_light_texel(param_1);\n    int param_2 = _4217 + 1;\n    vec4 _4226 = fa_light_texel(param_2);\n    float fade = 1.0;\n    float _4229 = _4221.y;\n    if (_4229 > 0.0)\n    {\n        float _4246 = 1.0 - smoothstep(0.75 * _4229, _4229, length(world - fa_shadows[27].xyz));\n        fade = _4246;\n        if (_4246 <= 0.0)\n        {\n            return 1.0;\n        }\n    }\n    float _4254 = _4221.x;\n    bool _4255 = _4254 > 2.5;\n    int face = 0;\n    bool _4259 = _4254 > 3.5;\n    bool _4271;\n    if (!_4259)\n    {\n        bool _4264 = !_4255;\n        bool _4270;\n        if (_4264)\n        {\n            _4270 = _4254 > 1.5;\n        }\n        else\n        {\n            _4270 = _4264;\n        }\n        _4271 = _4270;\n    }\n    else\n    {\n        _4271 = _4259;\n    }\n    if (_4271)\n    {\n        vec3 param_3 = world - lpos;\n        face = fa_cube_face(param_3);\n    }\n    float _4285 = clamp(dot(n, l), 0.0, 1.0);\n    float _4291 = sqrt(1.0 - (_4285 * _4285));\n    int _4296 = int(_4221.z + 0.5);\n    vec2 uv = vec2(0.0);\n    vec4 rect = vec4(0.0);\n    vec4 z = vec4(0.0);\n    vec2 planes = vec2(0.0);\n    vec4 page_face = vec4(0.0);\n    vec4 biases = vec4(0.0);\n    vec3 q = vec3(0.0);\n    vec3 dq = vec3(0.0);\n    int own = 0;\n    bool wide = false;\n    int tries = 1;\n    if (_4255)\n    {\n        int param_4 = _4217 + 2;\n        vec4 _4315 = fa_light_texel(param_4);\n        int param_5 = (_4217 + 3) + face;\n        vec4 _4322 = fa_light_texel(param_5);\n        if (_4322.y < (-0.5))\n        {\n            return 1.0;\n        }\n        vec3 _4333 = world - lpos;\n        vec3 axis;\n        if (_4259)\n        {\n            int param_6 = face;\n            vec3 param_7 = _4333;\n            q = fa_vsm_face_coords(param_6, param_7);\n            int param_8 = face;\n            vec3 param_9 = n;\n            dq = fa_vsm_face_coords(param_8, param_9) * _4291;\n            int param_10 = face;\n            vec3 param_11 = n;\n            axis = fa_vsm_face_coords(param_10, param_11);\n        }\n        else\n        {\n            int param_12 = _4217 + 4;\n            vec3 _4363 = fa_light_texel(param_12).xyz;\n            int param_13 = _4217 + 5;\n            vec3 _4369 = fa_light_texel(param_13).xyz;\n            int param_14 = _4217 + 6;\n            vec3 _4375 = fa_light_texel(param_14).xyz;\n            q = vec3(dot(_4333, _4363), dot(_4333, _4369), dot(_4333, _4375));\n            vec3 _4395 = vec3(dot(n, _4363), dot(n, _4369), dot(n, _4375));\n            axis = _4395;\n            dq = _4395 * _4291;\n        }\n        planes = _4315.xy;\n        bool _4405 = q.z < _4315.x;\n        bool _4414;\n        if (!_4405)\n        {\n            _4414 = q.z > planes.y;\n        }\n        else\n        {\n            _4414 = _4405;\n        }\n        bool _4427;\n        if (!_4414)\n        {\n            _4427 = abs(q.x) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4427 = _4414;\n        }\n        bool _4440;\n        if (!_4427)\n        {\n            _4440 = abs(q.y) > (_4315.w * q.z);\n        }\n        else\n        {\n            _4440 = _4427;\n        }\n        if (_4440)\n        {\n            return 1.0;\n        }\n        float _4447 = clamp(axis.z, -1.0, 1.0);\n        biases = vec4(_4226.xy, min(sqrt(1.0 - (_4447 * _4447)) / max(abs(dot(n, _4333)) / max(q.z, 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0), 0.0);\n        page_face = vec4(_4322.xy, _4315.w, 0.0);\n        int _4520 = clamp(int(floor(log2(max(max((fa_shadows[45].x * dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz)) + fa_shadows[45].y, 0.0) / max(_4315.z * q.z, 9.999999717180685365747194737196e-10), 9.9999999747524270787835121154785e-07)) + _4226.z)), int(_4322.z + 0.5), 5);\n        own = _4520;\n        bool _4525 = (_4296 == 2) && (_4520 < 5);\n        wide = _4525;\n        tries = _4525 ? 2 : 1;\n        fa_shadow_rmax = 3.5;\n    }\n    else\n    {\n        int _4534 = (_4217 + 2) + (face * 6);\n        int param_15 = _4534;\n        int param_16 = _4534 + 1;\n        int param_17 = _4534 + 3;\n        vec4 _4548 = fa_light_texel(param_17);\n        int param_18 = _4534 + 4;\n        rect = fa_light_texel(param_18);\n        int param_19 = _4534 + 5;\n        vec4 _4557 = fa_light_texel(param_19);\n        float _4569 = _4557.x * max(dot(_4548, vec4(world, 1.0)), 0.001000000047497451305389404296875);\n        float _4586 = clamp(dot(n, _4548.xyz), -1.0, 1.0);\n        float _4605 = min(sqrt(1.0 - (_4586 * _4586)) / max(abs(dot(n, world - lpos)) / max(dot(_4548, vec4(world, 1.0)), 0.001000000047497451305389404296875), 0.20000000298023223876953125), 4.0);\n        float _4608 = _4226.y;\n        float _4610;\n        if (_4608 > 0.0)\n        {\n            _4610 = _4608;\n        }\n        else\n        {\n            _4610 = 1.5 * _4569;\n        }\n        vec4 _4630 = vec4(world + (n * (_4610 * _4291)), 1.0);\n        float _4634 = dot(_4548, _4630);\n        if (_4634 < _4557.y)\n        {\n            return 1.0;\n        }\n        vec2 _4651 = vec2(dot(fa_light_texel(param_15), _4630), dot(fa_light_texel(param_16), _4630)) / vec2(_4634);\n        uv = _4651;\n        bool _4656 = _4651.x < rect.x;\n        bool _4665;\n        if (!_4656)\n        {\n            _4665 = uv.x > rect.z;\n        }\n        else\n        {\n            _4665 = _4656;\n        }\n        bool _4674;\n        if (!_4665)\n        {\n            _4674 = uv.y < rect.y;\n        }\n        else\n        {\n            _4674 = _4665;\n        }\n        bool _4683;\n        if (!_4674)\n        {\n            _4683 = uv.y > rect.w;\n        }\n        else\n        {\n            _4683 = _4674;\n        }\n        if (_4683)\n        {\n            return 1.0;\n        }\n        float _4689 = _4226.x;\n        float _4691;\n        if (_4689 > 0.0)\n        {\n            _4691 = _4689;\n        }\n        else\n        {\n            _4691 = 1.5 * _4569;\n        }\n        z = vec4(_4634 - (_4691 * (1.0 + (0.5 * _4605))), _4569, (_4569 * min(_4605, 3.0)) * 0.5, 0.0);\n        planes = _4557.yz;\n    }\n    float s = -1.0;\n    int _4731;\n    vec2 param_25;\n    vec4 param_26;\n    vec4 param_27;\n    float _4763;\n    for (int i = 0; i < tries; i++)\n    {\n        int got = 0;\n        if (_4255)\n        {\n            if (wide)\n            {\n                _4731 = min((own + 2), 5);\n            }\n            else\n            {\n                _4731 = own;\n            }\n            int param_20 = _4731;\n            vec4 param_21 = page_face;\n            vec3 param_22 = q;\n            vec3 param_23 = dq;\n            vec4 param_24 = biases;\n            int _4752 = fa_vsm_light_lookup(param_20, param_21, param_22, param_23, param_24, param_25, param_26, param_27);\n            uv = param_25;\n            rect = param_26;\n            z = param_27;\n            got = _4752;\n            if (_4752 < 0)\n            {\n                wide = false;\n                continue;\n            }\n        }\n        if (wide)\n        {\n            _4763 = 3.5 * exp2(float(own - got));\n        }\n        else\n        {\n            _4763 = -1.0;\n        }\n        vec2 param_28 = uv;\n        vec4 param_29 = rect;\n        float param_30 = z.x;\n        float param_31 = z.y;\n        float param_32 = 1.0;\n        float param_33 = planes.y * 0.25;\n        float param_34 = z.z;\n        vec3 param_35 = vec3(1.0, planes);\n        int param_36 = _4296;\n        float param_37 = _4221.w;\n        float param_38 = _4763;\n        float _4806 = fa_shadow_filter(param_28, param_29, param_30, param_31, param_32, param_33, param_34, param_35, param_36, param_37, param_38);\n        if (wide)\n        {\n            wide = false;\n            if (!(_4806 < 1.0))\n            {\n                continue;\n            }\n        }\n        s = _4806;\n        if (_4255)\n        {\n            fa_vsm_level = got;\n        }\n        break;\n    }\n    fa_shadow_rmax = 16.0;\n    float _4826;\n    if (s < 0.0)\n    {\n        _4826 = 1.0;\n    }\n    else\n    {\n        _4826 = mix(1.0, s, fade);\n    }\n    return _4826;\n}\n\nfloat fa_shadow_local_rt(int li, vec3 lpos, vec3 world, vec3 n, vec3 l)\n{\n    bool traced = false;\n    float best = 2.0;\n    fa_rt_tint = vec3(1.0);\n    bool _6107 = fa_mesh_fs_params[25].w > 0.5;\n    bool _6113;\n    if (_6107)\n    {\n        _6113 = fa_mesh_fs_params[5].z > 0.5;\n    }\n    else\n    {\n        _6113 = _6107;\n    }\n    bool _6119;\n    if (_6113)\n    {\n        _6119 = fa_shadows[29].x > 0.5;\n    }\n    else\n    {\n        _6119 = _6113;\n    }\n    if (_6119)\n    {\n        int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n        vec4 _6131 = fa_light_texel(param);\n        float _6132 = _6131.z;\n        if (_6132 > 0.5)\n        {\n            traced = true;\n            float _6145 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n            float _6150 = fa_rt_slope;\n            float _6151 = ((0.00200000009499490261077880859375 * _6145) + 0.00999999977648258209228515625) + _6150;\n            vec4 _6157 = vec4(world, 1.0);\n            float _6162 = dot(fa_mesh_fs_params[28], _6157);\n            if (_6162 > 9.9999997473787516355514526367188e-05)\n            {\n                vec2 _6179 = vec2(dot(fa_mesh_fs_params[26], _6157), dot(fa_mesh_fs_params[27], _6157)) / vec2(_6162);\n                float _6184 = (_6179.x * 0.5) + 0.5;\n                float _6188;\n                if (fa_mesh_fs_params[24].y > 0.5)\n                {\n                    _6188 = (_6179.y * 0.5) + 0.5;\n                }\n                else\n                {\n                    _6188 = 0.5 - (_6179.y * 0.5);\n                }\n                bool _6204 = _6184 >= 0.0;\n                bool _6210;\n                if (_6204)\n                {\n                    _6210 = _6184 < 1.0;\n                }\n                else\n                {\n                    _6210 = _6204;\n                }\n                bool _6216;\n                if (_6210)\n                {\n                    _6216 = _6188 >= 0.0;\n                }\n                else\n                {\n                    _6216 = _6210;\n                }\n                bool _6222;\n                if (_6216)\n                {\n                    _6222 = _6188 < 1.0;\n                }\n                else\n                {\n                    _6222 = _6216;\n                }\n                if (_6222)\n                {\n                    ivec2 _6229 = ivec2(fa_mesh_fs_params[24].zw);\n                    ivec2 _6240 = clamp(ivec2(vec2(_6184, _6188) * fa_mesh_fs_params[24].zw), ivec2(0), _6229 - ivec2(1));\n                    bool _6243 = _6132 < 1.5;\n                    float _6244;\n                    if (_6243)\n                    {\n                        _6244 = 1.0;\n                    }\n                    else\n                    {\n                        _6244 = (_6132 < 2.5) ? 256.0 : 65536.0;\n                    }\n                    vec4 _6258 = texelFetch(fa_screen_tex_fa_shadow_smp, _6240, 0);\n                    bool _6261 = _6258.w > 0.5;\n                    bool _6271;\n                    if (_6261)\n                    {\n                        _6271 = abs(_6145 - _6258.x) <= _6151;\n                    }\n                    else\n                    {\n                        _6271 = _6261;\n                    }\n                    if (_6271)\n                    {\n                        best = mod(floor(_6258.z / _6244), 256.0) * 0.0039215688593685626983642578125;\n                        fa_rt_tap_px = _6240;\n                    }\n                    else\n                    {\n                        ivec2 param_1 = _6240 + ivec2(-1);\n                        ivec2 param_2 = _6229;\n                        float param_3 = _6145;\n                        float param_4 = _6151;\n                        float param_5 = _6244;\n                        float param_6 = best;\n                        float _6296 = fa_rt_local_tap(param_1, param_2, param_3, param_4, param_5, param_6);\n                        best = _6296;\n                        ivec2 param_7 = _6240 + ivec2(0, -1);\n                        ivec2 param_8 = _6229;\n                        float param_9 = _6145;\n                        float param_10 = _6151;\n                        float param_11 = _6244;\n                        float param_12 = _6296;\n                        float _6310 = fa_rt_local_tap(param_7, param_8, param_9, param_10, param_11, param_12);\n                        best = _6310;\n                        ivec2 param_13 = _6240 + ivec2(1, -1);\n                        ivec2 param_14 = _6229;\n                        float param_15 = _6145;\n                        float param_16 = _6151;\n                        float param_17 = _6244;\n                        float param_18 = _6310;\n                        float _6324 = fa_rt_local_tap(param_13, param_14, param_15, param_16, param_17, param_18);\n                        best = _6324;\n                        ivec2 param_19 = _6240 + ivec2(-1, 0);\n                        ivec2 param_20 = _6229;\n                        float param_21 = _6145;\n                        float param_22 = _6151;\n                        float param_23 = _6244;\n                        float param_24 = _6324;\n                        float _6338 = fa_rt_local_tap(param_19, param_20, param_21, param_22, param_23, param_24);\n                        best = _6338;\n                        ivec2 param_25 = _6240 + ivec2(1, 0);\n                        ivec2 param_26 = _6229;\n                        float param_27 = _6145;\n                        float param_28 = _6151;\n                        float param_29 = _6244;\n                        float param_30 = _6338;\n                        float _6352 = fa_rt_local_tap(param_25, param_26, param_27, param_28, param_29, param_30);\n                        best = _6352;\n                        ivec2 param_31 = _6240 + ivec2(-1, 1);\n                        ivec2 param_32 = _6229;\n                        float param_33 = _6145;\n                        float param_34 = _6151;\n                        float param_35 = _6244;\n                        float param_36 = _6352;\n                        float _6366 = fa_rt_local_tap(param_31, param_32, param_33, param_34, param_35, param_36);\n                        best = _6366;\n                        ivec2 param_37 = _6240 + ivec2(0, 1);\n                        ivec2 param_38 = _6229;\n                        float param_39 = _6145;\n                        float param_40 = _6151;\n                        float param_41 = _6244;\n                        float param_42 = _6366;\n                        float _6380 = fa_rt_local_tap(param_37, param_38, param_39, param_40, param_41, param_42);\n                        best = _6380;\n                        ivec2 param_43 = _6240 + ivec2(1);\n                        ivec2 param_44 = _6229;\n                        float param_45 = _6145;\n                        float param_46 = _6151;\n                        float param_47 = _6244;\n                        float param_48 = _6380;\n                        float _6394 = fa_rt_local_tap(param_43, param_44, param_45, param_46, param_47, param_48);\n                        best = _6394;\n                    }\n                    if ((fa_mesh_fs_params[25].w > 1.5) && (best <= 1.0))\n                    {\n                        vec4 _6413 = texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_tap_px + ivec2(_6229.x, 0), 0);\n                        float _6417;\n                        if (_6243)\n                        {\n                            _6417 = _6413.y;\n                        }\n                        else\n                        {\n                            float _6425;\n                            if (_6132 < 2.5)\n                            {\n                                _6425 = _6413.z;\n                            }\n                            else\n                            {\n                                _6425 = _6413.w;\n                            }\n                            _6417 = _6425;\n                        }\n                        if (_6417 < 16777214.0)\n                        {\n                            float param_49 = _6417;\n                            fa_rt_tint = fa_rt_unpack(param_49);\n                        }\n                    }\n                }\n            }\n        }\n    }\n    float m = 1.0;\n    bool _6444 = !traced;\n    bool _6451;\n    if (!_6444)\n    {\n        _6451 = fa_mesh_fs_params[25].z > 0.5;\n    }\n    else\n    {\n        _6451 = _6444;\n    }\n    if (_6451)\n    {\n        int param_50 = li;\n        vec3 param_51 = lpos;\n        vec3 param_52 = world;\n        vec3 param_53 = n;\n        vec3 param_54 = l;\n        float _6464 = fa_shadow_local(param_50, param_51, param_52, param_53, param_54);\n        m = _6464;\n    }\n    if (traced && (best <= 1.0))\n    {\n        return min(best, m);\n    }\n    return m;\n}\n\nfloat fa_contact_shadow(int li, vec3 world, vec3 gn, vec3 l, float dist)\n{\n    bool _8595 = fa_mesh_fs_params[24].x < 0.5;\n    bool _8602;\n    if (!_8595)\n    {\n        _8602 = fa_shadows[29].x < 0.5;\n    }\n    else\n    {\n        _8602 = _8595;\n    }\n    if (_8602)\n    {\n        return 1.0;\n    }\n    int param = (int(fa_shadows[29].x + 0.5) - 1) + li;\n    vec4 _8615 = fa_light_texel(param);\n    float _8616 = _8615.y;\n    float len = _8616;\n    if (_8616 <= 0.0)\n    {\n        return 1.0;\n    }\n    bool _8626 = fa_mesh_fs_params[71].x > 0.0;\n    bool _8634;\n    if (_8626)\n    {\n        _8634 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _8634 = _8626;\n    }\n    vec4 _8635;\n    if (_8634)\n    {\n        _8635 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _8635 = fa_mesh_fs_params[0];\n    }\n    float _8646 = length(world - _8635.xyz);\n    float _8655 = 1.0 - smoothstep(0.5 * fa_mesh_fs_params[25].x, fa_mesh_fs_params[25].x, _8646);\n    if (_8655 <= 0.0)\n    {\n        return 1.0;\n    }\n    float _8661 = len;\n    float _8664 = min(_8661, 0.89999997615814208984375 * dist);\n    len = _8664;\n    float _8669 = 0.004999999888241291046142578125 + (0.0030000000260770320892333984375 * _8646);\n    float _8674 = _8669 + (0.5 * _8664);\n    vec3 _8680 = world + (gn * _8669);\n    float _8682 = fa_shadow_noise();\n    float occ = 0.0;\n    float _8743;\n    for (int k = 0; k < 12; k++)\n    {\n        float _8697 = (float(k) + _8682) * 0.083333335816860198974609375;\n        vec3 _8705 = _8680 + (l * (_8697 * len));\n        vec4 _8711 = vec4(_8705, 1.0);\n        float _8716 = dot(fa_mesh_fs_params[28], _8711);\n        if (_8716 < 9.9999997473787516355514526367188e-05)\n        {\n            break;\n        }\n        vec2 _8734 = vec2(dot(fa_mesh_fs_params[26], _8711), dot(fa_mesh_fs_params[27], _8711)) / vec2(_8716);\n        float _8738 = _8734.x * 0.5;\n        float _8739 = _8738 + 0.5;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _8743 = (_8734.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _8743 = 0.5 - (_8734.y * 0.5);\n        }\n        bool _8759 = _8739 < 0.0;\n        bool _8766;\n        if (!_8759)\n        {\n            _8766 = _8739 >= 1.0;\n        }\n        else\n        {\n            _8766 = _8759;\n        }\n        bool _8773;\n        if (!_8766)\n        {\n            _8773 = _8743 < 0.0;\n        }\n        else\n        {\n            _8773 = _8766;\n        }\n        bool _8780;\n        if (!_8773)\n        {\n            _8780 = _8743 >= 1.0;\n        }\n        else\n        {\n            _8780 = _8773;\n        }\n        if (_8780)\n        {\n            break;\n        }\n        vec4 _8804 = texelFetch(fa_screen_tex_fa_shadow_smp, clamp(ivec2(vec2(_8739, _8743) * fa_mesh_fs_params[24].zw), ivec2(0), ivec2(fa_mesh_fs_params[24].zw) - ivec2(1)), 0);\n        if (_8804.w < 0.5)\n        {\n            continue;\n        }\n        float _8822 = (dot(fa_mesh_fs_params[29].xyz, _8705) + fa_mesh_fs_params[29].w) - _8804.x;\n        if ((_8822 > _8669) && (_8822 < _8674))\n        {\n            occ = max(occ, (1.0 - (_8697 * _8697)) * smoothstep(0.0, 0.0500000007450580596923828125, min(min(_8739, 0.5 - _8738), min(_8743, 1.0 - _8743))));\n        }\n    }\n    return 1.0 - (occ * _8655);\n}\n\nLightSample fa_light_shadowed(int li, vec3 world_pos, vec3 gn, vec3 seen, vec3 coat, bool shadow_always)\n{\n    int param = li;\n    float _9520 = fa_baked_keep(param);\n    if (_9520 <= 0.0)\n    {\n        int param_1 = li;\n        return LightSample(vec3(0.0, 1.0, 0.0), vec3(0.0), 0.0, 1.0, 0.0, int(fa_light_type(param_1) + 0.5));\n    }\n    int param_2 = li;\n    vec3 param_3 = world_pos;\n    vec3 param_4 = gn;\n    LightSample _9546 = fa_light_sample_n(param_2, param_3, param_4);\n    vec3 _17114 = _9546.color;\n    float _17115 = _9546.attenuation;\n    float _17116 = _9546.shadow;\n    fa_rt_tint = vec3(1.0);\n    bool _9550 = shadow_always || fa_light_is_area;\n    bool _9557;\n    if (!_9550)\n    {\n        _9557 = fa_shadows[27].w > 0.5;\n    }\n    else\n    {\n        _9557 = _9550;\n    }\n    bool _9566;\n    if (!_9557)\n    {\n        _9566 = dot(seen, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9566 = _9557;\n    }\n    bool _9575;\n    if (!_9566)\n    {\n        _9575 = dot(coat, _9546.direction) > 0.0;\n    }\n    else\n    {\n        _9575 = _9566;\n    }\n    bool _9582;\n    if (_9575)\n    {\n        _9582 = _9546.type == 0;\n    }\n    else\n    {\n        _9582 = _9575;\n    }\n    if (_9582 && (li == 0))\n    {\n        vec3 param_5 = gn;\n        vec3 param_6 = _9546.direction;\n        float _9593 = fa_shadow_factor(param_5, param_6);\n        _17116 = _9593;\n        _17114 = (_17114 * _9593) * fa_rt_tint;\n    }\n    else\n    {\n        bool _9610;\n        if (_9575)\n        {\n            _9610 = _9546.type != 0;\n        }\n        else\n        {\n            _9610 = _9575;\n        }\n        bool _9616;\n        if (_9610)\n        {\n            _9616 = _17115 > 0.0;\n        }\n        else\n        {\n            _9616 = _9610;\n        }\n        if (_9616)\n        {\n            int param_7 = li;\n            int param_8 = fa_light_base(param_7);\n            int param_9 = li;\n            vec3 param_10 = fa_light_texel(param_8).xyz;\n            vec3 param_11 = world_pos;\n            vec3 param_12 = gn;\n            vec3 param_13 = _9546.direction;\n            float _9635 = fa_shadow_local_rt(param_9, param_10, param_11, param_12, param_13);\n            _17116 = _9635;\n            _17114 = (_17114 * _9635) * fa_rt_tint;\n        }\n    }\n    fa_light_tint *= fa_rt_tint;\n    bool _9654;\n    if (_9575)\n    {\n        _9654 = fa_mesh_fs_params[24].x > 0.5;\n    }\n    else\n    {\n        _9654 = _9575;\n    }\n    bool _9660;\n    if (_9654)\n    {\n        _9660 = _17115 > 0.0;\n    }\n    else\n    {\n        _9660 = _9654;\n    }\n    if (_9660)\n    {\n        float _9667;\n        if (_9546.type == 0)\n        {\n            _9667 = 1000000000.0;\n        }\n        else\n        {\n            _9667 = _9546._distance;\n        }\n        int param_14 = li;\n        vec3 param_15 = world_pos;\n        vec3 param_16 = gn;\n        vec3 param_17 = _9546.direction;\n        float param_18 = _9667;\n        float _9685 = fa_contact_shadow(param_14, param_15, param_16, param_17, param_18);\n        _17116 *= _9685;\n        _17114 *= _9685;\n    }\n    float _9698 = _17115;\n    float _9699 = _9698 * _9520;\n    _17115 = _9699;\n    vec3 _9703 = _17114;\n    vec3 _9704 = _9703 * _9520;\n    _17114 = _9704;\n    return LightSample(_9546.direction, _9704, _9699, _17116, _9546._distance, _9546.type);\n}\n\nvec3 fa_ltc_tangent(vec3 n, vec3 v)\n{\n    vec3 _9775 = v - (n * dot(v, n));\n    vec3 t = _9775;\n    float _9779 = dot(_9775, _9775);\n    float l2 = _9779;\n    if (_9779 < 1.0000000133514319600180897396058e-10)\n    {\n        vec3 _9789;\n        if (abs(n.z) < 0.999000012874603271484375)\n        {\n            _9789 = cross(n, vec3(0.0, 0.0, 1.0));\n        }\n        else\n        {\n            _9789 = cross(n, vec3(1.0, 0.0, 0.0));\n        }\n        t = _9789;\n        l2 = dot(_9789, _9789);\n    }\n    return t * inversesqrt(l2);\n}\n\nvec3 fa_ltc_local(vec3 t1, vec3 n, vec3 p)\n{\n    return vec3(dot(t1, p), dot(cross(n, t1), p), dot(n, p));\n}\n\nvec2 fa_ltc_uv(float roughness, float ndv)\n{\n    return ((vec2(clamp((roughness - 0.0500000007450580596923828125) * 1.0526316165924072265625, 0.0, 1.0), sqrt(clamp(1.0 - ndv, 0.0, 1.0))) * 63.0) + vec2(0.5)) * vec2(0.015625);\n}\n\nvec3 fa_oct_vertex(int j, vec3 pc, vec3 ex, vec3 ey)\n{\n    float _10176;\n    if ((j == 0) || (j == 7))\n    {\n        _10176 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10186;\n        if ((j == 3) || (j == 4))\n        {\n            _10186 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10186 = ((j == 1) || (j == 6)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10176 = _10186;\n    }\n    float _10207;\n    if ((j == 1) || (j == 2))\n    {\n        _10207 = 0.92387950420379638671875;\n    }\n    else\n    {\n        float _10216;\n        if ((j == 5) || (j == 6))\n        {\n            _10216 = -0.92387950420379638671875;\n        }\n        else\n        {\n            _10216 = ((j == 0) || (j == 3)) ? 0.3826834261417388916015625 : (-0.3826834261417388916015625);\n        }\n        _10207 = _10216;\n    }\n    return (pc + (ex * _10176)) + (ey * _10207);\n}\n\nvec3 fa_ltc_edge_vector(vec3 a, vec3 b)\n{\n    float _9824 = dot(a, a);\n    float _9828 = dot(b, b);\n    if ((_9824 < 1.0000000195414813782625560981111e-24) || (_9828 < 1.0000000195414813782625560981111e-24))\n    {\n        return vec3(0.0);\n    }\n    vec3 _9842 = a * inversesqrt(_9824);\n    vec3 _9847 = b * inversesqrt(_9828);\n    float _9851 = dot(_9842, _9847);\n    float _9854 = abs(_9851);\n    float g = (((((((((((0.0416471660137176513671875 * _9854) - 0.1924748718738555908203125) * _9854) + 0.4179156124591827392578125) * _9854) - 0.616057217121124267578125) * _9854) + 0.777722418308258056640625) * _9854) - 0.999542415142059326171875) * _9854) + 1.570791721343994140625;\n    if (_9851 < 0.0)\n    {\n        g = (3.1415927410125732421875 * inversesqrt(max(1.0 - (_9851 * _9851), 1.0000000116860974230803549289703e-07))) - g;\n    }\n    return cross(_9842, _9847) * g;\n}\n\nvoid fa_ltc_clip_edge(vec3 a, vec3 b, inout vec3 sum, inout vec3 leave, inout vec3 enter, inout vec2 seen)\n{\n    bool _9911 = a.z > 0.0;\n    bool _9915 = b.z > 0.0;\n    if (_9911 && _9915)\n    {\n        vec3 param = a;\n        vec3 param_1 = b;\n        sum += fa_ltc_edge_vector(param, param_1);\n    }\n    else\n    {\n        if (_9911 != _9915)\n        {\n            vec3 _9950 = a + ((b - a) * (a.z / (a.z - b.z)));\n            _9950.z = 0.0;\n            if (_9911)\n            {\n                vec3 param_2 = a;\n                vec3 param_3 = _9950;\n                sum += fa_ltc_edge_vector(param_2, param_3);\n                leave = _9950;\n                seen.x = 1.0;\n            }\n            else\n            {\n                vec3 param_4 = _9950;\n                vec3 param_5 = b;\n                sum += fa_ltc_edge_vector(param_4, param_5);\n                enter = _9950;\n                seen.y = 1.0;\n            }\n        }\n    }\n}\n\nfloat fa_ltc_quad(vec4 abcd, vec3 p0, vec3 p1, vec3 p2, vec3 p3)\n{\n    vec3 _9999 = vec3((abcd.x * p0.x) + (abcd.y * p0.z), p0.y, (abcd.z * p0.x) + (abcd.w * p0.z));\n    vec3 _10025 = vec3((abcd.x * p1.x) + (abcd.y * p1.z), p1.y, (abcd.z * p1.x) + (abcd.w * p1.z));\n    vec3 _10051 = vec3((abcd.x * p2.x) + (abcd.y * p2.z), p2.y, (abcd.z * p2.x) + (abcd.w * p2.z));\n    vec3 _10077 = vec3((abcd.x * p3.x) + (abcd.y * p3.z), p3.y, (abcd.z * p3.x) + (abcd.w * p3.z));\n    vec3 sum = vec3(0.0);\n    vec3 leave = vec3(0.0);\n    vec3 enter = vec3(0.0);\n    vec3 param = _9999;\n    vec3 param_1 = _10025;\n    vec3 param_2 = vec3(0.0);\n    vec3 param_3 = vec3(0.0);\n    vec3 param_4 = vec3(0.0);\n    vec2 param_5 = vec2(0.0);\n    fa_ltc_clip_edge(param, param_1, param_2, param_3, param_4, param_5);\n    sum = param_2;\n    leave = param_3;\n    enter = param_4;\n    vec3 param_6 = _10025;\n    vec3 param_7 = _10051;\n    vec3 param_8 = param_2;\n    vec3 param_9 = param_3;\n    vec3 param_10 = param_4;\n    vec2 param_11 = param_5;\n    fa_ltc_clip_edge(param_6, param_7, param_8, param_9, param_10, param_11);\n    sum = param_8;\n    leave = param_9;\n    enter = param_10;\n    vec3 param_12 = _10051;\n    vec3 param_13 = _10077;\n    vec3 param_14 = param_8;\n    vec3 param_15 = param_9;\n    vec3 param_16 = param_10;\n    vec2 param_17 = param_11;\n    fa_ltc_clip_edge(param_12, param_13, param_14, param_15, param_16, param_17);\n    sum = param_14;\n    leave = param_15;\n    enter = param_16;\n    vec3 param_18 = _10077;\n    vec3 param_19 = _9999;\n    vec3 param_20 = param_14;\n    vec3 param_21 = param_15;\n    vec3 param_22 = param_16;\n    vec2 param_23 = param_17;\n    fa_ltc_clip_edge(param_18, param_19, param_20, param_21, param_22, param_23);\n    sum = param_20;\n    leave = param_21;\n    enter = param_22;\n    if ((param_23.x * param_23.y) > 0.5)\n    {\n        vec3 param_24 = leave;\n        vec3 param_25 = enter;\n        sum += fa_ltc_edge_vector(param_24, param_25);\n    }\n    return sum.z * 0.15915493667125701904296875;\n}\n\nvec2 fa_area_forms(vec4 m, float shape, vec3 pc, vec3 ex, vec3 ey)\n{\n    int _10245 = ((shape < 0.5) || (shape > 1.5)) ? 1 : 3;\n    vec2 sum = vec2(0.0);\n    int _10263;\n    for (int k = 0; k < (2 * _10245); k++)\n    {\n        bool _10260 = k >= _10245;\n        if (_10260)\n        {\n            _10263 = k - _10245;\n        }\n        else\n        {\n            _10263 = k;\n        }\n        vec3 p0 = (pc - ex) - ey;\n        vec3 p1 = (pc + ex) - ey;\n        vec3 p2 = (pc + ex) + ey;\n        vec3 p3 = (pc - ex) + ey;\n        if (_10245 == 3)\n        {\n            int param = 0;\n            vec3 param_1 = pc;\n            vec3 param_2 = ex;\n            vec3 param_3 = ey;\n            p0 = fa_oct_vertex(param, param_1, param_2, param_3);\n            int _10309 = 2 * _10263;\n            int param_4 = _10309 + 1;\n            vec3 param_5 = pc;\n            vec3 param_6 = ex;\n            vec3 param_7 = ey;\n            p1 = fa_oct_vertex(param_4, param_5, param_6, param_7);\n            int param_8 = _10309 + 2;\n            vec3 param_9 = pc;\n            vec3 param_10 = ex;\n            vec3 param_11 = ey;\n            p2 = fa_oct_vertex(param_8, param_9, param_10, param_11);\n            int param_12 = _10309 + 3;\n            vec3 param_13 = pc;\n            vec3 param_14 = ex;\n            vec3 param_15 = ey;\n            p3 = fa_oct_vertex(param_12, param_13, param_14, param_15);\n        }\n        bvec4 _10346 = bvec4(_10260);\n        vec4 param_16 = vec4(_10346.x ? m.x : vec4(1.0, 0.0, 0.0, 1.0).x, _10346.y ? m.y : vec4(1.0, 0.0, 0.0, 1.0).y, _10346.z ? m.z : vec4(1.0, 0.0, 0.0, 1.0).z, _10346.w ? m.w : vec4(1.0, 0.0, 0.0, 1.0).w);\n        vec3 param_17 = p0;\n        vec3 param_18 = p1;\n        vec3 param_19 = p2;\n        vec3 param_20 = p3;\n        float _10357 = fa_ltc_quad(param_16, param_17, param_18, param_19, param_20);\n        if (_10260)\n        {\n            vec2 _17469 = sum;\n            _17469.y = _17469.y + _10357;\n            sum = _17469;\n        }\n        else\n        {\n            vec2 _17472 = sum;\n            _17472.x = _17472.x + _10357;\n            sum = _17472;\n        }\n    }\n    return abs(sum);\n}\n\nvec3 fa_area_shade(int li, vec3 world_pos, vec3 n, vec3 v, vec3 diffuse_color, vec3 f0, float f90, float roughness, float ndv, float window)\n{\n    int param = li;\n    int _10381 = fa_light_base(param);\n    int param_1 = _10381;\n    int param_2 = _10381 + 1;\n    int param_3 = _10381 + 2;\n    int param_4 = _10381 + 4;\n    vec4 _10403 = fa_light_texel(param_4);\n    int param_5 = _10381 + 5;\n    vec4 _10408 = fa_light_texel(param_5);\n    int param_6 = _10381 + 6;\n    vec4 _10413 = fa_light_texel(param_6);\n    float _10414 = _10413.w;\n    vec3 _10419 = fa_light_texel(param_1).xyz - world_pos;\n    bool _10421 = _10414 < 1.5;\n    bool _10428;\n    if (_10421)\n    {\n        _10428 = dot(normalize(fa_light_texel(param_3).xyz), _10419) >= 0.0;\n    }\n    else\n    {\n        _10428 = _10421;\n    }\n    if (_10428)\n    {\n        return vec3(0.0);\n    }\n    bool _10437 = (_10414 > 0.5) && _10421;\n    float _10441 = _10437 ? 1.0539000034332275390625 : 1.0;\n    vec3 _10444 = _10403.xyz;\n    float _10446 = _10403.w;\n    vec3 _10452 = _10408.xyz;\n    float _10454 = _10408.w;\n    vec3 up = _10452 * (_10454 * _10441);\n    float _10460;\n    if (_10437)\n    {\n        _10460 = (3.1415927410125732421875 * _10446) * _10446;\n    }\n    else\n    {\n        _10460 = (4.0 * _10446) * _10454;\n    }\n    if (_10414 > 1.5)\n    {\n        vec3 _10486 = cross(_10444, -_10419);\n        vec3 perp = _10486;\n        float _10490 = dot(_10486, _10486);\n        vec3 _10493;\n        if (_10490 > 1.0000000133514319600180897396058e-10)\n        {\n            _10493 = perp * inversesqrt(_10490);\n        }\n        else\n        {\n            _10493 = _10452;\n        }\n        perp = _10493;\n        up = _10493 * _10454;\n    }\n    float _10514 = max(_10460, 9.9999999747524270787835121154785e-07);\n    vec3 param_7 = n;\n    vec3 param_8 = v;\n    vec3 _10524 = fa_ltc_tangent(param_7, param_8);\n    vec3 param_9 = _10524;\n    vec3 param_10 = n;\n    vec3 param_11 = _10419;\n    vec3 param_12 = _10524;\n    vec3 param_13 = n;\n    vec3 param_14 = _10444 * (_10446 * _10441);\n    vec3 param_15 = _10524;\n    vec3 param_16 = n;\n    vec3 param_17 = up;\n    float param_18 = roughness;\n    float param_19 = ndv;\n    vec2 _10555 = fa_ltc_uv(param_18, param_19) * 64.0;\n    vec2 param_20 = _10555;\n    vec2 param_21 = _10555 + vec2(64.0, 0.0);\n    vec4 _10565 = fa_atlas_fetch(param_21);\n    vec4 param_22 = fa_atlas_fetch(param_20);\n    float param_23 = _10414;\n    vec3 param_24 = fa_ltc_local(param_9, param_10, param_11);\n    vec3 param_25 = fa_ltc_local(param_12, param_13, param_14);\n    vec3 param_26 = fa_ltc_local(param_15, param_16, param_17);\n    vec2 _10577 = fa_area_forms(param_22, param_23, param_24, param_25, param_26);\n    return (((diffuse_color * _10577.x) + (((f0 * _10565.x) + ((vec3(f90) - f0) * _10565.y)) * _10577.y)) * fa_light_texel(param_2).xyz) * ((((3.1415927410125732421875 * dot(_10419, _10419)) + _10514) / _10514) * window);\n}\n\nvec3 fa_light_rgb(int li)\n{\n    int param = li;\n    int param_1 = fa_light_base(param) + 1;\n    return fa_light_texel(param_1).xyz;\n}\n\nfloat fa_d_charlie(float alpha, float ndh)\n{\n    float _8206 = 1.0 / alpha;\n    return ((2.0 + _8206) * pow(sqrt(max(1.0 - (ndh * ndh), 9.9999997473787516355514526367188e-05)), _8206)) * 0.15915493667125701904296875;\n}\n\nfloat fa_v_ashikhmin(float ndl, float ndv)\n{\n    return clamp(0.25 / max((ndl + ndv) - (ndl * ndv), 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n}\n\nfloat fa_layers_coat(FaLayers L, vec3 l, vec3 h, float vdh)\n{\n    float _8241 = max(dot(L.nc, l), 0.0);\n    float _8247 = max(dot(L.nc, h), 0.0);\n    float _8256 = ((_8247 * _8247) * (L.coat_a2 - 1.0)) + 1.0;\n    return (((L.coat * (0.039999999105930328369140625 + (0.959999978542327880859375 * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0)))) * (((L.coat_a2 / ((3.1415927410125732421875 * _8256) * _8256)) * (0.5 / max(mix((2.0 * _8241) * L.coat_ndv, _8241 + L.coat_ndv, L.coat_alpha), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _8241)) * _8241;\n}\n\nvec3 fa_area_layers(FaLayers L, vec3 base, int li, vec3 n, vec3 v, vec3 l, float ndv, float window)\n{\n    float _10614;\n    if (L.sheen_on)\n    {\n        _10614 = L.sheen_scale;\n    }\n    else\n    {\n        _10614 = 1.0;\n    }\n    vec3 result = base * (L.keep * _10614);\n    vec3 _10627 = normalize(l + v);\n    int param = li;\n    vec3 _10638 = fa_light_rgb(param) * window;\n    if (L.sheen_on)\n    {\n        float _10647 = max(dot(n, l), 0.0);\n        float param_1 = L.sheen_alpha;\n        float param_2 = max(dot(n, _10627), 0.0);\n        float param_3 = _10647;\n        float param_4 = ndv;\n        result += ((L.sheen * _10638) * (((((fa_d_charlie(param_1, param_2) * fa_v_ashikhmin(param_3, param_4)) * 3.1415927410125732421875) * step(9.9999997473787516355514526367188e-05, _10647)) * _10647) * L.keep));\n    }\n    if (L.coat > 0.0)\n    {\n        FaLayers param_5 = L;\n        vec3 param_6 = l;\n        vec3 param_7 = _10627;\n        float param_8 = max(dot(v, _10627), 0.0);\n        result += (_10638 * fa_layers_coat(param_5, param_6, param_7, param_8));\n    }\n    return result;\n}\n\nfloat fa_d_ggx_aniso(float ndh, float tdh, float bdh, float at, float ab)\n{\n    float _8109 = tdh / at;\n    float _8113 = bdh / ab;\n    float _8125 = ((_8109 * _8109) + (_8113 * _8113)) + (ndh * ndh);\n    return 1.0 / ((((3.1415927410125732421875 * at) * ab) * _8125) * _8125);\n}\n\nfloat fa_lambda_ggx_aniso(float n, float t, float b, float at, float ab)\n{\n    return 0.5 * (sqrt(1.0 + (((((at * at) * t) * t) + (((ab * ab) * b) * b)) / max(n * n, 9.9999999392252902907785028219223e-09))) - 1.0);\n}\n\nfloat fa_v_ggx_aniso(float ndl, float ndv, float tdv, float bdv, float tdl, float bdl, float at, float ab)\n{\n    float param = ndv;\n    float param_1 = tdv;\n    float param_2 = bdv;\n    float param_3 = at;\n    float param_4 = ab;\n    float param_5 = ndl;\n    float param_6 = tdl;\n    float param_7 = bdl;\n    float param_8 = at;\n    float param_9 = ab;\n    return clamp(1.0 / ((4.0 * max(ndl * ndv, 9.9999997473787516355514526367188e-05)) * ((1.0 + fa_lambda_ggx_aniso(param, param_1, param_2, param_3, param_4)) + fa_lambda_ggx_aniso(param_5, param_6, param_7, param_8, param_9))), 0.0, 1.0);\n}\n\nvec3 fa_hair_spec(FaLayers L, vec3 n, vec3 h, vec3 fres, float a2)\n{\n    float _8309 = clamp((2.0 / max(a2, 9.9999997473787516355514526367188e-05)) - 2.0, 1.0, 512.0);\n    float _8313 = max(_8309 * 0.25, 1.0);\n    float _8335 = dot(normalize(L.ht + (n * L.hair_shift)), h);\n    float _8339 = dot(normalize(L.ht + (n * L.hair_shift2)), h);\n    return (fres * (((smoothstep(-1.0, 0.0, _8335) * pow(sqrt(max(1.0 - (_8335 * _8335), 0.0)), _8309)) * (_8309 + 2.0)) * 0.5)) + ((fres * L.hair_color2) * (((smoothstep(-1.0, 0.0, _8339) * pow(sqrt(max(1.0 - (_8339 * _8339), 0.0)), _8313)) * (_8313 + 2.0)) * 0.5));\n}\n\nvec3 fa_layers_light(FaLayers L, vec3 diffuse_color, vec3 f0, vec3 n, vec3 v, vec3 l, vec3 h, float ndl, float ndv, float ndh, float vdh, float alpha, float a2)\n{\n    float _8386 = step(9.9999997473787516355514526367188e-05, ndl);\n    vec3 _8399 = f0 + ((vec3(L.f90) - f0) * pow(clamp(1.0 - vdh, 0.0, 1.0), 5.0));\n    float d_ggx;\n    float vis;\n    if (L.aniso != 0.0)\n    {\n        float param = ndh;\n        float param_1 = dot(L.t, h);\n        float param_2 = dot(L.b, h);\n        float param_3 = L.at;\n        float param_4 = L.ab;\n        d_ggx = fa_d_ggx_aniso(param, param_1, param_2, param_3, param_4);\n        float param_5 = ndl;\n        float param_6 = ndv;\n        float param_7 = dot(L.t, v);\n        float param_8 = dot(L.b, v);\n        float param_9 = dot(L.t, l);\n        float param_10 = dot(L.b, l);\n        float param_11 = L.at;\n        float param_12 = L.ab;\n        vis = fa_v_ggx_aniso(param_5, param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n    }\n    else\n    {\n        float _8465 = ((ndh * ndh) * (a2 - 1.0)) + 1.0;\n        d_ggx = a2 / ((3.1415927410125732421875 * _8465) * _8465);\n        vis = 0.5 / max(mix((2.0 * ndl) * ndv, ndl + ndv, alpha), 9.9999997473787516355514526367188e-05);\n    }\n    vec3 base = diffuse_color + ((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386);\n    float lit_n = ndl;\n    if (L.hair_on)\n    {\n        lit_n = clamp((dot(n, l) + L.hair_wrap) / (1.0 + L.hair_wrap), 0.0, 1.0);\n        FaLayers param_13 = L;\n        vec3 param_14 = n;\n        vec3 param_15 = h;\n        vec3 param_16 = _8399;\n        float param_17 = a2;\n        base = diffuse_color + mix((_8399 * ((d_ggx * vis) * 3.1415927410125732421875)) * _8386, fa_hair_spec(param_13, param_14, param_15, param_16, param_17) * step(9.9999997473787516355514526367188e-05, lit_n), vec3(L.hair));\n    }\n    if (L.sheen_on)\n    {\n        float param_18 = L.sheen_alpha;\n        float param_19 = ndh;\n        float param_20 = ndl;\n        float param_21 = ndv;\n        base = (base * L.sheen_scale) + (L.sheen * (((fa_d_charlie(param_18, param_19) * fa_v_ashikhmin(param_20, param_21)) * 3.1415927410125732421875) * _8386));\n    }\n    vec3 result = base * (L.keep * lit_n);\n    if (L.coat > 0.0)\n    {\n        FaLayers param_22 = L;\n        vec3 param_23 = l;\n        vec3 param_24 = h;\n        float param_25 = vdh;\n        result += vec3(fa_layers_coat(param_22, param_23, param_24, param_25));\n    }\n    return result;\n}\n\nvoid fa_rt_many_tap(ivec2 p, ivec2 size, float d)\n{\n    ivec2 _5765 = clamp(p, ivec2(0), size - ivec2(1));\n    vec4 _5772 = texelFetch(fa_screen_tex_fa_shadow_smp, _5765, 0);\n    float _5778 = abs(d - _5772.x);\n    if ((_5772.w > 0.5) && (_5778 < fa_rt_many_err))\n    {\n        fa_rt_many_err = _5778;\n        fa_rt_many_px = _5765;\n    }\n}\n\nvec3 fa_rt_many(vec3 world, vec3 diffuse_color, vec3 spec_color)\n{\n    vec4 _5795 = vec4(world, 1.0);\n    vec2 _5814 = vec2(dot(fa_mesh_fs_params[26], _5795), dot(fa_mesh_fs_params[27], _5795)) / vec2(max(dot(fa_mesh_fs_params[28], _5795), 9.9999997473787516355514526367188e-05));\n    float _5823;\n    if (fa_mesh_fs_params[24].y > 0.5)\n    {\n        _5823 = (_5814.y * 0.5) + 0.5;\n    }\n    else\n    {\n        _5823 = 0.5 - (_5814.y * 0.5);\n    }\n    ivec2 _5841 = ivec2(fa_mesh_fs_params[24].zw);\n    ivec2 _5852 = clamp(ivec2(vec2((_5814.x * 0.5) + 0.5, _5823) * fa_mesh_fs_params[24].zw), ivec2(0), _5841 - ivec2(1));\n    float _5861 = dot(fa_mesh_fs_params[29].xyz, world) + fa_mesh_fs_params[29].w;\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    ivec2 param = _5852;\n    ivec2 param_1 = _5841;\n    float param_2 = _5861;\n    fa_rt_many_tap(param, param_1, param_2);\n    if (fa_rt_many_err > (0.00999999977648258209228515625 + (0.0040000001899898052215576171875 * _5861)))\n    {\n        ivec2 param_3 = _5852 + ivec2(-1, 0);\n        ivec2 param_4 = _5841;\n        float param_5 = _5861;\n        fa_rt_many_tap(param_3, param_4, param_5);\n        ivec2 param_6 = _5852 + ivec2(1, 0);\n        ivec2 param_7 = _5841;\n        float param_8 = _5861;\n        fa_rt_many_tap(param_6, param_7, param_8);\n        ivec2 param_9 = _5852 + ivec2(0, -1);\n        ivec2 param_10 = _5841;\n        float param_11 = _5861;\n        fa_rt_many_tap(param_9, param_10, param_11);\n        ivec2 param_12 = _5852 + ivec2(0, 1);\n        ivec2 param_13 = _5841;\n        float param_14 = _5861;\n        fa_rt_many_tap(param_12, param_13, param_14);\n        ivec2 param_15 = _5852 + ivec2(-1);\n        ivec2 param_16 = _5841;\n        float param_17 = _5861;\n        fa_rt_many_tap(param_15, param_16, param_17);\n        ivec2 param_18 = _5852 + ivec2(1, -1);\n        ivec2 param_19 = _5841;\n        float param_20 = _5861;\n        fa_rt_many_tap(param_18, param_19, param_20);\n        ivec2 param_21 = _5852 + ivec2(-1, 1);\n        ivec2 param_22 = _5841;\n        float param_23 = _5861;\n        fa_rt_many_tap(param_21, param_22, param_23);\n        ivec2 param_24 = _5852 + ivec2(1);\n        ivec2 param_25 = _5841;\n        float param_26 = _5861;\n        fa_rt_many_tap(param_24, param_25, param_26);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        ivec2 param_27 = _5852 + ivec2(-2, 0);\n        ivec2 param_28 = _5841;\n        float param_29 = _5861;\n        fa_rt_many_tap(param_27, param_28, param_29);\n        ivec2 param_30 = _5852 + ivec2(2, 0);\n        ivec2 param_31 = _5841;\n        float param_32 = _5861;\n        fa_rt_many_tap(param_30, param_31, param_32);\n        ivec2 param_33 = _5852 + ivec2(0, -2);\n        ivec2 param_34 = _5841;\n        float param_35 = _5861;\n        fa_rt_many_tap(param_33, param_34, param_35);\n        ivec2 param_36 = _5852 + ivec2(0, 2);\n        ivec2 param_37 = _5841;\n        float param_38 = _5861;\n        fa_rt_many_tap(param_36, param_37, param_38);\n        ivec2 param_39 = _5852 + ivec2(-2);\n        ivec2 param_40 = _5841;\n        float param_41 = _5861;\n        fa_rt_many_tap(param_39, param_40, param_41);\n        ivec2 param_42 = _5852 + ivec2(2, -2);\n        ivec2 param_43 = _5841;\n        float param_44 = _5861;\n        fa_rt_many_tap(param_42, param_43, param_44);\n        ivec2 param_45 = _5852 + ivec2(-2, 2);\n        ivec2 param_46 = _5841;\n        float param_47 = _5861;\n        fa_rt_many_tap(param_45, param_46, param_47);\n        ivec2 param_48 = _5852 + ivec2(2);\n        ivec2 param_49 = _5841;\n        float param_50 = _5861;\n        fa_rt_many_tap(param_48, param_49, param_50);\n        ivec2 param_51 = _5852 + ivec2(-3, 0);\n        ivec2 param_52 = _5841;\n        float param_53 = _5861;\n        fa_rt_many_tap(param_51, param_52, param_53);\n        ivec2 param_54 = _5852 + ivec2(3, 0);\n        ivec2 param_55 = _5841;\n        float param_56 = _5861;\n        fa_rt_many_tap(param_54, param_55, param_56);\n        ivec2 param_57 = _5852 + ivec2(0, -3);\n        ivec2 param_58 = _5841;\n        float param_59 = _5861;\n        fa_rt_many_tap(param_57, param_58, param_59);\n        ivec2 param_60 = _5852 + ivec2(0, 3);\n        ivec2 param_61 = _5841;\n        float param_62 = _5861;\n        fa_rt_many_tap(param_60, param_61, param_62);\n    }\n    if (fa_rt_many_px.x < 0)\n    {\n        return vec3(0.0);\n    }\n    int _6075 = _5841.x;\n    return (diffuse_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(2 * _6075, 0), 0).xyz) + (spec_color * texelFetch(fa_screen_tex_fa_shadow_smp, fa_rt_many_px + ivec2(_6075, 0), 0).yzw);\n}\n\nvec2 fa_env_brdf(float rough, float ndv)\n{\n    vec4 _7374 = (vec4(-1.0, -0.0274999998509883880615234375, -0.572000026702880859375, 0.02199999988079071044921875) * rough) + vec4(1.0, 0.0425000004470348358154296875, 1.03999996185302734375, -0.039999999105930328369140625);\n    float _7377 = _7374.x;\n    return (vec2(-1.03999996185302734375, 1.03999996185302734375) * ((min(_7377 * _7377, exp2((-9.27999973297119140625) * ndv)) * _7377) + _7374.y)) + _7374.zw;\n}\n\nvec3 fa_probe_box_dir(vec3 d, vec4 posw, vec4 bx, vec4 by, vec4 bz)\n{\n    if (posw.w < 0.5)\n    {\n        return d;\n    }\n    float _6809 = dot(bx.xyz, fa_world_pos) + bx.w;\n    float _6816 = dot(by.xyz, fa_world_pos) + by.w;\n    float _6823 = dot(bz.xyz, fa_world_pos) + bz.w;\n    float _6829 = dot(bx.xyz, d);\n    float _6833 = dot(by.xyz, d);\n    float _6837 = dot(bz.xyz, d);\n    float _6843;\n    if (_6829 > 9.9999999747524270787835121154785e-07)\n    {\n        _6843 = (1.0 - _6809) / _6829;\n    }\n    else\n    {\n        float _6857;\n        if (_6829 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6857 = ((-1.0) - _6809) / _6829;\n        }\n        else\n        {\n            _6857 = 1000000015047466219876688855040.0;\n        }\n        _6843 = _6857;\n    }\n    float tx = _6843;\n    float _6874;\n    if (_6833 > 9.9999999747524270787835121154785e-07)\n    {\n        _6874 = (1.0 - _6816) / _6833;\n    }\n    else\n    {\n        float _6887;\n        if (_6833 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6887 = ((-1.0) - _6816) / _6833;\n        }\n        else\n        {\n            _6887 = 1000000015047466219876688855040.0;\n        }\n        _6874 = _6887;\n    }\n    float ty = _6874;\n    float _6903;\n    if (_6837 > 9.9999999747524270787835121154785e-07)\n    {\n        _6903 = (1.0 - _6823) / _6837;\n    }\n    else\n    {\n        float _6916;\n        if (_6837 < (-9.9999999747524270787835121154785e-07))\n        {\n            _6916 = ((-1.0) - _6823) / _6837;\n        }\n        else\n        {\n            _6916 = 1000000015047466219876688855040.0;\n        }\n        _6903 = _6916;\n    }\n    float _6928 = tx;\n    float _6931 = (_6928 > 0.0) ? _6928 : 1000000015047466219876688855040.0;\n    tx = _6931;\n    float _6932 = ty;\n    float _6935 = (_6932 > 0.0) ? _6932 : 1000000015047466219876688855040.0;\n    ty = _6935;\n    float _6945 = min(_6931, min(_6935, (_6903 > 0.0) ? _6903 : 1000000015047466219876688855040.0));\n    if (_6945 > 100000001504746621987668885504.0)\n    {\n        return d;\n    }\n    vec3 _6961 = (fa_world_pos + (d * _6945)) - posw.xyz;\n    vec3 _6966;\n    if (dot(_6961, _6961) > 1.0000000133514319600180897396058e-10)\n    {\n        _6966 = normalize(_6961);\n    }\n    else\n    {\n        _6966 = d;\n    }\n    return _6966;\n}\n\nvec3 fa_probe_level(vec2 origin, float res, int lv, vec2 e)\n{\n    float _6642;\n    if (lv == 0)\n    {\n        _6642 = 0.0;\n    }\n    else\n    {\n        _6642 = res + 2.0;\n    }\n    float _6652;\n    if (lv == 0)\n    {\n        _6652 = 0.0;\n    }\n    else\n    {\n        _6652 = (res - (res / float(1 << max((lv - 1), 0)))) + (2.0 * float(lv - 1));\n    }\n    return textureLod(fa_probe_atlas_fa_env_smp, (((origin + vec2(_6642, _6652)) + vec2(1.0)) + (((e * 0.5) + vec2(0.5)) * (res / float(1 << lv)))) / fa_atlas_size(), 0.0).xyz;\n}\n\nvec3 fa_probe_radiance(vec2 origin, float res, vec3 d, float rough)\n{\n    float _6698;\n    if (res > 64.5)\n    {\n        _6698 = 5.0;\n    }\n    else\n    {\n        _6698 = (res > 32.5) ? 4.0 : 3.0;\n    }\n    float _6713 = clamp(rough, 0.0, 1.0) * (_6698 - 1.0);\n    int _6720 = int(min(floor(_6713), _6698 - 2.0));\n    float _6725 = _6713 - float(_6720);\n    vec3 param = d;\n    vec2 _6729 = fa_oct_encode(param);\n    vec2 param_1 = origin;\n    float param_2 = res;\n    int param_3 = _6720;\n    vec2 param_4 = _6729;\n    vec3 _6739 = fa_probe_level(param_1, param_2, param_3, param_4);\n    if (_6725 < 0.00200000009499490261077880859375)\n    {\n        return _6739;\n    }\n    vec2 param_5 = origin;\n    float param_6 = res;\n    int param_7 = _6720 + 1;\n    vec2 param_8 = _6729;\n    return mix(_6739, fa_probe_level(param_5, param_6, param_7, param_8), vec3(_6725));\n}\n\nvec3 fa_environment(vec3 d, float rough)\n{\n    float _6992 = (1.0 - fa_mesh_fs_params[42].w) - fa_mesh_fs_params[47].w;\n    vec3 outc = vec3(0.0);\n    bool _6996 = _6992 > 0.0005000000237487256526947021484375;\n    bool _7002;\n    if (_6996)\n    {\n        _7002 = fa_mesh_fs_params[11].w < 0.5;\n    }\n    else\n    {\n        _7002 = _6996;\n    }\n    if (_7002)\n    {\n        float _7008 = rough * rough;\n        float _7037 = 0.60000002384185791015625 * _7008;\n        outc = mix(mix(fa_mesh_fs_params[12].xyz * 0.550000011920928955078125, mix(fa_mesh_fs_params[12].xyz, fa_mesh_fs_params[11].xyz, vec3(pow(clamp(d.y * (1.0 - (0.699999988079071044921875 * _7008)), 0.0, 1.0), 0.550000011920928955078125))), vec3(smoothstep((-0.0500000007450580596923828125) - _7037, 0.0500000007450580596923828125 + _7037, d.y))), ((fa_mesh_fs_params[11].xyz + fa_mesh_fs_params[12].xyz) * 0.5) * 0.800000011920928955078125, vec3(_7008 * 0.60000002384185791015625)) * _6992;\n    }\n    vec4 _7101;\n    vec4 _7122;\n    vec4 _7136;\n    vec4 _7150;\n    vec4 _7164;\n    for (int t = 0; t < 3; t++)\n    {\n        vec2 origin = fa_mesh_fs_params[41].zw;\n        float res = 128.0;\n        float wgt = _6992;\n        bool _7091;\n        if (_6996)\n        {\n            _7091 = fa_mesh_fs_params[11].w > 0.5;\n        }\n        else\n        {\n            _7091 = _6996;\n        }\n        bool run = _7091;\n        vec3 dd = d;\n        if (t > 0)\n        {\n            if (t == 1)\n            {\n                _7101 = fa_mesh_fs_params[42];\n            }\n            else\n            {\n                _7101 = fa_mesh_fs_params[47];\n            }\n            origin = _7101.xy;\n            res = _7101.z;\n            wgt = _7101.w;\n            run = _7101.w > 0.0;\n            if (t == 1)\n            {\n                _7122 = fa_mesh_fs_params[43];\n            }\n            else\n            {\n                _7122 = fa_mesh_fs_params[48];\n            }\n            if (t == 1)\n            {\n                _7136 = fa_mesh_fs_params[44];\n            }\n            else\n            {\n                _7136 = fa_mesh_fs_params[49];\n            }\n            if (t == 1)\n            {\n                _7150 = fa_mesh_fs_params[45];\n            }\n            else\n            {\n                _7150 = fa_mesh_fs_params[50];\n            }\n            if (t == 1)\n            {\n                _7164 = fa_mesh_fs_params[46];\n            }\n            else\n            {\n                _7164 = fa_mesh_fs_params[51];\n            }\n            if (run)\n            {\n                vec3 param = d;\n                vec4 param_1 = _7122;\n                vec4 param_2 = _7136;\n                vec4 param_3 = _7150;\n                vec4 param_4 = _7164;\n                dd = fa_probe_box_dir(param, param_1, param_2, param_3, param_4);\n            }\n        }\n        if (run)\n        {\n            vec2 param_5 = origin;\n            float param_6 = res;\n            vec3 param_7 = dd;\n            float param_8 = rough;\n            outc += (fa_probe_radiance(param_5, param_6, param_7, param_8) * wgt);\n        }\n    }\n    return outc * fa_flash_gain();\n}\n\nvec3 fa_layers_ibl(FaLayers L, vec3 n, vec3 v, vec3 f0, float roughness, float occlusion)\n{\n    vec3 rn = n;\n    if (L.hair_on)\n    {\n        vec3 _7929 = cross(cross(L.ht, v), L.ht);\n        if (dot(_7929, _7929) > 9.9999999392252902907785028219223e-09)\n        {\n            rn = normalize(mix(n, normalize(_7929), vec3(L.hair * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    else\n    {\n        if (L.aniso != 0.0)\n        {\n            vec3 _7957;\n            if (L.aniso >= 0.0)\n            {\n                _7957 = L.b;\n            }\n            else\n            {\n                _7957 = L.t;\n            }\n            rn = normalize(mix(n, cross(cross(_7957, v), _7957), vec3(abs(L.aniso) * smoothstep(0.0, 0.25, roughness))));\n        }\n    }\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _7988 = fa_env_brdf(param, param_1);\n    vec3 base = vec3(0.0);\n    vec3 coat = vec3(0.0);\n    for (int k = 0; k < 3; k++)\n    {\n        bool run = true;\n        vec3 d = reflect(-v, rn);\n        float rough = roughness;\n        vec3 w = (f0 * _7988.x) + (vec3(L.f90) * _7988.y);\n        if (k == 1)\n        {\n            run = L.sheen_on;\n            d = n;\n            rough = L.sheen_rough;\n            w = L.sheen * (L.sheen_e * L.keep);\n        }\n        else\n        {\n            if (k == 2)\n            {\n                run = L.coat > 0.0;\n                d = reflect(-v, L.nc);\n                rough = L.coat_rough;\n                float param_2 = L.coat_rough;\n                float param_3 = L.coat_ndv;\n                vec2 _8058 = fa_env_brdf(param_2, param_3);\n                w = vec3(L.coat * ((0.039999999105930328369140625 * _8058.x) + _8058.y));\n            }\n        }\n        if (run)\n        {\n            vec3 param_4 = d;\n            float param_5 = rough;\n            vec3 e = fa_environment(param_4, param_5) * w;\n            if (k == 0)\n            {\n                e *= L.base_scale;\n            }\n            if (k == 2)\n            {\n                coat = e;\n            }\n            else\n            {\n                base += e;\n            }\n        }\n    }\n    return (base * occlusion) + coat;\n}\n\nfloat fa_pv_reflect(vec3 n, float roughness)\n{\n    float _14573 = fa_pv_cover * smoothstep(0.20000000298023223876953125, 0.699999988079071044921875, roughness);\n    if (!(_14573 > 0.0))\n    {\n        return 1.0;\n    }\n    vec3 param = n;\n    return mix(1.0, clamp((dot(fa_pv_light, vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)) / fa_pv_cover) / max(dot(fa_ambient_light(param), vec3(0.2125999927520751953125, 0.715200006961822509765625, 0.072200000286102294921875)), 9.9999997473787516355514526367188e-05), 0.0, 1.0), _14573);\n}\n\nvec2 fa_xm_size(int k)\n{\n    return max(floor(fa_mesh_fs_params[24].zw / vec2(float(1 << k))), vec2(1.0));\n}\n\nvec2 fa_xm_origin(int k)\n{\n    if (k == 0)\n    {\n        return vec2(0.0);\n    }\n    float y = 0.0;\n    for (int j = 1; j < k; j++)\n    {\n        int param = j;\n        y += fa_xm_size(param).y;\n    }\n    return vec2(fa_mesh_fs_params[24].z, y);\n}\n\nvec3 fa_xm_texel(vec2 size, vec2 origin, vec2 p)\n{\n    return texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(origin + clamp(p, vec2(0.0), size - vec2(1.0))), 0).xyz;\n}\n\nvec3 fa_xm_level(int k, vec2 uv)\n{\n    int param = k;\n    vec2 _8925 = fa_xm_size(param);\n    int param_1 = k;\n    vec2 _8929 = fa_xm_origin(param_1);\n    vec2 _8935 = (uv * _8925) - vec2(0.5);\n    vec2 _8938 = fract(_8935);\n    vec2 _8941 = floor(_8935);\n    vec2 param_2 = _8925;\n    vec2 param_3 = _8929;\n    vec2 param_4 = _8941;\n    vec2 param_5 = _8925;\n    vec2 param_6 = _8929;\n    vec2 param_7 = _8941 + vec2(1.0, 0.0);\n    vec2 param_8 = _8925;\n    vec2 param_9 = _8929;\n    vec2 param_10 = _8941 + vec2(0.0, 1.0);\n    vec2 param_11 = _8925;\n    vec2 param_12 = _8929;\n    vec2 param_13 = _8941 + vec2(1.0);\n    vec3 _8983 = vec3(_8938.x);\n    return mix(mix(fa_xm_texel(param_2, param_3, param_4), fa_xm_texel(param_5, param_6, param_7), _8983), mix(fa_xm_texel(param_8, param_9, param_10), fa_xm_texel(param_11, param_12, param_13), _8983), vec3(_8938.y));\n}\n\nvec3 fa_xm_sample(vec2 uv, float lod)\n{\n    float _9002 = max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    float _9006 = clamp(lod, 0.0, _9002);\n    int _9010 = int(floor(_9006));\n    int param = _9010;\n    vec2 param_1 = uv;\n    vec3 c = fa_xm_level(param, param_1);\n    float _9020 = float(_9010);\n    float _9021 = _9006 - _9020;\n    bool _9023 = _9021 > 0.001000000047497451305389404296875;\n    bool _9030;\n    if (_9023)\n    {\n        _9030 = _9020 < _9002;\n    }\n    else\n    {\n        _9030 = _9023;\n    }\n    if (_9030)\n    {\n        int param_2 = _9010 + 1;\n        vec2 param_3 = uv;\n        c = mix(c, fa_xm_level(param_2, param_3), vec3(_9021));\n    }\n    return c;\n}\n\nvec3 fa_transmitted(Surface s, vec3 n, vec3 v, float roughness, vec3 f0, float f90, float keep, float tr, inout float blend)\n{\n    float param = roughness;\n    float param_1 = max(dot(n, v), 9.9999997473787516355514526367188e-05);\n    vec2 _9056 = fa_env_brdf(param, param_1);\n    vec3 _9080 = ((vec3(1.0) - clamp((f0 * _9056.x) + (vec3(f90) * _9056.y), vec3(0.0), vec3(1.0))) * s.albedo) * (tr * keep);\n    vec3 through = _9080;\n    float _9086 = max(s.thickness, 0.0);\n    bool _9091 = _9086 > 0.0;\n    if ((s.attenuation_distance > 0.0) && _9091)\n    {\n        through *= exp((-((-log(clamp(s.attenuation_color, vec3(9.9999997473787516355514526367188e-05), vec3(1.0)))) / vec3(s.attenuation_distance))) * _9086);\n    }\n    bool _9116 = fa_mesh_fs_params[30].w > 1.5;\n    bool _9122;\n    if (_9116)\n    {\n        _9122 = fa_mesh_fs_params[30].w < 2.5;\n    }\n    else\n    {\n        _9122 = _9116;\n    }\n    bool _9129;\n    if (!_9122)\n    {\n        _9129 = fa_mesh_fs_params[30].w < 0.5;\n    }\n    else\n    {\n        _9129 = _9122;\n    }\n    if (_9129)\n    {\n        blend = clamp(dot(through, vec3(0.3333333432674407958984375)), 0.0, 0.980000019073486328125);\n        return vec3(0.0);\n    }\n    vec4 _9144 = vec4(fa_world_pos, 1.0);\n    float _9149 = dot(fa_mesh_fs_params[28], _9144);\n    vec2 uv0 = vec2(0.5);\n    if (_9149 > 9.9999997473787516355514526367188e-05)\n    {\n        vec2 _9167 = vec2(dot(fa_mesh_fs_params[26], _9144), dot(fa_mesh_fs_params[27], _9144)) / vec2(_9149);\n        float _9175;\n        if (fa_mesh_fs_params[24].y > 0.5)\n        {\n            _9175 = (_9167.y * 0.5) + 0.5;\n        }\n        else\n        {\n            _9175 = 0.5 - (_9167.y * 0.5);\n        }\n        uv0 = vec2((_9167.x * 0.5) + 0.5, _9175);\n    }\n    if (fa_mesh_fs_params[30].w > 2.5)\n    {\n        int param_2 = 0;\n        vec2 _9196 = fa_xm_size(param_2);\n        vec2 _9204 = floor(clamp(uv0, vec2(0.0), vec2(0.99989998340606689453125)) * _9196);\n        if (texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(_9204), 0).w > 0.5)\n        {\n            int _9224 = int(floor((clamp(roughness, 0.0, 1.0) * 2.0) + 0.5));\n            vec3 acc = vec3(0.0);\n            float cnt = 0.0;\n            for (int dy = -2; dy <= 2; dy++)\n            {\n                for (int dx = -2; dx <= 2; dx++)\n                {\n                    bool _9246 = abs(dx) > _9224;\n                    bool _9254;\n                    if (!_9246)\n                    {\n                        _9254 = abs(dy) > _9224;\n                    }\n                    else\n                    {\n                        _9254 = _9246;\n                    }\n                    if (_9254)\n                    {\n                        continue;\n                    }\n                    vec4 _9275 = texelFetch(fa_screen_tex_fa_shadow_smp, ivec2(clamp(_9204 + vec2(float(dx), float(dy)), vec2(0.0), _9196 - vec2(1.0))), 0);\n                    if (_9275.w > 0.5)\n                    {\n                        acc += _9275.xyz;\n                        cnt += 1.0;\n                    }\n                }\n            }\n            return _9080 * (acc / vec3(max(cnt, 1.0)));\n        }\n    }\n    vec2 uv = uv0;\n    if (_9091)\n    {\n        vec4 _9323 = vec4(fa_world_pos + (refract(-v, n, 1.0 / max(s.ior, 1.0)) * _9086), 1.0);\n        float _9328 = dot(fa_mesh_fs_params[28], _9323);\n        uv = vec2(0.5);\n        if (_9328 > 9.9999997473787516355514526367188e-05)\n        {\n            vec2 _9345 = vec2(dot(fa_mesh_fs_params[26], _9323), dot(fa_mesh_fs_params[27], _9323)) / vec2(_9328);\n            float _9353;\n            if (fa_mesh_fs_params[24].y > 0.5)\n            {\n                _9353 = (_9345.y * 0.5) + 0.5;\n            }\n            else\n            {\n                _9353 = 0.5 - (_9345.y * 0.5);\n            }\n            uv = vec2((_9345.x * 0.5) + 0.5, _9353);\n        }\n    }\n    vec2 param_3 = clamp(uv, vec2(0.0), vec2(1.0));\n    float param_4 = (clamp(roughness, 0.0, 1.0) * clamp((2.0 * s.ior) - 2.0, 0.0, 1.0)) * max(fa_mesh_fs_params[31].w - 1.0, 0.0);\n    return through * fa_xm_sample(param_3, param_4);\n}\n\nvec3 fa_shadow_debug(vec3 color, vec3 world)\n{\n    if (fa_shadows[27].w < 0.5)\n    {\n        return color;\n    }\n    if ((fa_shadows[29].y > 0.5) || (fa_vsm_level >= 0))\n    {\n        vec3 paint = vec3(0.3499999940395355224609375);\n        if (fa_vsm_level >= 0)\n        {\n            int _5370 = fa_vsm_level - ((fa_vsm_level / 6) * 6);\n            vec3 _5373;\n            if (_5370 == 0)\n            {\n                _5373 = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n            }\n            else\n            {\n                vec3 _5381;\n                if (_5370 == 1)\n                {\n                    _5381 = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n                }\n                else\n                {\n                    vec3 _5389;\n                    if (_5370 == 2)\n                    {\n                        _5389 = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n                    }\n                    else\n                    {\n                        vec3 _5397;\n                        if (_5370 == 3)\n                        {\n                            _5397 = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n                        }\n                        else\n                        {\n                            bvec3 _5407 = bvec3(_5370 == 4);\n                            _5397 = vec3(_5407.x ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).x : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).x, _5407.y ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).y : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).y, _5407.z ? vec3(0.89999997615814208984375, 0.20000000298023223876953125, 0.89999997615814208984375).z : vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.89999997615814208984375).z);\n                        }\n                        _5389 = _5397;\n                    }\n                    _5381 = _5389;\n                }\n                _5373 = _5381;\n            }\n            paint = mix(_5373, vec3(1.0), vec3(0.699999988079071044921875 * fa_vsm_fresh));\n        }\n        return mix(color, paint, vec3(0.550000011920928955078125));\n    }\n    int _5429 = int(fa_shadows[25].x + 0.5);\n    float _5439 = dot(world - fa_shadows[27].xyz, fa_shadows[28].xyz);\n    vec3 tint = vec3(0.3499999940395355224609375);\n    bool _5442 = _5429 > 0;\n    bool _5451;\n    if (_5442)\n    {\n        int param = _5429 - 1;\n        _5451 = _5439 <= fa_shadow_split_at(param);\n    }\n    else\n    {\n        _5451 = _5442;\n    }\n    if (_5451)\n    {\n        tint = vec3(1.0, 0.1500000059604644775390625, 0.100000001490116119384765625);\n        bool _5455 = _5429 > 1;\n        bool _5462;\n        if (_5455)\n        {\n            _5462 = _5439 > fa_shadows[24].x;\n        }\n        else\n        {\n            _5462 = _5455;\n        }\n        if (_5462)\n        {\n            tint = vec3(0.100000001490116119384765625, 0.89999997615814208984375, 0.20000000298023223876953125);\n        }\n        bool _5466 = _5429 > 2;\n        bool _5473;\n        if (_5466)\n        {\n            _5473 = _5439 > fa_shadows[24].y;\n        }\n        else\n        {\n            _5473 = _5466;\n        }\n        if (_5473)\n        {\n            tint = vec3(0.1500000059604644775390625, 0.300000011920928955078125, 1.0);\n        }\n        bool _5477 = _5429 > 3;\n        bool _5484;\n        if (_5477)\n        {\n            _5484 = _5439 > fa_shadows[24].z;\n        }\n        else\n        {\n            _5484 = _5477;\n        }\n        if (_5484)\n        {\n            tint = vec3(1.0, 0.89999997615814208984375, 0.100000001490116119384765625);\n        }\n    }\n    return mix(color, tint, vec3(0.550000011920928955078125));\n}\n\nvec3 fa_pv_debug(vec3 color)\n{\n    if (fa_mesh_fs_params[54].z < 0.5)\n    {\n        return color;\n    }\n    if (!(fa_pv_cover > 0.0))\n    {\n        return color * 0.20000000298023223876953125;\n    }\n    int _14625 = int(fa_pv_info.x + 0.5);\n    vec3 _14629;\n    if (_14625 == 0)\n    {\n        _14629 = vec3(0.100000001490116119384765625, 0.800000011920928955078125, 0.20000000298023223876953125);\n    }\n    else\n    {\n        vec3 _14636;\n        if (_14625 == 1)\n        {\n            _14636 = vec3(0.89999997615814208984375, 0.800000011920928955078125, 0.100000001490116119384765625);\n        }\n        else\n        {\n            bvec3 _14646 = bvec3(_14625 == 2);\n            _14636 = vec3(_14646.x ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).x : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).x, _14646.y ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).y : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).y, _14646.z ? vec3(0.949999988079071044921875, 0.449999988079071044921875, 0.100000001490116119384765625).z : vec3(0.89999997615814208984375, 0.119999997317790985107421875, 0.100000001490116119384765625).z);\n        }\n        _14629 = _14636;\n    }\n    return mix(color * 0.20000000298023223876953125, mix(vec3(0.89999997615814208984375, 0.100000001490116119384765625, 0.89999997615814208984375), _14629 * (0.75 + (0.25 * fa_pv_info.z)), vec3(fa_pv_info.y)), vec3(0.25 + (0.60000002384185791015625 * fa_pv_cover)));\n}\n\nvec4 fa_fog_slice(vec4 g0, vec4 g1, int k, vec2 s)\n{\n    int _800 = int(g0.w);\n    vec2 _814 = clamp((s * g0.xy) - vec2(0.5), vec2(0.0), g0.xy - vec2(1.0));\n    ivec2 _817 = ivec2(_814);\n    ivec2 _828 = min((_817 + ivec2(1)), (ivec2(g0.xy) - ivec2(1)));\n    vec2 _833 = _814 - vec2(_817);\n    ivec2 _859 = ivec2((k - ((k / _800) * _800)) * int(g0.x), ((k / _800) * int(g0.y)) + int(g1.w));\n    vec4 _890 = vec4(_833.x);\n    return mix(mix(texelFetch(fa_screen_tex_fa_shadow_smp, _859 + _817, 0), texelFetch(fa_screen_tex_fa_shadow_smp, _859 + ivec2(_828.x, _817.y), 0), _890), mix(texelFetch(fa_screen_tex_fa_shadow_smp, _859 + ivec2(_817.x, _828.y), 0), texelFetch(fa_screen_tex_fa_shadow_smp, _859 + _828, 0), _890), vec4(_833.y));\n}\n\nvec4 fa_fog_read(vec4 g0, vec4 g1, vec2 s, float r)\n{\n    float _936 = clamp(r, 0.0, g1.y);\n    float _941;\n    if (_936 < g1.x)\n    {\n        _941 = _936 / g1.x;\n    }\n    else\n    {\n        _941 = 1.0 + (((g0.z - 1.0) * log(_936 / g1.x)) / max(g1.z, 9.9999997473787516355514526367188e-05));\n    }\n    float _966 = g0.z - 1.0;\n    int _968 = int(clamp(floor(_941), 0.0, _966));\n    float _972;\n    if (_968 == 0)\n    {\n        _972 = 0.0;\n    }\n    else\n    {\n        _972 = g1.x * exp((g1.z * float(_968 - 1)) / _966);\n    }\n    float _1010 = clamp((_936 - _972) / max((g1.x * exp((g1.z * float(_968)) / _966)) - _972, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n    vec4 lo = vec4(0.0);\n    if (_968 > 0)\n    {\n        vec4 param = g0;\n        vec4 param_1 = g1;\n        int param_2 = _968 - 1;\n        vec2 param_3 = s;\n        lo = fa_fog_slice(param, param_1, param_2, param_3);\n    }\n    vec4 param_4 = g0;\n    vec4 param_5 = g1;\n    int param_6 = _968;\n    vec2 param_7 = s;\n    vec4 _1036 = fa_fog_slice(param_4, param_5, param_6, param_7);\n    float _1039 = _1036.w;\n    float _1043 = max(_1039 - lo.w, 0.0);\n    float _1047;\n    if (_1043 > 9.9999997473787516355514526367188e-05)\n    {\n        float _1051 = -_1043;\n        _1047 = (1.0 - exp(_1051 * _1010)) / (1.0 - exp(_1051));\n    }\n    else\n    {\n        _1047 = _1010;\n    }\n    return vec4(mix(lo.xyz, _1036.xyz, vec3(_1047)), exp(-mix(lo.w, _1039, _1010)));\n}\n\nfloat fa_bayer4(vec2 frag)\n{\n    ivec2 _11166 = ivec2(frag) & ivec2(3);\n    int _11169 = _11166.x;\n    int _11172 = _11166.y;\n    int _11173 = _11172 & 1;\n    int _11186 = _11172 >> 1;\n    return (float((4 * ((2 * ((_11169 & 1) ^ _11173)) + _11173)) + ((2 * ((_11169 >> 1) ^ _11186)) + _11186)) + 0.5) * 0.0625;\n}\n\nvec3 fa_retro_depth(inout vec3 c)\n{\n    c = clamp(c, vec3(0.0), vec3(1.0));\n    bool _11209 = fa_mesh_fs_params[55].z > 0.5;\n    if (_11209)\n    {\n        vec3 param = c;\n        vec3 _11214 = fa_linear_to_srgb(param);\n        c = _11214;\n    }\n    float _11219 = exp2(fa_mesh_fs_params[55].x) - 1.0;\n    float _11224;\n    if (fa_mesh_fs_params[55].y > 0.5)\n    {\n        float _11234;\n        if (gl_FragCoord.x >= fa_mesh_fs_params[71].x)\n        {\n            _11234 = fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _11234 = 0.0;\n        }\n        vec2 param_1 = gl_FragCoord.xy - vec2(_11234, 0.0);\n        _11224 = fa_bayer4(param_1);\n    }\n    else\n    {\n        _11224 = 0.5;\n    }\n    c = floor((c * _11219) + vec3(_11224)) / vec3(_11219);\n    if (_11209)\n    {\n        vec3 param_2 = c;\n        vec3 _11264 = fa_srgb_to_linear(param_2);\n        c = _11264;\n    }\n    return c;\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_shadow_rmax = 16.0;\n    fa_shadow_want = 0.0;\n    fa_vsm_level = -1;\n    fa_vsm_fresh = 0.0;\n    fa_rt_slope = 0.0;\n    fa_rt_tint = vec3(1.0);\n    fa_rt_tap_px = ivec2(0);\n    fa_rt_many_px = ivec2(-1);\n    fa_rt_many_err = 100000002004087734272.0;\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _16582 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _16582 = -_16582;\n    }\n    vec2 param = fa_uv;\n    vec2 _15532 = fa_retro_uv(param);\n    bool _15539 = fa_mesh_fs_params[71].x > 0.0;\n    bool _15547;\n    if (_15539)\n    {\n        _15547 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _15547 = _15539;\n    }\n    vec4 _15548;\n    if (_15547)\n    {\n        _15548 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _15548 = fa_mesh_fs_params[0];\n    }\n    vec3 _15560 = normalize(_15548.xyz - fa_world_pos);\n    vec3 param_1 = fa_world_pos;\n    fa_cluster_begin(param_1);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _16582, fa_world_tangent, _15532, fa_vertex_color, _15560, gl_FrontFacing);\n    Surface _15568 = fa_standard_surface(param_2);\n    vec3 _16613 = _15568.albedo;\n    float _16614 = _15568.alpha;\n    vec3 _16615 = _15568.normal;\n    float _16616 = _15568.metallic;\n    float _16617 = _15568.roughness;\n    float _16618 = _15568.occlusion;\n    vec3 _16619 = _15568.emission;\n    float _16620 = _15568.clearcoat;\n    float _16621 = _15568.clearcoat_roughness;\n    vec3 _16622 = _15568.sheen_color;\n    float _16623 = _15568.sheen_roughness;\n    float _16624 = _15568.anisotropy;\n    float _16625 = _15568.anisotropy_rotation;\n    float _16626 = _15568.specular;\n    float _16627 = _15568.ior;\n    vec3 _16628 = _15568.specular_color;\n    float _16629 = _15568.transmission;\n    float _16630 = _15568.thickness;\n    vec3 _16631 = _15568.attenuation_color;\n    float _16632 = _15568.attenuation_distance;\n    float _16633 = _15568.hair;\n    float _16634 = _15568.hair_shift;\n    float _16635 = _15568.hair_secondary_shift;\n    vec3 _16636 = _15568.hair_secondary_color;\n    float _16637 = _15568.hair_wrap;\n    vec2 _16638 = _15568.hair_flow;\n    SurfaceInput param_3 = SurfaceInput(fa_world_pos, _16582, fa_world_tangent, _15532, fa_vertex_color, _15560, gl_FrontFacing);\n    Surface param_4 = _15568;\n    surface(param_3, param_4);\n    _16613 = param_4.albedo;\n    _16614 = param_4.alpha;\n    _16615 = param_4.normal;\n    _16616 = param_4.metallic;\n    _16617 = param_4.roughness;\n    _16618 = param_4.occlusion;\n    _16619 = param_4.emission;\n    _16620 = param_4.clearcoat;\n    _16621 = param_4.clearcoat_roughness;\n    _16622 = param_4.sheen_color;\n    _16623 = param_4.sheen_roughness;\n    _16624 = param_4.anisotropy;\n    _16625 = param_4.anisotropy_rotation;\n    _16626 = param_4.specular;\n    _16627 = param_4.ior;\n    _16628 = param_4.specular_color;\n    _16629 = param_4.transmission;\n    _16630 = param_4.thickness;\n    _16631 = param_4.attenuation_color;\n    _16632 = param_4.attenuation_distance;\n    _16633 = param_4.hair;\n    _16634 = param_4.hair_shift;\n    _16635 = param_4.hair_secondary_shift;\n    _16636 = param_4.hair_secondary_color;\n    _16637 = param_4.hair_wrap;\n    _16638 = param_4.hair_flow;\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        vec3 param_5 = fa_world_pos;\n        Surface param_6 = Surface(_16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638);\n        fa_ground_blend(param_5, param_6);\n        _16613 = param_6.albedo;\n        _16614 = param_6.alpha;\n        _16615 = param_6.normal;\n        _16616 = param_6.metallic;\n        _16617 = param_6.roughness;\n        _16618 = param_6.occlusion;\n        _16619 = param_6.emission;\n        _16620 = param_6.clearcoat;\n        _16621 = param_6.clearcoat_roughness;\n        _16622 = param_6.sheen_color;\n        _16623 = param_6.sheen_roughness;\n        _16624 = param_6.anisotropy;\n        _16625 = param_6.anisotropy_rotation;\n        _16626 = param_6.specular;\n        _16627 = param_6.ior;\n        _16628 = param_6.specular_color;\n        _16629 = param_6.transmission;\n        _16630 = param_6.thickness;\n        _16631 = param_6.attenuation_color;\n        _16632 = param_6.attenuation_distance;\n        _16633 = param_6.hair;\n        _16634 = param_6.hair_shift;\n        _16635 = param_6.hair_secondary_shift;\n        _16636 = param_6.hair_secondary_color;\n        _16637 = param_6.hair_wrap;\n        _16638 = param_6.hair_flow;\n    }\n    vec3 param_7 = fa_world_pos;\n    vec3 param_8 = _16582;\n    vec3 param_9 = _16613;\n    vec3 param_10 = _16615;\n    fa_apply_decals(param_7, param_8, param_9, param_10);\n    _16613 = param_9;\n    _16615 = param_10;\n    if (fa_mesh_fs_params[3].w < 0.5)\n    {\n        Surface param_11 = Surface(_16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638);\n        vec3 param_12 = _16582;\n        fa_apply_weather(param_11, param_12);\n        _16613 = param_11.albedo;\n        _16614 = param_11.alpha;\n        _16615 = param_11.normal;\n        _16616 = param_11.metallic;\n        _16617 = param_11.roughness;\n        _16618 = param_11.occlusion;\n        _16619 = param_11.emission;\n        _16620 = param_11.clearcoat;\n        _16621 = param_11.clearcoat_roughness;\n        _16622 = param_11.sheen_color;\n        _16623 = param_11.sheen_roughness;\n        _16624 = param_11.anisotropy;\n        _16625 = param_11.anisotropy_rotation;\n        _16626 = param_11.specular;\n        _16627 = param_11.ior;\n        _16628 = param_11.specular_color;\n        _16629 = param_11.transmission;\n        _16630 = param_11.thickness;\n        _16631 = param_11.attenuation_color;\n        _16632 = param_11.attenuation_distance;\n        _16633 = param_11.hair;\n        _16634 = param_11.hair_shift;\n        _16635 = param_11.hair_secondary_shift;\n        _16636 = param_11.hair_secondary_color;\n        _16637 = param_11.hair_wrap;\n        _16638 = param_11.hair_flow;\n    }\n    float fa_tr_blend = 0.0;\n    vec3 result;\n    if (fa_mesh_fs_params[3].w > 0.5)\n    {\n        result = _16613;\n    }\n    else\n    {\n        vec3 _15632 = normalize(_16615);\n        bool _15638 = fa_mesh_fs_params[54].y > 0.5;\n        bool _15644;\n        if (_15638)\n        {\n            _15644 = fa_lm.z <= 0.5;\n        }\n        else\n        {\n            _15644 = _15638;\n        }\n        if (_15644)\n        {\n            vec3 param_13 = _15632;\n            vec3 param_14 = _15560;\n            fa_pv_apply(param_13, param_14);\n        }\n        float _15655 = clamp(_16616, 0.0, 1.0);\n        float _15659 = clamp(_16617, 0.0500000007450580596923828125, 1.0);\n        float _15663 = _15659 * _15659;\n        float _15667 = _15663 * _15663;\n        float _15672 = max(dot(_15632, _15560), 9.9999997473787516355514526367188e-05);\n        float _15678 = 1.0 - _15655;\n        float _15679 = clamp(_16629, 0.0, 1.0) * _15678;\n        vec3 _15688 = (_16613 * _15678) * (1.0 - _15679);\n        vec3 _15695 = mix(vec3(0.039999999105930328369140625), _16613, vec3(_15655));\n        vec3 f0 = _15695;\n        SurfaceInput param_15 = SurfaceInput(fa_world_pos, _16582, fa_world_tangent, _15532, fa_vertex_color, _15560, gl_FrontFacing);\n        Surface param_16 = Surface(_16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638);\n        vec3 param_17 = _15632;\n        vec3 param_18 = _15560;\n        float param_19 = _15655;\n        float param_20 = _15659;\n        vec3 param_21 = _15695;\n        FaLayers _15711 = fa_layers_setup(param_15, param_16, param_17, param_18, param_19, param_20, param_21);\n        f0 = param_21;\n        vec3 param_22 = _15632;\n        vec3 lit = (fa_indirect_diffuse(param_22) * _15688) * _16618;\n        if (_15711.on)\n        {\n            lit *= _15711.base_scale;\n        }\n        int count = fa_cl_ndir + fa_cl_local;\n        if (fa_mesh_fs_params[53].z > 1.5)\n        {\n            count = fa_cl_ndir;\n        }\n        vec3 _15809;\n        float _15880;\n        for (int ln = 0; ln < count; ln++)\n        {\n            int param_23 = ln;\n            int _15752 = fa_cl_light(param_23);\n            int param_24 = _15752;\n            if (fa_baked_keep(param_24) <= 0.0)\n            {\n                continue;\n            }\n            bool _15766 = (fa_mesh_fs_params[53].z > 0.5) && (ln >= fa_cl_ndir);\n            bool _15773;\n            if (_15766)\n            {\n                int param_25 = _15752;\n                _15773 = !fa_light_looped(param_25);\n            }\n            else\n            {\n                _15773 = _15766;\n            }\n            if (_15773)\n            {\n                continue;\n            }\n            vec3 sgn = _16582;\n            bool _15782 = fa_mesh_fs_params[59].x > 0.0;\n            bool _15789;\n            if (_15782)\n            {\n                int param_26 = _15752;\n                _15789 = fa_light_type(param_26) < 2.5;\n            }\n            else\n            {\n                _15789 = _15782;\n            }\n            if (_15789)\n            {\n                int param_27 = _15752;\n                vec3 param_28 = fa_world_pos;\n                vec3 param_29 = _16582;\n                sgn = fa_leaf_shadow_normal(param_27, param_28, param_29);\n            }\n            bool _15808;\n            if (_15711.on)\n            {\n                _15808 = _15711.coat > 0.0;\n            }\n            else\n            {\n                _15808 = _15711.on;\n            }\n            if (_15808)\n            {\n                _15809 = _15711.nc;\n            }\n            else\n            {\n                _15809 = _15632;\n            }\n            bool _15829;\n            if (!_15782)\n            {\n                _15829 = _15711.on && _15711.hair_on;\n            }\n            else\n            {\n                _15829 = _15782;\n            }\n            int param_30 = _15752;\n            vec3 param_31 = fa_world_pos;\n            vec3 param_32 = sgn;\n            vec3 param_33 = _15632;\n            vec3 param_34 = _15809;\n            bool param_35 = _15829;\n            LightSample _15844 = fa_light_shadowed(param_30, param_31, param_32, param_33, param_34, param_35);\n            float _15851 = dot(_15632, _15844.direction);\n            float _15852 = max(_15851, 0.0);\n            float _15858 = _15844.attenuation * _15844.shadow;\n            vec3 _15863 = normalize(_15844.direction + _15560);\n            float _15868 = max(dot(_15632, _15863), 0.0);\n            float _15873 = max(dot(_15560, _15863), 0.0);\n            if (fa_light_is_area)\n            {\n                if (_15711.on)\n                {\n                    _15880 = _15711.f90;\n                }\n                else\n                {\n                    _15880 = 1.0;\n                }\n                int param_36 = _15752;\n                vec3 param_37 = fa_world_pos;\n                vec3 param_38 = _15632;\n                vec3 param_39 = _15560;\n                vec3 param_40 = _15688;\n                vec3 param_41 = f0;\n                float param_42 = _15880;\n                float param_43 = _15659;\n                float param_44 = _15672;\n                float param_45 = _15858;\n                vec3 area = fa_area_shade(param_36, param_37, param_38, param_39, param_40, param_41, param_42, param_43, param_44, param_45);\n                if (_15711.on)\n                {\n                    FaLayers param_46 = _15711;\n                    vec3 param_47 = area;\n                    int param_48 = _15752;\n                    vec3 param_49 = _15632;\n                    vec3 param_50 = _15560;\n                    vec3 param_51 = _15844.direction;\n                    float param_52 = _15672;\n                    float param_53 = _15858;\n                    area = fa_area_layers(param_46, param_47, param_48, param_49, param_50, param_51, param_52, param_53);\n                }\n                lit += (area * fa_rt_tint);\n            }\n            else\n            {\n                if (_15711.on)\n                {\n                    FaLayers param_54 = _15711;\n                    vec3 param_55 = _15688;\n                    vec3 param_56 = f0;\n                    vec3 param_57 = _15632;\n                    vec3 param_58 = _15560;\n                    vec3 param_59 = _15844.direction;\n                    vec3 param_60 = _15863;\n                    float param_61 = _15852;\n                    float param_62 = _15672;\n                    float param_63 = _15868;\n                    float param_64 = _15873;\n                    float param_65 = _15663;\n                    float param_66 = _15667;\n                    int param_67 = _15752;\n                    lit += (fa_layers_light(param_54, param_55, param_56, param_57, param_58, param_59, param_60, param_61, param_62, param_63, param_64, param_65, param_66) * ((fa_light_rgb(param_67) * fa_light_tint) * _15858));\n                }\n                else\n                {\n                    float _15984 = ((_15868 * _15868) * (_15667 - 1.0)) + 1.0;\n                    int param_68 = _15752;\n                    lit += (((_15688 + (((f0 + ((vec3(1.0) - f0) * pow(1.0 - _15873, 5.0))) * (((_15667 / ((3.1415927410125732421875 * _15984) * _15984)) * (0.5 / max(mix((2.0 * _15852) * _15672, _15852 + _15672, _15663), 9.9999997473787516355514526367188e-05))) * 3.1415927410125732421875)) * step(9.9999997473787516355514526367188e-05, _15852))) * (fa_light_rgb(param_68) * fa_light_tint)) * (_15852 * _15858));\n                }\n            }\n            if (_15782 && (!fa_light_is_area))\n            {\n                float _16052 = clamp(-_15851, 0.0, 1.0);\n                if (_16052 > 0.0)\n                {\n                    int param_69 = _15752;\n                    lit += (((_15688 * fa_mesh_fs_params[60].xyz) * (fa_light_rgb(param_69) * fa_light_tint)) * (((_15858 * _16052) * pow(clamp(dot(_15560, -_15844.direction), 9.9999997473787516355514526367188e-05, 1.0), fa_mesh_fs_params[59].y)) * fa_mesh_fs_params[59].x));\n                }\n            }\n        }\n        if (fa_mesh_fs_params[53].z > 0.5)\n        {\n            vec3 param_70 = fa_world_pos;\n            vec3 param_71 = _15688;\n            vec3 param_72 = max(f0, vec3(0.039999999105930328369140625));\n            vec3 _16103 = fa_rt_many(param_70, param_71, param_72);\n            lit += _16103;\n        }\n        FaLayers param_73 = _15711;\n        vec3 param_74 = _15632;\n        vec3 param_75 = _15560;\n        vec3 param_76 = f0;\n        float param_77 = _15659;\n        float param_78 = _16618;\n        vec3 param_79 = _15632;\n        float param_80 = _15659;\n        lit += (fa_layers_ibl(param_73, param_74, param_75, param_76, param_77, param_78) * fa_pv_reflect(param_79, param_80));\n        if (_15679 > 0.0)\n        {\n            float _16135;\n            if (_15711.on)\n            {\n                _16135 = _15711.f90;\n            }\n            else\n            {\n                _16135 = 1.0;\n            }\n            float _16143;\n            if (_15711.on)\n            {\n                _16143 = _15711.base_scale;\n            }\n            else\n            {\n                _16143 = 1.0;\n            }\n            Surface param_81 = Surface(_16613, _16614, _16615, _16616, _16617, _16618, _16619, _16620, _16621, _16622, _16623, _16624, _16625, _16626, _16627, _16628, _16629, _16630, _16631, _16632, _16633, _16634, _16635, _16636, _16637, _16638);\n            vec3 param_82 = _15632;\n            vec3 param_83 = _15560;\n            float param_84 = _15659;\n            vec3 param_85 = f0;\n            float param_86 = _16135;\n            float param_87 = _16143;\n            float param_88 = _15679;\n            float param_89 = fa_tr_blend;\n            vec3 _16167 = fa_transmitted(param_81, param_82, param_83, param_84, param_85, param_86, param_87, param_88, param_89);\n            fa_tr_blend = param_89;\n            lit += _16167;\n            fa_fog_behind += _16167;\n            fa_fog_behind_k = _15679 * dot(clamp(_16613, vec3(0.0), vec3(1.0)), vec3(0.3333333432674407958984375));\n        }\n        result = lit;\n    }\n    vec3 _16184 = result;\n    vec3 _16185 = _16184 + _16619;\n    result = _16185;\n    vec3 param_90 = _16185;\n    vec3 param_91 = fa_world_pos;\n    vec3 _16191 = fa_shadow_debug(param_90, param_91);\n    result = _16191;\n    vec3 param_92 = _16191;\n    result = fa_pv_debug(param_92);\n    bool _16197 = fa_mesh_fs_params[7].w > 0.0;\n    bool _16204;\n    if (!_16197)\n    {\n        _16204 = fa_mesh_fs_params[8].y > 0.0;\n    }\n    else\n    {\n        _16204 = _16197;\n    }\n    if (_16204)\n    {\n        bool _16220;\n        if (_15539)\n        {\n            _16220 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16220 = _15539;\n        }\n        vec4 _16221;\n        if (_16220)\n        {\n            _16221 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16221 = fa_mesh_fs_params[0];\n        }\n        vec3 _16231 = fa_world_pos - _16221.xyz;\n        float _16237 = dot(_16231, fa_mesh_fs_params[9].xyz);\n        bool _16241 = fa_mesh_fs_params[9].w > 0.5;\n        float _16242;\n        if (_16241)\n        {\n            _16242 = _16237;\n        }\n        else\n        {\n            _16242 = length(_16231);\n        }\n        float _16254 = _16242 - fa_mesh_fs_params[8].x;\n        if (_16254 > 0.0)\n        {\n            float _16263 = fa_mesh_fs_params[7].w * _16254;\n            float tau = _16263 * _16263;\n            if (fa_mesh_fs_params[8].y > 0.0)\n            {\n                float _16279;\n                if (_16241)\n                {\n                    _16279 = fa_world_pos.y - (fa_mesh_fs_params[9].y * _16237);\n                }\n                else\n                {\n                    bool _16299;\n                    if (_15539)\n                    {\n                        _16299 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n                    }\n                    else\n                    {\n                        _16299 = _15539;\n                    }\n                    vec4 _16300;\n                    if (_16299)\n                    {\n                        _16300 = fa_mesh_fs_params[70];\n                    }\n                    else\n                    {\n                        _16300 = fa_mesh_fs_params[0];\n                    }\n                    _16279 = _16300.y;\n                }\n                float _16319 = mix(_16279, fa_world_pos.y, clamp(fa_mesh_fs_params[8].x / _16242, 0.0, 1.0));\n                float _16323 = fa_world_pos.y - _16319;\n                float _16328 = _16319 - fa_mesh_fs_params[8].z;\n                float _16333 = fa_world_pos.y - fa_mesh_fs_params[8].z;\n                bool _16336 = _16328 <= 0.0;\n                bool _16337 = !_16336;\n                bool _16343;\n                if (_16337)\n                {\n                    _16343 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16343 = _16336;\n                }\n                float _16344;\n                if (_16343)\n                {\n                    _16344 = fa_mesh_fs_params[8].y;\n                }\n                else\n                {\n                    _16344 = fa_mesh_fs_params[8].y * exp(-min(fa_mesh_fs_params[8].w * _16328, 80.0));\n                }\n                bool _16371;\n                if (_16337)\n                {\n                    _16371 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16371 = _16336;\n                }\n                float _16372;\n                if (_16371)\n                {\n                    _16372 = fa_mesh_fs_params[8].y * _16328;\n                }\n                else\n                {\n                    _16372 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16328, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                bool _16397 = _16333 <= 0.0;\n                bool _16404;\n                if (!_16397)\n                {\n                    _16404 = fa_mesh_fs_params[8].w < 9.9999997473787516355514526367188e-05;\n                }\n                else\n                {\n                    _16404 = _16397;\n                }\n                float _16405;\n                if (_16404)\n                {\n                    _16405 = fa_mesh_fs_params[8].y * _16333;\n                }\n                else\n                {\n                    _16405 = (fa_mesh_fs_params[8].y * (1.0 - exp(-min(fa_mesh_fs_params[8].w * _16333, 80.0)))) / fa_mesh_fs_params[8].w;\n                }\n                float _16432;\n                if (abs(_16323) < 0.001000000047497451305389404296875)\n                {\n                    _16432 = _16344;\n                }\n                else\n                {\n                    _16432 = (_16405 - _16372) / _16323;\n                }\n                tau += (_16254 * max(_16432, 0.0));\n            }\n            float f = 1.0 - exp(-clamp(tau, 0.0, 80.0));\n            if (fa_mesh_fs_params[55].w > 0.5)\n            {\n                f = clamp((_16242 - fa_mesh_fs_params[56].x) / max(fa_mesh_fs_params[56].y - fa_mesh_fs_params[56].x, 9.9999997473787516355514526367188e-05), 0.0, 1.0);\n            }\n            result = mix(result, fa_mesh_fs_params[7].xyz, vec3(clamp(f, 0.0, 1.0)));\n        }\n    }\n    if (fa_tr_blend > 0.0)\n    {\n        float _16485 = 1.0 - fa_tr_blend;\n        result /= vec3(_16485);\n        _16614 *= _16485;\n    }\n    if (fa_mesh_fs_params[72].x > 0.0)\n    {\n        bool _16526;\n        if (_15539)\n        {\n            _16526 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n        }\n        else\n        {\n            _16526 = _15539;\n        }\n        vec4 _16527;\n        if (_16526)\n        {\n            _16527 = fa_mesh_fs_params[70];\n        }\n        else\n        {\n            _16527 = fa_mesh_fs_params[0];\n        }\n        vec4 param_93 = fa_mesh_fs_params[72];\n        vec4 param_94 = fa_mesh_fs_params[73];\n        vec2 param_95 = (gl_FragCoord.xy - fa_mesh_fs_params[74].xy) * fa_mesh_fs_params[74].zw;\n        float param_96 = length(fa_world_pos - _16527.xyz);\n        vec4 _16547 = fa_fog_read(param_93, param_94, param_95, param_96);\n        result = (((result - fa_fog_behind) * _16547.w) + (_16547.xyz * clamp(1.0 - fa_fog_behind_k, 0.0, 1.0))) + fa_fog_behind;\n    }\n    if (fa_mesh_fs_params[55].x > 0.0)\n    {\n        vec3 param_97 = result;\n        vec3 _16570 = fa_retro_depth(param_97);\n        result = _16570;\n    }\n    fa_frag_color = vec4(result, _16614);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 1,
            "stage": "fragment",
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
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
            "inst_name": "_3088",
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
            "name": "fa_probe_atlas_fa_env_smp",
            "view_name": "fa_probe_atlas",
            "sampler_name": "fa_env_smp",
            "view_slot": 14,
            "sampler_slot": 10,
            "glsl_name": "fa_probe_atlas_fa_env_smp"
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _178 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_178 >> 16) & 255), float((_178 >> 8) & 255), float(_178 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _358;\n    if (h <= (-3))\n    {\n        _358 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _358 = h;\n    }\n    return _358;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _381 = fa_morph_header();\n    if (_381 < 0)\n    {\n        return;\n    }\n    int param = _381;\n    vec4 _390 = fa_pal_texel(param);\n    int _396 = min(int(_390.x), 64);\n    int _400 = int(_390.y);\n    int _405 = max(int(_390.z), 1);\n    int _409 = int(_390.w);\n    int _412 = _409 & 1;\n    int _413 = 1 + _412;\n    int _417 = _413 + ((_409 >> 1) & 1);\n    if (gl_VertexID >= _400)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _457;\n    for (int i = 0; i < _396; i++)\n    {\n        int param_1 = (_381 + 1) + (i >> 1);\n        vec4 _452 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _457 = _452.xy;\n        }\n        else\n        {\n            _457 = _452.zw;\n        }\n        int _475 = ((int(_457.x) * _400) + gl_VertexID) * _417;\n        int param_2 = _475;\n        int param_3 = _405;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _457.y);\n        if (shading)\n        {\n            if (_412 != 0)\n            {\n                int param_4 = _475 + 1;\n                int param_5 = _405;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _457.y);\n            }\n            if ((_409 & 2) != 0)\n            {\n                int param_6 = _475 + _413;\n                int param_7 = _405;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _457.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _534 = tangent;\n    vec3 _536 = _534.xyz + dt;\n    tangent.x = _536.x;\n    tangent.y = _536.y;\n    tangent.z = _536.z;\n    bool _550;\n    if (shading)\n    {\n        _550 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _550 = shading;\n    }\n    if (_550)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_409 & 2) != 0)\n        {\n            vec4 _566 = tangent;\n            vec4 _568 = tangent;\n            vec4 _573 = tangent;\n            vec3 _575 = _573.xyz * inversesqrt(max(dot(_566.xyz, _568.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _575.x;\n            tangent.y = _575.y;\n            tangent.z = _575.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _237 = cross(model[1].xyz, model[2].xyz);\n    float _241 = (dot(model[0].xyz, _237) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_237 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _241, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _241), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _106 = fa_mesh_vs_params[11].x > 0.0;\n    bool _113;\n    if (_106)\n    {\n        _113 = p.w > 0.0;\n    }\n    else\n    {\n        _113 = _106;\n    }\n    if (_113)\n    {\n        vec2 _127 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _128 = p;\n        float _131 = p.w;\n        float _142 = p.w;\n        vec2 _143 = (floor(((_128.xy / vec2(_131)) * _127) + vec2(0.5)) / _127) * _142;\n        p.x = _143.x;\n        p.y = _143.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _155;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _155 = uv * p.w;\n    }\n    else\n    {\n        _155 = uv;\n    }\n    return _155;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _607 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _787 = _607.uv;\n    VertexData param_6 = _607;\n    vertex(param_6);\n    _787 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _638 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _638;\n    vec4 param_7 = _638;\n    vec4 _641 = fa_retro_snap(param_7);\n    clip = _641;\n    vec2 param_8 = _787;\n    vec4 param_9 = _641;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3((fa_attr_uv1 * fa_mesh_vs_params[10].xy) + fa_mesh_vs_params[10].zw, float(fa_mesh_vs_params[10].x > 0.0));\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_98",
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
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
            "inst_name": "_3088",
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
    "mesh_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _163 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_163 >> 16) & 255), float((_163 >> 8) & 255), float(_163 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _324 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _324) & 65535u);\n    return float((weights[i >> 1] >> _324) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _371 = int(fa_skin[1].x);\n    if (_371 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _388 = uintBitsToFloat(weights[i]);\n            int _401 = base + ((int(joints[i]) + ((_388 < 0.0) ? 256 : 0)) * 3);\n            float _404 = abs(_388);\n            int param = _401;\n            r0 += (fa_pal_texel(param) * _404);\n            int param_1 = _401 + 1;\n            r1 += (fa_pal_texel(param_1) * _404);\n            int param_2 = _401 + 2;\n            r2 += (fa_pal_texel(param_2) * _404);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _371)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _455 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_455 == 0.0)\n            {\n                break;\n            }\n            int _466 = base + (param_6 * 3);\n            total += _455;\n            int param_7 = _466;\n            r0 += (fa_pal_texel(param_7) * _455);\n            int param_8 = _466 + 1;\n            r1 += (fa_pal_texel(param_8) * _455);\n            int param_9 = _466 + 2;\n            r2 += (fa_pal_texel(param_9) * _455);\n        }\n        if ((_371 < 8) && (total > 0.0))\n        {\n            vec4 _504 = vec4(total);\n            r0 /= _504;\n            r1 /= _504;\n            r2 /= _504;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _222 = cross(model[1].xyz, model[2].xyz);\n    float _226 = (dot(model[0].xyz, _222) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_222 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _226, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _226), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _91 = fa_mesh_vs_params[11].x > 0.0;\n    bool _98;\n    if (_91)\n    {\n        _98 = p.w > 0.0;\n    }\n    else\n    {\n        _98 = _91;\n    }\n    if (_98)\n    {\n        vec2 _112 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _113 = p;\n        float _116 = p.w;\n        float _127 = p.w;\n        vec2 _128 = (floor(((_113.xy / vec2(_116)) * _112) + vec2(0.5)) / _112) * _127;\n        p.x = _128.x;\n        p.y = _128.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _140;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _140 = uv * p.w;\n    }\n    else\n    {\n        _140 = uv;\n    }\n    return _140;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _578 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _737 = _578.uv;\n    VertexData param_6 = _578;\n    vertex(param_6);\n    _737 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _609 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _609;\n    vec4 param_7 = _609;\n    vec4 _612 = fa_retro_snap(param_7);\n    clip = _612;\n    vec2 param_8 = _737;\n    vec4 param_9 = _612;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _699 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _699;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    fa_shade_vertex(param_3, param_4, param_5, param_6, param_7, param_8);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "size": 1200,
            "struct_name": "fa_mesh_fs_params",
            "inst_name": "_1277",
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
            "inst_name": "_3088",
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
      },
      "fsFrom": "mesh"
    },
    "mesh_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nlayout(location = 5) out vec3 fa_lm;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _193 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_193 >> 16) & 255), float((_193 >> 8) & 255), float(_193 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _620;\n    if (h <= (-3))\n    {\n        _620 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _620 = h;\n    }\n    return _620;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _640 = fa_morph_header();\n    if (_640 < 0)\n    {\n        return;\n    }\n    int param = _640;\n    vec4 _649 = fa_pal_texel(param);\n    int _655 = min(int(_649.x), 64);\n    int _659 = int(_649.y);\n    int _664 = max(int(_649.z), 1);\n    int _668 = int(_649.w);\n    int _671 = _668 & 1;\n    int _672 = 1 + _671;\n    int _676 = _672 + ((_668 >> 1) & 1);\n    if (gl_VertexID >= _659)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _716;\n    for (int i = 0; i < _655; i++)\n    {\n        int param_1 = (_640 + 1) + (i >> 1);\n        vec4 _711 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _716 = _711.xy;\n        }\n        else\n        {\n            _716 = _711.zw;\n        }\n        int _734 = ((int(_716.x) * _659) + gl_VertexID) * _676;\n        int param_2 = _734;\n        int param_3 = _664;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _716.y);\n        if (shading)\n        {\n            if (_671 != 0)\n            {\n                int param_4 = _734 + 1;\n                int param_5 = _664;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _716.y);\n            }\n            if ((_668 & 2) != 0)\n            {\n                int param_6 = _734 + _672;\n                int param_7 = _664;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _716.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _793 = tangent;\n    vec3 _795 = _793.xyz + dt;\n    tangent.x = _795.x;\n    tangent.y = _795.y;\n    tangent.z = _795.z;\n    bool _809;\n    if (shading)\n    {\n        _809 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _809 = shading;\n    }\n    if (_809)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_668 & 2) != 0)\n        {\n            vec4 _825 = tangent;\n            vec4 _827 = tangent;\n            vec4 _832 = tangent;\n            vec3 _834 = _832.xyz * inversesqrt(max(dot(_825.xyz, _827.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _834.x;\n            tangent.y = _834.y;\n            tangent.z = _834.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _354 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _354) & 65535u);\n    return float((weights[i >> 1] >> _354) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _401 = int(fa_skin[1].x);\n    if (_401 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _418 = uintBitsToFloat(weights[i]);\n            int _431 = base + ((int(joints[i]) + ((_418 < 0.0) ? 256 : 0)) * 3);\n            float _434 = abs(_418);\n            int param = _431;\n            r0 += (fa_pal_texel(param) * _434);\n            int param_1 = _431 + 1;\n            r1 += (fa_pal_texel(param_1) * _434);\n            int param_2 = _431 + 2;\n            r2 += (fa_pal_texel(param_2) * _434);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _401)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _485 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_485 == 0.0)\n            {\n                break;\n            }\n            int _496 = base + (param_6 * 3);\n            total += _485;\n            int param_7 = _496;\n            r0 += (fa_pal_texel(param_7) * _485);\n            int param_8 = _496 + 1;\n            r1 += (fa_pal_texel(param_8) * _485);\n            int param_9 = _496 + 2;\n            r2 += (fa_pal_texel(param_9) * _485);\n        }\n        if ((_401 < 8) && (total > 0.0))\n        {\n            vec4 _534 = vec4(total);\n            r0 /= _534;\n            r1 /= _534;\n            r2 /= _534;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _252 = cross(model[1].xyz, model[2].xyz);\n    float _256 = (dot(model[0].xyz, _252) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_252 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _256, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _256), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _121 = fa_mesh_vs_params[11].x > 0.0;\n    bool _128;\n    if (_121)\n    {\n        _128 = p.w > 0.0;\n    }\n    else\n    {\n        _128 = _121;\n    }\n    if (_128)\n    {\n        vec2 _142 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _143 = p;\n        float _146 = p.w;\n        float _157 = p.w;\n        vec2 _158 = (floor(((_143.xy / vec2(_146)) * _142) + vec2(0.5)) / _142) * _157;\n        p.x = _158.x;\n        p.y = _158.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _170;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _170 = uv * p.w;\n    }\n    else\n    {\n        _170 = uv;\n    }\n    return _170;\n}\n\nvoid fa_shade_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _866 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1043 = _866.uv;\n    VertexData param_6 = _866;\n    vertex(param_6);\n    _1043 = param_6.uv;\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _897 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * vec4(param_6.world_pos, 1.0);\n    vec4 clip = _897;\n    vec4 param_7 = _897;\n    vec4 _900 = fa_retro_snap(param_7);\n    clip = _900;\n    vec2 param_8 = _1043;\n    vec4 param_9 = _900;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    gl_Position = clip;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _930 = int(fa_inst_m0.w);\n    fa_anim_header = _930;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _930;\n    mat4 _1010 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1010;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    fa_shade_vertex(param_6, param_7, param_8, param_9, param_10, param_11);\n    fa_lm = vec3(0.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_114",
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
            "inst_name": "_388",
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
            "inst_name": "_1277",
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
            "inst_name": "_3088",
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
    "prepass": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_vel_params[9];\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _161 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_161 >> 16) & 255), float((_161 >> 8) & 255), float(_161 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _224 = cross(model[1].xyz, model[2].xyz);\n    float _228 = (dot(model[0].xyz, _224) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_224 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _228, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _228), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _88 = fa_mesh_vs_params[11].x > 0.0;\n    bool _95;\n    if (_88)\n    {\n        _95 = p.w > 0.0;\n    }\n    else\n    {\n        _95 = _88;\n    }\n    if (_95)\n    {\n        vec2 _109 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _110 = p;\n        float _113 = p.w;\n        float _124 = p.w;\n        vec2 _125 = (floor(((_110.xy / vec2(_113)) * _109) + vec2(0.5)) / _109) * _124;\n        p.x = _125.x;\n        p.y = _125.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _137;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _137 = uv * p.w;\n    }\n    else\n    {\n        _137 = uv;\n    }\n    return _137;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2);\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _358;\n    if (has_prev)\n    {\n        _358 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _358 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _373 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _634 = _373.uv;\n    VertexData param_6 = _373;\n    vertex(param_6);\n    _634 = param_6.uv;\n    mat4 _381 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _388 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _407 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _388;\n    vec4 clip = _407;\n    vec4 param_7 = _407;\n    vec4 _413 = fa_retro_snap(param_7);\n    clip = _413;\n    vec2 param_8 = _634;\n    vec4 param_9 = _413;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_381 * _388).z;\n    fa_pre_r0 = vec3(_381[0].x, _381[1].x, _381[2].x);\n    fa_pre_r1 = vec3(_381[0].y, _381[1].y, _381[2].y);\n    fa_pre_r2 = vec3(_381[0].z, _381[1].z, _381[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_358)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _388).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    bool param_6 = true;\n    fa_prepass_vertex(param, param_1, param_2, param_3, param_4, param_5, param_6);\n}\n\n",
      "fs": "#version 430\n#if defined(GL_EXT_control_flow_attributes)\n#extension GL_EXT_control_flow_attributes : require\n#define SPIRV_CROSS_FLATTEN [[flatten]]\n#define SPIRV_CROSS_BRANCH [[dont_flatten]]\n#define SPIRV_CROSS_UNROLL [[unroll]]\n#define SPIRV_CROSS_LOOP [[dont_unroll]]\n#else\n#define SPIRV_CROSS_FLATTEN\n#define SPIRV_CROSS_BRANCH\n#define SPIRV_CROSS_UNROLL\n#define SPIRV_CROSS_LOOP\n#endif\n\nstruct SurfaceInput\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 vertex_color;\n    vec3 view_dir;\n    bool front_facing;\n};\n\nstruct Surface\n{\n    vec3 albedo;\n    float alpha;\n    vec3 normal;\n    float metallic;\n    float roughness;\n    float occlusion;\n    vec3 emission;\n    float clearcoat;\n    float clearcoat_roughness;\n    vec3 sheen_color;\n    float sheen_roughness;\n    float anisotropy;\n    float anisotropy_rotation;\n    float specular;\n    float ior;\n    vec3 specular_color;\n    float transmission;\n    float thickness;\n    vec3 attenuation_color;\n    float attenuation_distance;\n    float hair;\n    float hair_shift;\n    float hair_secondary_shift;\n    vec3 hair_secondary_color;\n    float hair_wrap;\n    vec2 hair_flow;\n};\n\nuniform vec4 fa_mesh_fs_params[75];\nlayout(binding = 0) uniform sampler2D fa_light_tex_fa_shadow_smp;\nlayout(binding = 1) uniform sampler2D fa_tex_fa_smp;\nlayout(binding = 2) uniform sampler2D fa_normal_tex_fa_smp;\nlayout(binding = 3) uniform sampler2D fa_mr_tex_fa_smp;\nlayout(binding = 4) uniform sampler2D fa_occlusion_tex_fa_smp;\nlayout(binding = 5) uniform sampler2D fa_emissive_tex_fa_smp;\n\nlayout(location = 0) in vec3 fa_world_pos;\nlayout(location = 1) in vec3 fa_world_normal;\nlayout(location = 2) in vec4 fa_world_tangent;\nlayout(location = 3) in vec2 fa_uv;\nlayout(location = 4) in vec4 fa_vertex_color;\nlayout(location = 6) in vec3 fa_pre_r0;\nlayout(location = 7) in vec3 fa_pre_r1;\nlayout(location = 8) in vec3 fa_pre_r2;\nlayout(location = 0) out vec4 fa_frag_color;\nlayout(location = 5) in float fa_pre_depth;\nlayout(location = 9) in vec3 fa_vel_cur;\nlayout(location = 10) in vec3 fa_vel_prev;\nlayout(location = 1) out vec2 fa_frag_velocity;\nvec3 fa_fog_behind;\nfloat fa_fog_behind_k;\nvec3 fa_pv_light;\nfloat fa_pv_cover;\nvec3 fa_pv_info;\nfloat fa_footprint;\n\nvoid fa_inst_load()\n{\n}\n\nfloat fa_world_footprint()\n{\n    return max(fwidth(fa_world_pos.x), fwidth(fa_world_pos.z));\n}\n\nvec2 fa_retro_uv(vec2 uv)\n{\n    vec2 _673;\n    if (fa_mesh_fs_params[56].z > 0.5)\n    {\n        _673 = uv * gl_FragCoord.w;\n    }\n    else\n    {\n        _673 = uv;\n    }\n    return _673;\n}\n\nvec4 fa_vt_texel(int t)\n{\n    return texelFetch(fa_light_tex_fa_shadow_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_vt_page(vec4 info, vec2 uv, int level)\n{\n    float _216;\n    if (info.x < 0.0)\n    {\n        _216 = (-1.0) - info.x;\n    }\n    else\n    {\n        _216 = info.x;\n    }\n    int _228 = int(_216);\n    int param = _228 + (level >> 1);\n    vec4 _235 = fa_vt_texel(param);\n    vec2 _240;\n    if ((level & 1) == 0)\n    {\n        _240 = _235.xy;\n    }\n    else\n    {\n        _240 = _235.zw;\n    }\n    vec2 _259 = max(floor(info.yz * exp2(-float(level))), vec2(1.0));\n    vec2 _262 = fract(uv);\n    vec2 _277 = min(floor((_262 * _259) * vec2(0.0078125)), ceil(_259 * vec2(0.0078125)) - vec2(1.0));\n    int _293 = (int(_240.x) + (int(_277.y) * int(_240.y))) + int(_277.x);\n    int param_1 = (_228 + 8) + (_293 >> 2);\n    vec4 _302 = fa_vt_texel(param_1);\n    int _305 = _293 & 3;\n    float _309;\n    if (_305 == 0)\n    {\n        _309 = _302.x;\n    }\n    else\n    {\n        float _317;\n        if (_305 == 1)\n        {\n            _317 = _302.y;\n        }\n        else\n        {\n            float _325;\n            if (_305 == 2)\n            {\n                _325 = _302.z;\n            }\n            else\n            {\n                _325 = _302.w;\n            }\n            _317 = _325;\n        }\n        _309 = _317;\n    }\n    float _339 = max(_309 - 1.0, 0.0);\n    float _344 = floor(_339 * 0.000244140625);\n    float _349 = _339 - (_344 * 4096.0);\n    float _354 = floor(_349 * 0.015625);\n    vec2 _370 = max(floor(info.yz * exp2(-_344)), vec2(1.0));\n    return vec4((((vec2(_349 - (_354 * 64.0), _354) * 136.0) + vec2(4.0)) + clamp((_262 * _370) - (min(floor(_277 * exp2(float(level) - _344)), ceil(_370 * vec2(0.0078125)) - vec2(1.0)) * 128.0), vec2(-3.5), vec2(131.5))) / vec2(info.w), _370 / vec2(info.w));\n}\n\nvoid fa_vt_taps(vec4 info, vec2 uv, vec2 dx, vec2 dy, float bias, out vec4 fine, out vec4 coarse, out float weight)\n{\n    vec2 _427 = dx * info.yz;\n    vec2 _432 = dy * info.yz;\n    float _436 = dot(_427, _427);\n    float _440 = dot(_432, _432);\n    float _462 = max(floor(log2(max(info.y, info.z) * 0.0077519379556179046630859375)) + 1.0, 0.0);\n    float _473 = clamp((0.5 * log2(max(max(min(_436, _440), max(_436, _440) * 0.0625), 9.9999999392252902907785028219223e-09))) + bias, 0.0, _462);\n    float _476 = floor(_473);\n    weight = _473 - _476;\n    vec4 param = info;\n    vec2 param_1 = uv;\n    int param_2 = int(_476);\n    fine = fa_vt_page(param, param_1, param_2);\n    vec4 param_3 = info;\n    vec2 param_4 = uv;\n    int param_5 = int(min(_476 + 1.0, _462));\n    coarse = fa_vt_page(param_3, param_4, param_5);\n}\n\nvec4 fa_vt_grad(vec2 dx, vec2 dy, vec4 tap, float side)\n{\n    vec2 _503 = dx * tap.zw;\n    vec2 _508 = dy * tap.zw;\n    float _516 = max(length(_503), length(_508)) * side;\n    float _520;\n    if (_516 > 4.0)\n    {\n        _520 = 4.0 / _516;\n    }\n    else\n    {\n        _520 = 1.0;\n    }\n    return vec4(_503 * _520, _508 * _520);\n}\n\nvec4 fa_vt_tint(vec4 info, vec4 tap, float alpha)\n{\n    vec2 _562 = mod((tap.xy * info.w) - vec2(4.0), vec2(136.0));\n    vec2 _568 = min(_562, vec2(128.0) - _562);\n    vec3 _583 = vec3(0.5) + (cos((vec3(0.0, 0.3300000131130218505859375, 0.670000016689300537109375) + vec3(floor(log2(info.y / max(tap.z * info.w, 1.0)) + 0.5) * 0.189999997615814208984375)) * 6.283185482025146484375) * 0.5);\n    bvec3 _592 = bvec3(min(_568.x, _568.y) < 2.0);\n    return vec4(vec3(_592.x ? vec3(0.0).x : _583.x, _592.y ? vec3(0.0).y : _583.y, _592.z ? vec3(0.0).z : _583.z), alpha);\n}\n\nfloat fa_fix_of(float _packed, float scale)\n{\n    return mod(floor((_packed / scale) + 0.00999999977648258209228515625), 4.0);\n}\n\nvec3 fa_linear_to_srgb(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix((pow(c, vec3(0.4166666567325592041015625)) * 1.05499994754791259765625) - vec3(0.054999999701976776123046875), c * 12.9200000762939453125, step(c, vec3(0.003130800090730190277099609375)));\n}\n\nvec3 fa_srgb_to_linear(inout vec3 c)\n{\n    c = max(c, vec3(0.0));\n    return mix(pow((c + vec3(0.054999999701976776123046875)) * vec3(0.947867333889007568359375), vec3(2.400000095367431640625)), c * vec3(0.077399380505084991455078125), step(c, vec3(0.040449999272823333740234375)));\n}\n\nvec3 fa_tex_fix(inout vec3 c, float mode)\n{\n    if (mode > 1.5)\n    {\n        vec3 param = c;\n        vec3 _649 = fa_linear_to_srgb(param);\n        c = _649;\n    }\n    else\n    {\n        if (mode > 0.5)\n        {\n            vec3 param_1 = c;\n            vec3 _657 = fa_srgb_to_linear(param_1);\n            c = _657;\n        }\n    }\n    return c;\n}\n\nvec3 fa_tangent_normal(SurfaceInput i, vec3 m)\n{\n    vec3 _110;\n    if (i.front_facing)\n    {\n        _110 = i.world_normal;\n    }\n    else\n    {\n        _110 = -i.world_normal;\n    }\n    vec3 _134 = normalize(i.world_tangent.xyz - (_110 * dot(_110, i.world_tangent.xyz)));\n    vec3 _162 = normalize(((_134 * m.x) + ((cross(_110, _134) * i.world_tangent.w) * m.y)) + (_110 * m.z));\n    vec3 _165;\n    if (i.front_facing)\n    {\n        _165 = _162;\n    }\n    else\n    {\n        _165 = -_162;\n    }\n    return _165;\n}\n\nSurface fa_standard_surface(SurfaceInput i)\n{\n    vec2 _700 = dFdx(i.uv);\n    vec2 _704 = dFdy(i.uv);\n    vec4 base_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[63].z > 0.5)\n    {\n        vec4 param = fa_mesh_fs_params[63];\n        vec2 param_1 = i.uv;\n        vec2 param_2 = _700;\n        vec2 param_3 = _704;\n        float param_4 = fa_mesh_fs_params[12].w;\n        vec4 param_5;\n        vec4 param_6;\n        float param_7;\n        fa_vt_taps(param, param_1, param_2, param_3, param_4, param_5, param_6, param_7);\n        vec2 param_8 = _700;\n        vec2 param_9 = _704;\n        vec4 param_10 = param_5;\n        float param_11 = fa_mesh_fs_params[63].w;\n        vec4 _746 = fa_vt_grad(param_8, param_9, param_10, param_11);\n        vec2 param_12 = _700;\n        vec2 param_13 = _704;\n        vec4 param_14 = param_6;\n        float param_15 = fa_mesh_fs_params[63].w;\n        vec4 _757 = fa_vt_grad(param_12, param_13, param_14, param_15);\n        base_t = mix(textureGrad(fa_tex_fa_smp, param_5.xy, _746.xy, _746.zw), textureGrad(fa_tex_fa_smp, param_6.xy, _757.xy, _757.zw), vec4(param_7));\n        if (fa_mesh_fs_params[63].x < 0.0)\n        {\n            vec4 param_16 = fa_mesh_fs_params[63];\n            vec4 param_17 = param_5;\n            float param_18 = base_t.w;\n            base_t = fa_vt_tint(param_16, param_17, param_18);\n        }\n    }\n    else\n    {\n        base_t = texture(fa_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_19 = fa_mesh_fs_params[6].w;\n    float param_20 = 1.0;\n    vec3 param_21 = base_t.xyz;\n    float param_22 = fa_fix_of(param_19, param_20);\n    vec3 _816 = fa_tex_fix(param_21, param_22);\n    vec4 _1923 = base_t;\n    _1923.x = _816.x;\n    _1923.y = _816.y;\n    _1923.z = _816.z;\n    base_t = _1923;\n    vec4 _830 = (_1923 * fa_mesh_fs_params[2]) * i.vertex_color;\n    vec3 _1855 = i.world_normal;\n    vec2 _1878 = vec2(0.0);\n    if (fa_mesh_fs_params[6].z > 0.5)\n    {\n        vec2 _852 = dFdx(i.uv);\n        vec2 _856 = dFdy(i.uv);\n        vec4 normal_t;\n        SPIRV_CROSS_BRANCH\n        if (fa_mesh_fs_params[64].z > 0.5)\n        {\n            vec4 param_23 = fa_mesh_fs_params[64];\n            vec2 param_24 = i.uv;\n            vec2 param_25 = _852;\n            vec2 param_26 = _856;\n            float param_27 = fa_mesh_fs_params[12].w;\n            vec4 param_28;\n            vec4 param_29;\n            float param_30;\n            fa_vt_taps(param_23, param_24, param_25, param_26, param_27, param_28, param_29, param_30);\n            vec2 param_31 = _852;\n            vec2 param_32 = _856;\n            vec4 param_33 = param_28;\n            float param_34 = fa_mesh_fs_params[64].w;\n            vec4 _895 = fa_vt_grad(param_31, param_32, param_33, param_34);\n            vec2 param_35 = _852;\n            vec2 param_36 = _856;\n            vec4 param_37 = param_29;\n            float param_38 = fa_mesh_fs_params[64].w;\n            vec4 _906 = fa_vt_grad(param_35, param_36, param_37, param_38);\n            normal_t = mix(textureGrad(fa_normal_tex_fa_smp, param_28.xy, _895.xy, _895.zw), textureGrad(fa_normal_tex_fa_smp, param_29.xy, _906.xy, _906.zw), vec4(param_30));\n            if (fa_mesh_fs_params[64].x < 0.0)\n            {\n                vec4 param_39 = fa_mesh_fs_params[64];\n                vec4 param_40 = param_28;\n                float param_41 = normal_t.w;\n                normal_t = fa_vt_tint(param_39, param_40, param_41);\n            }\n        }\n        else\n        {\n            normal_t = texture(fa_normal_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n        }\n        float param_42 = fa_mesh_fs_params[6].w;\n        float param_43 = 16.0;\n        vec3 param_44 = normal_t.xyz;\n        float param_45 = fa_fix_of(param_42, param_43);\n        vec3 _965 = fa_tex_fix(param_44, param_45);\n        vec3 m = (_965 * 2.0) - vec3(1.0);\n        bool _972 = fa_mesh_fs_params[58].w > 0.5;\n        bool _979;\n        if (_972)\n        {\n            _979 = fa_mesh_fs_params[57].x > 0.0;\n        }\n        else\n        {\n            _979 = _972;\n        }\n        if (_979)\n        {\n            _1878 = m.xy;\n        }\n        else\n        {\n            vec3 _988 = m;\n            vec2 _990 = _988.xy * fa_mesh_fs_params[6].x;\n            vec3 _1932 = _988;\n            _1932.x = _990.x;\n            _1932.y = _990.y;\n            m = _1932;\n            SurfaceInput param_46 = i;\n            vec3 param_47 = _1932;\n            _1855 = fa_tangent_normal(param_46, param_47);\n        }\n    }\n    vec2 _1004 = dFdx(i.uv);\n    vec2 _1008 = dFdy(i.uv);\n    vec4 mrt;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[65].z > 0.5)\n    {\n        vec4 param_48 = fa_mesh_fs_params[65];\n        vec2 param_49 = i.uv;\n        vec2 param_50 = _1004;\n        vec2 param_51 = _1008;\n        float param_52 = fa_mesh_fs_params[12].w;\n        vec4 param_53;\n        vec4 param_54;\n        float param_55;\n        fa_vt_taps(param_48, param_49, param_50, param_51, param_52, param_53, param_54, param_55);\n        vec2 param_56 = _1004;\n        vec2 param_57 = _1008;\n        vec4 param_58 = param_53;\n        float param_59 = fa_mesh_fs_params[65].w;\n        vec4 _1047 = fa_vt_grad(param_56, param_57, param_58, param_59);\n        vec2 param_60 = _1004;\n        vec2 param_61 = _1008;\n        vec4 param_62 = param_54;\n        float param_63 = fa_mesh_fs_params[65].w;\n        vec4 _1058 = fa_vt_grad(param_60, param_61, param_62, param_63);\n        mrt = mix(textureGrad(fa_mr_tex_fa_smp, param_53.xy, _1047.xy, _1047.zw), textureGrad(fa_mr_tex_fa_smp, param_54.xy, _1058.xy, _1058.zw), vec4(param_55));\n        if (fa_mesh_fs_params[65].x < 0.0)\n        {\n            vec4 param_64 = fa_mesh_fs_params[65];\n            vec4 param_65 = param_53;\n            float param_66 = mrt.w;\n            mrt = fa_vt_tint(param_64, param_65, param_66);\n        }\n    }\n    else\n    {\n        mrt = texture(fa_mr_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_67 = fa_mesh_fs_params[6].w;\n    float param_68 = 64.0;\n    vec3 param_69 = mrt.xyz;\n    float param_70 = fa_fix_of(param_67, param_68);\n    vec3 _1116 = fa_tex_fix(param_69, param_70);\n    vec4 _1936 = mrt;\n    _1936.x = _1116.x;\n    _1936.y = _1116.y;\n    _1936.z = _1116.z;\n    mrt = _1936;\n    vec2 _1142 = dFdx(i.uv);\n    vec2 _1146 = dFdy(i.uv);\n    vec4 occ_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[66].z > 0.5)\n    {\n        vec4 param_71 = fa_mesh_fs_params[66];\n        vec2 param_72 = i.uv;\n        vec2 param_73 = _1142;\n        vec2 param_74 = _1146;\n        float param_75 = fa_mesh_fs_params[12].w;\n        vec4 param_76;\n        vec4 param_77;\n        float param_78;\n        fa_vt_taps(param_71, param_72, param_73, param_74, param_75, param_76, param_77, param_78);\n        vec2 param_79 = _1142;\n        vec2 param_80 = _1146;\n        vec4 param_81 = param_76;\n        float param_82 = fa_mesh_fs_params[66].w;\n        vec4 _1185 = fa_vt_grad(param_79, param_80, param_81, param_82);\n        vec2 param_83 = _1142;\n        vec2 param_84 = _1146;\n        vec4 param_85 = param_77;\n        float param_86 = fa_mesh_fs_params[66].w;\n        vec4 _1196 = fa_vt_grad(param_83, param_84, param_85, param_86);\n        occ_t = mix(textureGrad(fa_occlusion_tex_fa_smp, param_76.xy, _1185.xy, _1185.zw), textureGrad(fa_occlusion_tex_fa_smp, param_77.xy, _1196.xy, _1196.zw), vec4(param_78));\n        if (fa_mesh_fs_params[66].x < 0.0)\n        {\n            vec4 param_87 = fa_mesh_fs_params[66];\n            vec4 param_88 = param_76;\n            float param_89 = occ_t.w;\n            occ_t = fa_vt_tint(param_87, param_88, param_89);\n        }\n    }\n    else\n    {\n        occ_t = texture(fa_occlusion_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    float param_90 = fa_mesh_fs_params[6].w;\n    float param_91 = 256.0;\n    vec3 param_92 = occ_t.xyz;\n    float param_93 = fa_fix_of(param_90, param_91);\n    vec3 _1256 = fa_tex_fix(param_92, param_93);\n    vec2 _1268 = dFdx(i.uv);\n    vec2 _1272 = dFdy(i.uv);\n    vec4 emissive_t;\n    SPIRV_CROSS_BRANCH\n    if (fa_mesh_fs_params[67].z > 0.5)\n    {\n        vec4 param_94 = fa_mesh_fs_params[67];\n        vec2 param_95 = i.uv;\n        vec2 param_96 = _1268;\n        vec2 param_97 = _1272;\n        float param_98 = fa_mesh_fs_params[12].w;\n        vec4 param_99;\n        vec4 param_100;\n        float param_101;\n        fa_vt_taps(param_94, param_95, param_96, param_97, param_98, param_99, param_100, param_101);\n        vec2 param_102 = _1268;\n        vec2 param_103 = _1272;\n        vec4 param_104 = param_99;\n        float param_105 = fa_mesh_fs_params[67].w;\n        vec4 _1311 = fa_vt_grad(param_102, param_103, param_104, param_105);\n        vec2 param_106 = _1268;\n        vec2 param_107 = _1272;\n        vec4 param_108 = param_100;\n        float param_109 = fa_mesh_fs_params[67].w;\n        vec4 _1322 = fa_vt_grad(param_106, param_107, param_108, param_109);\n        emissive_t = mix(textureGrad(fa_emissive_tex_fa_smp, param_99.xy, _1311.xy, _1311.zw), textureGrad(fa_emissive_tex_fa_smp, param_100.xy, _1322.xy, _1322.zw), vec4(param_101));\n        if (fa_mesh_fs_params[67].x < 0.0)\n        {\n            vec4 param_110 = fa_mesh_fs_params[67];\n            vec4 param_111 = param_99;\n            float param_112 = emissive_t.w;\n            emissive_t = fa_vt_tint(param_110, param_111, param_112);\n        }\n    }\n    else\n    {\n        emissive_t = texture(fa_emissive_tex_fa_smp, i.uv, fa_mesh_fs_params[12].w);\n    }\n    if (fa_mesh_fs_params[56].w > 0.0)\n    {\n        emissive_t = vec4(1.0);\n    }\n    float param_113 = fa_mesh_fs_params[6].w;\n    float param_114 = 4.0;\n    vec3 param_115 = emissive_t.xyz;\n    float param_116 = fa_fix_of(param_113, param_114);\n    vec3 _1392 = fa_tex_fix(param_115, param_116);\n    float _1860 = fa_mesh_fs_params[20].x;\n    float _1861 = fa_mesh_fs_params[20].y;\n    float _1864 = fa_mesh_fs_params[20].z;\n    float _1863 = fa_mesh_fs_params[21].w;\n    float _1866 = fa_mesh_fs_params[22].x;\n    if (fa_mesh_fs_params[22].z > 0.5)\n    {\n        if (mod(fa_mesh_fs_params[22].z, 2.0) > 0.5)\n        {\n            _1860 *= _1256.y;\n            _1861 *= _1256.z;\n            _1863 *= occ_t.w;\n        }\n        if (fa_mesh_fs_params[22].z > 1.5)\n        {\n            _1864 *= mrt.x;\n            _1866 *= mrt.w;\n        }\n    }\n    return Surface(_830.xyz, _830.w, _1855, clamp(fa_mesh_fs_params[5].x * _1116.z, 0.0, 1.0), clamp(fa_mesh_fs_params[5].y * _1116.y, 0.0500000007450580596923828125, 1.0), 1.0 + (fa_mesh_fs_params[6].y * (_1256.x - 1.0)), fa_mesh_fs_params[3].xyz + (fa_mesh_fs_params[4].xyz * _1392), _1860, _1861, fa_mesh_fs_params[21].xyz, _1863, _1864, fa_mesh_fs_params[20].w, _1866, fa_mesh_fs_params[22].y, fa_mesh_fs_params[23].xyz, fa_mesh_fs_params[30].x, fa_mesh_fs_params[30].y, fa_mesh_fs_params[31].xyz, fa_mesh_fs_params[30].z, fa_mesh_fs_params[57].x, fa_mesh_fs_params[57].y, fa_mesh_fs_params[57].z, fa_mesh_fs_params[58].xyz, fa_mesh_fs_params[57].w, _1878);\n}\n\nvoid surface(SurfaceInput i, inout Surface s)\n{\n    s.emission += (i.vertex_color.xyz * (i.uv.x * 2.0));\n}\n\nvoid main()\n{\n    fa_fog_behind = vec3(0.0);\n    fa_fog_behind_k = 0.0;\n    fa_pv_light = vec3(0.0);\n    fa_pv_cover = 0.0;\n    fa_pv_info = vec3(0.0);\n    fa_footprint = 0.0;\n    fa_inst_load();\n    fa_footprint = fa_world_footprint();\n    vec3 _1726 = normalize(fa_world_normal);\n    if (!gl_FrontFacing)\n    {\n        _1726 = -_1726;\n    }\n    vec2 param = fa_uv;\n    vec2 _1560 = fa_retro_uv(param);\n    bool _1568 = fa_mesh_fs_params[71].x > 0.0;\n    bool _1576;\n    if (_1568)\n    {\n        _1576 = gl_FragCoord.x >= fa_mesh_fs_params[71].x;\n    }\n    else\n    {\n        _1576 = _1568;\n    }\n    vec4 _1577;\n    if (_1576)\n    {\n        _1577 = fa_mesh_fs_params[70];\n    }\n    else\n    {\n        _1577 = fa_mesh_fs_params[0];\n    }\n    vec3 _1590 = normalize(_1577.xyz - fa_world_pos);\n    SurfaceInput param_1 = SurfaceInput(fa_world_pos, _1726, fa_world_tangent, _1560, fa_vertex_color, _1590, gl_FrontFacing);\n    SurfaceInput param_2 = SurfaceInput(fa_world_pos, _1726, fa_world_tangent, _1560, fa_vertex_color, _1590, gl_FrontFacing);\n    Surface param_3 = fa_standard_surface(param_1);\n    surface(param_2, param_3);\n    vec3 _1605 = normalize(param_3.normal);\n    vec3 _1620 = normalize(vec3(dot(fa_pre_r0, _1605), dot(fa_pre_r1, _1605), dot(fa_pre_r2, _1605)));\n    float _1632 = _1620.z;\n    vec2 e = _1620.xy / vec2((abs(_1620.x) + abs(_1620.y)) + abs(_1632));\n    if (_1632 < 0.0)\n    {\n        e = (vec2(1.0) - abs(e.yx)) * vec2((e.x >= 0.0) ? 1.0 : (-1.0), (e.y >= 0.0) ? 1.0 : (-1.0));\n    }\n    fa_frag_color = vec4(min(fa_pre_depth, 60000.0), e, 1.0);\n    vec2 motion = vec2(1024.0);\n    bool _1675 = fa_vel_cur.z > 9.9999997473787516355514526367188e-06;\n    bool _1682;\n    if (_1675)\n    {\n        _1682 = fa_vel_prev.z > 9.9999997473787516355514526367188e-06;\n    }\n    else\n    {\n        _1682 = _1675;\n    }\n    if (_1682)\n    {\n        motion = clamp(((vec2(fa_vel_prev.x, -fa_vel_prev.y) / vec2(fa_vel_prev.z)) * 0.5) - ((vec2(fa_vel_cur.x, -fa_vel_cur.y) / vec2(fa_vel_cur.z)) * 0.5), vec2(-4.0), vec2(4.0));\n    }\n    fa_frag_velocity = motion;\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "slot": 2,
            "stage": "vertex",
            "size": 144,
            "struct_name": "fa_vel_params",
            "inst_name": "_354",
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
            "inst_name": "_667",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
          }
        ]
      }
    },
    "prepass_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 11) in vec4 fa_prev_r0;\nlayout(location = 12) in vec4 fa_prev_r1;\nlayout(location = 13) in vec4 fa_prev_r2;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _200 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_200 >> 16) & 255), float((_200 >> 8) & 255), float(_200 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _383;\n    if (h <= (-3))\n    {\n        _383 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _383 = h;\n    }\n    return _383;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _406 = fa_morph_header();\n    if (_406 < 0)\n    {\n        return;\n    }\n    int param = _406;\n    vec4 _415 = fa_pal_texel(param);\n    int _421 = min(int(_415.x), 64);\n    int _425 = int(_415.y);\n    int _430 = max(int(_415.z), 1);\n    int _434 = int(_415.w);\n    int _437 = _434 & 1;\n    int _438 = 1 + _437;\n    int _442 = _438 + ((_434 >> 1) & 1);\n    if (gl_VertexID >= _425)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _482;\n    for (int i = 0; i < _421; i++)\n    {\n        int param_1 = (_406 + 1) + (i >> 1);\n        vec4 _477 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _482 = _477.xy;\n        }\n        else\n        {\n            _482 = _477.zw;\n        }\n        int _500 = ((int(_482.x) * _425) + gl_VertexID) * _442;\n        int param_2 = _500;\n        int param_3 = _430;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _482.y);\n        if (shading)\n        {\n            if (_437 != 0)\n            {\n                int param_4 = _500 + 1;\n                int param_5 = _430;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _482.y);\n            }\n            if ((_434 & 2) != 0)\n            {\n                int param_6 = _500 + _438;\n                int param_7 = _430;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _482.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _559 = tangent;\n    vec3 _561 = _559.xyz + dt;\n    tangent.x = _561.x;\n    tangent.y = _561.y;\n    tangent.z = _561.z;\n    bool _575;\n    if (shading)\n    {\n        _575 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _575 = shading;\n    }\n    if (_575)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_434 & 2) != 0)\n        {\n            vec4 _591 = tangent;\n            vec4 _593 = tangent;\n            vec4 _598 = tangent;\n            vec3 _600 = _598.xyz * inversesqrt(max(dot(_591.xyz, _593.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _600.x;\n            tangent.y = _600.y;\n            tangent.z = _600.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _263 = cross(model[1].xyz, model[2].xyz);\n    float _267 = (dot(model[0].xyz, _263) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_263 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _267, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _267), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _128 = fa_mesh_vs_params[11].x > 0.0;\n    bool _135;\n    if (_128)\n    {\n        _135 = p.w > 0.0;\n    }\n    else\n    {\n        _135 = _128;\n    }\n    if (_135)\n    {\n        vec2 _149 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _150 = p;\n        float _153 = p.w;\n        float _164 = p.w;\n        vec2 _165 = (floor(((_150.xy / vec2(_153)) * _149) + vec2(0.5)) / _149) * _164;\n        p.x = _165.x;\n        p.y = _165.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _177;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _177 = uv * p.w;\n    }\n    else\n    {\n        _177 = uv;\n    }\n    return _177;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _627 = fa_pal_texel(param);\n    int _632 = min(int(_627.x), 64);\n    int _636 = int(_627.y);\n    int _641 = max(int(_627.z), 1);\n    int _645 = int(_627.w);\n    int _653 = (1 + (_645 & 1)) + ((_645 >> 1) & 1);\n    if (gl_VertexID >= _636)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _684;\n    for (int i = 0; i < _632; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _679 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _684 = _679.xy;\n        }\n        else\n        {\n            _684 = _679.zw;\n        }\n        int param_2 = ((int(_684.x) * _636) + gl_VertexID) * _653;\n        int param_3 = _641;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _684.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _720 = int(fa_skin[0].z);\n    int hp = _720;\n    int _723;\n    if (_720 == (-2))\n    {\n        _723 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _723 = fa_morph_at(param);\n    }\n    hp = _723;\n    if (_723 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    return fa_rows_to_mat4(param, param_1, param_2) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _839;\n    if (has_prev)\n    {\n        _839 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _839 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _854 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1137 = _854.uv;\n    VertexData param_6 = _854;\n    vertex(param_6);\n    _1137 = param_6.uv;\n    mat4 _862 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _869 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _888 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _869;\n    vec4 clip = _888;\n    vec4 param_7 = _888;\n    vec4 _894 = fa_retro_snap(param_7);\n    clip = _894;\n    vec2 param_8 = _1137;\n    vec4 param_9 = _894;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_862 * _869).z;\n    fa_pre_r0 = vec3(_862[0].x, _862[1].x, _862[2].x);\n    fa_pre_r1 = vec3(_862[0].y, _862[1].y, _862[2].y);\n    fa_pre_r2 = vec3(_862[0].z, _862[1].z, _862[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_839)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _869).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    fa_anim_prev = int(fa_inst_m1.w);\n    fa_inst_begin();\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = true;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "inst_name": "_121",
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
            "inst_name": "_397",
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
            "inst_name": "_835",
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
            "inst_name": "_667",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _188 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_188 >> 16) & 255), float((_188 >> 8) & 255), float(_188 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _352 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _352) & 65535u);\n    return float((weights[i >> 1] >> _352) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _398 = int(fa_skin[1].x);\n    if (_398 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _415 = uintBitsToFloat(weights[i]);\n            int _428 = base + ((int(joints[i]) + ((_415 < 0.0) ? 256 : 0)) * 3);\n            float _431 = abs(_415);\n            int param = _428;\n            r0 += (fa_pal_texel(param) * _431);\n            int param_1 = _428 + 1;\n            r1 += (fa_pal_texel(param_1) * _431);\n            int param_2 = _428 + 2;\n            r2 += (fa_pal_texel(param_2) * _431);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _398)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _482 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_482 == 0.0)\n            {\n                break;\n            }\n            int _493 = base + (param_6 * 3);\n            total += _482;\n            int param_7 = _493;\n            r0 += (fa_pal_texel(param_7) * _482);\n            int param_8 = _493 + 1;\n            r1 += (fa_pal_texel(param_8) * _482);\n            int param_9 = _493 + 2;\n            r2 += (fa_pal_texel(param_9) * _482);\n        }\n        if ((_398 < 8) && (total > 0.0))\n        {\n            vec4 _531 = vec4(total);\n            r0 /= _531;\n            r1 /= _531;\n            r2 /= _531;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _251 = cross(model[1].xyz, model[2].xyz);\n    float _255 = (dot(model[0].xyz, _251) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_251 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _255, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _255), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _116 = fa_mesh_vs_params[11].x > 0.0;\n    bool _123;\n    if (_116)\n    {\n        _123 = p.w > 0.0;\n    }\n    else\n    {\n        _123 = _116;\n    }\n    if (_123)\n    {\n        vec2 _137 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _138 = p;\n        float _141 = p.w;\n        float _152 = p.w;\n        vec2 _153 = (floor(((_138.xy / vec2(_141)) * _137) + vec2(0.5)) / _137) * _152;\n        p.x = _153.x;\n        p.y = _153.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _165;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _165 = uv * p.w;\n    }\n    else\n    {\n        _165 = uv;\n    }\n    return _165;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _616 = int(fa_skin[1].x);\n    if (_616 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _633 = uintBitsToFloat(weights[i]);\n            int _645 = base + ((int(joints[i]) + ((_633 < 0.0) ? 256 : 0)) * 3);\n            float _648 = abs(_633);\n            int param = _645;\n            r0 += (fa_prev_pal_texel(param) * _648);\n            int param_1 = _645 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _648);\n            int param_2 = _645 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _648);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _616)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _699 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_699 == 0.0)\n            {\n                break;\n            }\n            int _710 = base + (param_6 * 3);\n            total += _699;\n            int param_7 = _710;\n            r0 += (fa_prev_pal_texel(param_7) * _699);\n            int param_8 = _710 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _699);\n            int param_9 = _710 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _699);\n        }\n        if ((_616 < 8) && (total > 0.0))\n        {\n            vec4 _748 = vec4(total);\n            r0 /= _748;\n            r1 /= _748;\n            r2 /= _748;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1071 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return fa_rows_to_mat4(param, param_1, param_2) * _1071;\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _870;\n    if (has_prev)\n    {\n        _870 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _870 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _885 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1172 = _885.uv;\n    VertexData param_6 = _885;\n    vertex(param_6);\n    _1172 = param_6.uv;\n    mat4 _893 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _900 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _919 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _900;\n    vec4 clip = _919;\n    vec4 param_7 = _919;\n    vec4 _925 = fa_retro_snap(param_7);\n    clip = _925;\n    vec2 param_8 = _1172;\n    vec4 param_9 = _925;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_893 * _900).z;\n    fa_pre_r0 = vec3(_893[0].x, _893[1].x, _893[2].x);\n    fa_pre_r1 = vec3(_893[0].y, _893[1].y, _893[2].y);\n    fa_pre_r2 = vec3(_893[0].z, _893[1].z, _893[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_870)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _900).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_inst_begin();\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _1131 = fa_skin_matrix(param, param_1, param_2);\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1131;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    bool param_9 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_3, param_4, param_5, param_6, param_7, param_8, param_9);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "inst_name": "_866",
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
            "inst_name": "_667",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "prepass_skin_morph": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nuniform vec4 fa_vel_params[9];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\nlayout(binding = 2) uniform sampler2D fa_prev_pal_tex_fa_pal_smp;\n\nlayout(location = 0) out vec3 fa_world_pos;\nlayout(location = 1) out vec3 fa_world_normal;\nlayout(location = 2) out vec4 fa_world_tangent;\nlayout(location = 4) out vec4 fa_vertex_color;\nlayout(location = 3) out vec2 fa_uv;\nlayout(location = 5) out float fa_pre_depth;\nlayout(location = 6) out vec3 fa_pre_r0;\nlayout(location = 7) out vec3 fa_pre_r1;\nlayout(location = 8) out vec3 fa_pre_r2;\nlayout(location = 9) out vec3 fa_vel_cur;\nlayout(location = 10) out vec3 fa_vel_prev;\nlayout(location = 7) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 13) in vec4 fa_prev_r0;\nlayout(location = 14) in vec4 fa_prev_r1;\nlayout(location = 15) in vec4 fa_prev_r2;\nlayout(location = 9) in uvec4 fa_joints;\nlayout(location = 10) in uvec4 fa_weights;\nlayout(location = 6) in vec4 fa_inst_m1;\nlayout(location = 5) in vec4 fa_inst_m0;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 1) in vec3 fa_normal;\nlayout(location = 3) in vec4 fa_tangent;\nlayout(location = 8) in vec4 fa_inst_m3;\nlayout(location = 2) in vec2 fa_texcoord0;\nlayout(location = 4) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 fa_vtime;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _223 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_223 >> 16) & 255), float((_223 >> 8) & 255), float(_223 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _869;\n    if (h <= (-3))\n    {\n        _869 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _869 = h;\n    }\n    return _869;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _889 = fa_morph_header();\n    if (_889 < 0)\n    {\n        return;\n    }\n    int param = _889;\n    vec4 _898 = fa_pal_texel(param);\n    int _904 = min(int(_898.x), 64);\n    int _908 = int(_898.y);\n    int _913 = max(int(_898.z), 1);\n    int _917 = int(_898.w);\n    int _920 = _917 & 1;\n    int _921 = 1 + _920;\n    int _925 = _921 + ((_917 >> 1) & 1);\n    if (gl_VertexID >= _908)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _965;\n    for (int i = 0; i < _904; i++)\n    {\n        int param_1 = (_889 + 1) + (i >> 1);\n        vec4 _960 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _965 = _960.xy;\n        }\n        else\n        {\n            _965 = _960.zw;\n        }\n        int _983 = ((int(_965.x) * _908) + gl_VertexID) * _925;\n        int param_2 = _983;\n        int param_3 = _913;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _965.y);\n        if (shading)\n        {\n            if (_920 != 0)\n            {\n                int param_4 = _983 + 1;\n                int param_5 = _913;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _965.y);\n            }\n            if ((_917 & 2) != 0)\n            {\n                int param_6 = _983 + _921;\n                int param_7 = _913;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _965.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _1042 = tangent;\n    vec3 _1044 = _1042.xyz + dt;\n    tangent.x = _1044.x;\n    tangent.y = _1044.y;\n    tangent.z = _1044.z;\n    bool _1058;\n    if (shading)\n    {\n        _1058 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _1058 = shading;\n    }\n    if (_1058)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_917 & 2) != 0)\n        {\n            vec4 _1074 = tangent;\n            vec4 _1076 = tangent;\n            vec4 _1081 = tangent;\n            vec3 _1083 = _1081.xyz * inversesqrt(max(dot(_1074.xyz, _1076.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _1083.x;\n            tangent.y = _1083.y;\n            tangent.z = _1083.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _387 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _387) & 65535u);\n    return float((weights[i >> 1] >> _387) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _433 = int(fa_skin[1].x);\n    if (_433 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _450 = uintBitsToFloat(weights[i]);\n            int _463 = base + ((int(joints[i]) + ((_450 < 0.0) ? 256 : 0)) * 3);\n            float _466 = abs(_450);\n            int param = _463;\n            r0 += (fa_pal_texel(param) * _466);\n            int param_1 = _463 + 1;\n            r1 += (fa_pal_texel(param_1) * _466);\n            int param_2 = _463 + 2;\n            r2 += (fa_pal_texel(param_2) * _466);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _433)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _517 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_517 == 0.0)\n            {\n                break;\n            }\n            int _528 = base + (param_6 * 3);\n            total += _517;\n            int param_7 = _528;\n            r0 += (fa_pal_texel(param_7) * _517);\n            int param_8 = _528 + 1;\n            r1 += (fa_pal_texel(param_8) * _517);\n            int param_9 = _528 + 2;\n            r2 += (fa_pal_texel(param_9) * _517);\n        }\n        if ((_433 < 8) && (total > 0.0))\n        {\n            vec4 _566 = vec4(total);\n            r0 /= _566;\n            r1 /= _566;\n            r2 /= _566;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_time_now()\n{\n    return fa_mesh_vs_params[9];\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _286 = cross(model[1].xyz, model[2].xyz);\n    float _290 = (dot(model[0].xyz, _286) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_286 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _290, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _290), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvec4 fa_retro_snap(inout vec4 p)\n{\n    bool _151 = fa_mesh_vs_params[11].x > 0.0;\n    bool _158;\n    if (_151)\n    {\n        _158 = p.w > 0.0;\n    }\n    else\n    {\n        _158 = _151;\n    }\n    if (_158)\n    {\n        vec2 _172 = vec2(fa_mesh_vs_params[11].x * fa_mesh_vs_params[11].y, fa_mesh_vs_params[11].x) * 0.5;\n        vec4 _173 = p;\n        float _176 = p.w;\n        float _187 = p.w;\n        vec2 _188 = (floor(((_173.xy / vec2(_176)) * _172) + vec2(0.5)) / _172) * _187;\n        p.x = _188.x;\n        p.y = _188.y;\n    }\n    return p;\n}\n\nvec2 fa_retro_uv_out(vec2 uv, vec4 p)\n{\n    vec2 _200;\n    if (fa_mesh_vs_params[11].z > 0.5)\n    {\n        _200 = uv * p.w;\n    }\n    else\n    {\n        _200 = uv;\n    }\n    return _200;\n}\n\nmat4 fa_rows_to_mat4(vec4 r0, vec4 r1, vec4 r2)\n{\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec4 fa_prev_pal_texel(int t)\n{\n    return texelFetch(fa_prev_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nmat4 fa_prev_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _651 = int(fa_skin[1].x);\n    if (_651 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _668 = uintBitsToFloat(weights[i]);\n            int _680 = base + ((int(joints[i]) + ((_668 < 0.0) ? 256 : 0)) * 3);\n            float _683 = abs(_668);\n            int param = _680;\n            r0 += (fa_prev_pal_texel(param) * _683);\n            int param_1 = _680 + 1;\n            r1 += (fa_prev_pal_texel(param_1) * _683);\n            int param_2 = _680 + 2;\n            r2 += (fa_prev_pal_texel(param_2) * _683);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _651)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _734 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_734 == 0.0)\n            {\n                break;\n            }\n            int _745 = base + (param_6 * 3);\n            total += _734;\n            int param_7 = _745;\n            r0 += (fa_prev_pal_texel(param_7) * _734);\n            int param_8 = _745 + 1;\n            r1 += (fa_prev_pal_texel(param_8) * _734);\n            int param_9 = _745 + 2;\n            r2 += (fa_prev_pal_texel(param_9) * _734);\n        }\n        if ((_651 < 8) && (total > 0.0))\n        {\n            vec4 _783 = vec4(total);\n            r0 /= _783;\n            r1 /= _783;\n            r2 /= _783;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_morph_offset(int h)\n{\n    if (h < 0)\n    {\n        return vec3(0.0);\n    }\n    int param = h;\n    vec4 _1110 = fa_pal_texel(param);\n    int _1115 = min(int(_1110.x), 64);\n    int _1119 = int(_1110.y);\n    int _1124 = max(int(_1110.z), 1);\n    int _1128 = int(_1110.w);\n    int _1136 = (1 + (_1128 & 1)) + ((_1128 >> 1) & 1);\n    if (gl_VertexID >= _1119)\n    {\n        return vec3(0.0);\n    }\n    vec3 dp = vec3(0.0);\n    vec2 _1167;\n    for (int i = 0; i < _1115; i++)\n    {\n        int param_1 = (h + 1) + (i >> 1);\n        vec4 _1162 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _1167 = _1162.xy;\n        }\n        else\n        {\n            _1167 = _1162.zw;\n        }\n        int param_2 = ((int(_1167.x) * _1119) + gl_VertexID) * _1136;\n        int param_3 = _1124;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _1167.y);\n    }\n    return dp;\n}\n\nmat4 fa_morph_prev_shift()\n{\n    int _1203 = int(fa_skin[0].z);\n    int hp = _1203;\n    int _1206;\n    if (_1203 == (-2))\n    {\n        _1206 = fa_anim_prev;\n    }\n    else\n    {\n        int param = hp;\n        _1206 = fa_morph_at(param);\n    }\n    hp = _1206;\n    if (_1206 < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    int param_1 = hp;\n    int param_2 = fa_morph_header();\n    return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(fa_morph_offset(param_1) - fa_morph_offset(param_2), 1.0));\n}\n\nmat4 fa_prev_model()\n{\n    vec4 param = fa_prev_r0;\n    vec4 param_1 = fa_prev_r1;\n    vec4 param_2 = fa_prev_r2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = int(fa_inst_m1.w);\n    mat4 _1517 = fa_prev_skin_matrix(param_3, param_4, param_5);\n    return (fa_rows_to_mat4(param, param_1, param_2) * _1517) * fa_morph_prev_shift();\n}\n\nvoid fa_prepass_vertex(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color, bool has_prev)\n{\n    bool _1317;\n    if (has_prev)\n    {\n        _1317 = fa_vel_params[8].x > 0.5;\n    }\n    else\n    {\n        _1317 = has_prev;\n    }\n    fa_vtime = fa_time_now();\n    mat4 param = model;\n    vec3 param_1 = position;\n    vec3 param_2 = normal;\n    vec4 param_3 = tangent;\n    vec2 param_4 = texcoord0;\n    vec4 param_5 = color;\n    VertexData _1332 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vec2 _1639 = _1332.uv;\n    VertexData param_6 = _1332;\n    vertex(param_6);\n    _1639 = param_6.uv;\n    mat4 _1340 = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]);\n    vec4 _1347 = vec4(param_6.world_pos, 1.0);\n    fa_world_pos = param_6.world_pos;\n    fa_world_normal = param_6.world_normal;\n    fa_world_tangent = param_6.world_tangent;\n    fa_vertex_color = param_6.color;\n    vec4 _1366 = mat4(fa_mesh_vs_params[0], fa_mesh_vs_params[1], fa_mesh_vs_params[2], fa_mesh_vs_params[3]) * _1347;\n    vec4 clip = _1366;\n    vec4 param_7 = _1366;\n    vec4 _1372 = fa_retro_snap(param_7);\n    clip = _1372;\n    vec2 param_8 = _1639;\n    vec4 param_9 = _1372;\n    fa_uv = fa_retro_uv_out(param_8, param_9);\n    fa_pre_depth = -(_1340 * _1347).z;\n    fa_pre_r0 = vec3(_1340[0].x, _1340[1].x, _1340[2].x);\n    fa_pre_r1 = vec3(_1340[0].y, _1340[1].y, _1340[2].y);\n    fa_pre_r2 = vec3(_1340[0].z, _1340[1].z, _1340[2].z);\n    gl_Position = clip;\n    fa_vel_cur = vec3(0.0, 0.0, 1.0);\n    fa_vel_prev = vec3(0.0);\n    if (_1317)\n    {\n        fa_vtime.x = fa_vel_params[8].y;\n        mat4 param_10 = fa_prev_model();\n        vec3 param_11 = position;\n        vec3 param_12 = normal;\n        vec4 param_13 = tangent;\n        vec2 param_14 = texcoord0;\n        vec4 param_15 = color;\n        VertexData param_16 = fa_vertex_data(param_10, param_11, param_12, param_13, param_14, param_15);\n        vertex(param_16);\n        fa_vel_cur = vec3((mat4(fa_vel_params[0], fa_vel_params[1], fa_vel_params[2], fa_vel_params[3]) * _1347).xyw);\n        fa_vel_prev = vec3((mat4(fa_vel_params[4], fa_vel_params[5], fa_vel_params[6], fa_vel_params[7]) * vec4(param_16.world_pos, 1.0)).xyw);\n    }\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_vtime = vec4(0.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _1526 = int(fa_inst_m0.w);\n    fa_anim_header = _1526;\n    fa_inst_begin();\n    vec3 p = fa_position;\n    vec3 n = fa_normal;\n    vec4 t = fa_tangent;\n    vec3 param = fa_position;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    n = param_1;\n    t = param_2;\n    uvec4 param_3 = fa_joints;\n    uvec4 param_4 = fa_weights;\n    int param_5 = _1526;\n    mat4 _1602 = fa_skin_matrix(param_3, param_4, param_5);\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _1602;\n    vec3 param_7 = p;\n    vec3 param_8 = n;\n    vec4 param_9 = t;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    bool param_12 = int(fa_inst_m1.w) >= 0;\n    fa_prepass_vertex(param_6, param_7, param_8, param_9, param_10, param_11, param_12);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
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
            "inst_name": "_145",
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
            "inst_name": "_421",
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
            "inst_name": "_1313",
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
            "inst_name": "_667",
            "glsl_uniforms": [
              {
                "type": "vec4",
                "array_count": 75,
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
          }
        ]
      },
      "fsFrom": "prepass"
    },
    "shadow": {
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _56 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_56 >> 16) & 255), float((_56 >> 8) & 255), float(_56 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _115 = cross(model[1].xyz, model[2].xyz);\n    float _120 = (dot(model[0].xyz, _115) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_115 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _120, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _120), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_inst_begin();\n    mat4 param = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_1 = fa_position;\n    vec3 param_2 = fa_normal;\n    vec4 param_3 = fa_tangent;\n    vec2 param_4 = fa_texcoord0;\n    vec4 param_5 = fa_color;\n    VertexData param_6 = fa_vertex_data(param, param_1, param_2, param_3, param_4, param_5);\n    vertex(param_6);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_6.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_175",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 9) in vec2 fa_attr_uv1;\nlayout(location = 10) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 5) in vec3 fa_normal;\nlayout(location = 7) in vec4 fa_tangent;\nlayout(location = 6) in vec2 fa_texcoord0;\nlayout(location = 8) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _90 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_90 >> 16) & 255), float((_90 >> 8) & 255), float(_90 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _280;\n    if (h <= (-3))\n    {\n        _280 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _280 = h;\n    }\n    return _280;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _304 = fa_morph_header();\n    if (_304 < 0)\n    {\n        return;\n    }\n    int param = _304;\n    vec4 _313 = fa_pal_texel(param);\n    int _319 = min(int(_313.x), 64);\n    int _323 = int(_313.y);\n    int _328 = max(int(_313.z), 1);\n    int _332 = int(_313.w);\n    int _335 = _332 & 1;\n    int _336 = 1 + _335;\n    int _340 = _336 + ((_332 >> 1) & 1);\n    if (gl_VertexID >= _323)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _380;\n    for (int i = 0; i < _319; i++)\n    {\n        int param_1 = (_304 + 1) + (i >> 1);\n        vec4 _375 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _380 = _375.xy;\n        }\n        else\n        {\n            _380 = _375.zw;\n        }\n        int _398 = ((int(_380.x) * _323) + gl_VertexID) * _340;\n        int param_2 = _398;\n        int param_3 = _328;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _380.y);\n        if (shading)\n        {\n            if (_335 != 0)\n            {\n                int param_4 = _398 + 1;\n                int param_5 = _328;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _380.y);\n            }\n            if ((_332 & 2) != 0)\n            {\n                int param_6 = _398 + _336;\n                int param_7 = _328;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _380.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _457 = tangent;\n    vec3 _459 = _457.xyz + dt;\n    tangent.x = _459.x;\n    tangent.y = _459.y;\n    tangent.z = _459.z;\n    bool _473;\n    if (shading)\n    {\n        _473 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _473 = shading;\n    }\n    if (_473)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_332 & 2) != 0)\n        {\n            vec4 _489 = tangent;\n            vec4 _491 = tangent;\n            vec4 _496 = tangent;\n            vec3 _498 = _496.xyz * inversesqrt(max(dot(_489.xyz, _491.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _498.x;\n            tangent.y = _498.y;\n            tangent.z = _498.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _149 = cross(model[1].xyz, model[2].xyz);\n    float _154 = (dot(model[0].xyz, _149) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_149 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _154, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _154), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    fa_anim_header = int(fa_inst_m0.w);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param = p;\n    vec3 param_1 = fa_normal;\n    vec4 param_2 = fa_tangent;\n    fa_morph(param, param_1, param_2);\n    p = param;\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0));\n    vec3 param_4 = param;\n    vec3 param_5 = param_1;\n    vec4 param_6 = param_2;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 10,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_209",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _246 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _246) & 65535u);\n    return float((weights[i >> 1] >> _246) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _294 = int(fa_skin[1].x);\n    if (_294 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _311 = uintBitsToFloat(weights[i]);\n            int _324 = base + ((int(joints[i]) + ((_311 < 0.0) ? 256 : 0)) * 3);\n            float _327 = abs(_311);\n            int param = _324;\n            r0 += (fa_pal_texel(param) * _327);\n            int param_1 = _324 + 1;\n            r1 += (fa_pal_texel(param_1) * _327);\n            int param_2 = _324 + 2;\n            r2 += (fa_pal_texel(param_2) * _327);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _294)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _378 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_378 == 0.0)\n            {\n                break;\n            }\n            int _389 = base + (param_6 * 3);\n            total += _378;\n            int param_7 = _389;\n            r0 += (fa_pal_texel(param_7) * _378);\n            int param_8 = _389 + 1;\n            r1 += (fa_pal_texel(param_8) * _378);\n            int param_9 = _389 + 2;\n            r2 += (fa_pal_texel(param_9) * _378);\n        }\n        if ((_294 < 8) && (total > 0.0))\n        {\n            vec4 _427 = vec4(total);\n            r0 /= _427;\n            r1 /= _427;\n            r2 /= _427;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _76 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_76 >> 16) & 255), float((_76 >> 8) & 255), float(_76 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _135 = cross(model[1].xyz, model[2].xyz);\n    float _140 = (dot(model[0].xyz, _135) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_135 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _140, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _140), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = int(fa_inst_m0.w);\n    mat4 _560 = fa_skin_matrix(param, param_1, param_2);\n    fa_inst_begin();\n    mat4 param_3 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _560;\n    vec3 param_4 = fa_position;\n    vec3 param_5 = fa_normal;\n    vec4 param_6 = fa_tangent;\n    vec2 param_7 = fa_texcoord0;\n    vec4 param_8 = fa_color;\n    VertexData param_9 = fa_vertex_data(param_3, param_4, param_5, param_6, param_7, param_8);\n    vertex(param_9);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_9.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_194",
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
            "inst_name": "_280",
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
      "vs": "#version 430\n\nstruct VertexData\n{\n    vec3 world_pos;\n    vec3 world_normal;\n    vec4 world_tangent;\n    vec2 uv;\n    vec4 color;\n    vec3 object_pos;\n};\n\nuniform vec4 fa_mesh_vs_params[21];\nuniform vec4 fa_skin[2];\nlayout(binding = 0) uniform sampler2D fa_pal_tex_fa_pal_smp;\nlayout(binding = 1) uniform sampler2D fa_morph_tex_fa_pal_smp;\n\nlayout(location = 3) in vec4 fa_inst_m2;\nlayout(location = 11) in vec2 fa_attr_uv1;\nlayout(location = 12) in vec4 fa_attr_color1;\nlayout(location = 1) in vec4 fa_inst_m0;\nlayout(location = 2) in vec4 fa_inst_m1;\nlayout(location = 4) in vec4 fa_inst_m3;\nlayout(location = 5) in uvec4 fa_joints;\nlayout(location = 6) in uvec4 fa_weights;\nlayout(location = 0) in vec3 fa_position;\nlayout(location = 7) in vec3 fa_normal;\nlayout(location = 9) in vec4 fa_tangent;\nlayout(location = 8) in vec2 fa_texcoord0;\nlayout(location = 10) in vec4 fa_color;\nvec3 fa_inst_tint;\nint fa_anim_header;\nint fa_anim_prev;\nvec4 vertex_color1;\nvec2 vertex_uv1;\n\nvec4 fa_pal_texel(int t)\n{\n    return texelFetch(fa_pal_tex_fa_pal_smp, ivec2(t & 1023, t >> 10), 0);\n}\n\nfloat fa_skin_wide(uvec4 joints, uvec4 weights, int i, out int joint)\n{\n    uint _276 = uint(i & 1) * 16u;\n    joint = int((joints[i >> 1] >> _276) & 65535u);\n    return float((weights[i >> 1] >> _276) & 65535u) * 1.525902189314365386962890625e-05;\n}\n\nmat4 fa_skin_matrix(uvec4 joints, uvec4 weights, inout int base)\n{\n    if (base < 0)\n    {\n        return mat4(vec4(1.0, 0.0, 0.0, 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));\n    }\n    base += int(fa_skin[0].x);\n    vec4 r0 = vec4(0.0);\n    vec4 r1 = vec4(0.0);\n    vec4 r2 = vec4(0.0);\n    int _324 = int(fa_skin[1].x);\n    if (_324 == 0)\n    {\n        for (int i = 0; i < 4; i++)\n        {\n            float _341 = uintBitsToFloat(weights[i]);\n            int _354 = base + ((int(joints[i]) + ((_341 < 0.0) ? 256 : 0)) * 3);\n            float _357 = abs(_341);\n            int param = _354;\n            r0 += (fa_pal_texel(param) * _357);\n            int param_1 = _354 + 1;\n            r1 += (fa_pal_texel(param_1) * _357);\n            int param_2 = _354 + 2;\n            r2 += (fa_pal_texel(param_2) * _357);\n        }\n    }\n    else\n    {\n        float total = 0.0;\n        int param_6;\n        for (int i_1 = 0; i_1 < 8; i_1++)\n        {\n            if (i_1 >= _324)\n            {\n                break;\n            }\n            uvec4 param_3 = joints;\n            uvec4 param_4 = weights;\n            int param_5 = i_1;\n            float _408 = fa_skin_wide(param_3, param_4, param_5, param_6);\n            if (_408 == 0.0)\n            {\n                break;\n            }\n            int _419 = base + (param_6 * 3);\n            total += _408;\n            int param_7 = _419;\n            r0 += (fa_pal_texel(param_7) * _408);\n            int param_8 = _419 + 1;\n            r1 += (fa_pal_texel(param_8) * _408);\n            int param_9 = _419 + 2;\n            r2 += (fa_pal_texel(param_9) * _408);\n        }\n        if ((_324 < 8) && (total > 0.0))\n        {\n            vec4 _457 = vec4(total);\n            r0 /= _457;\n            r1 /= _457;\n            r2 /= _457;\n        }\n    }\n    return mat4(vec4(r0.x, r1.x, r2.x, 0.0), vec4(r0.y, r1.y, r2.y, 0.0), vec4(r0.z, r1.z, r2.z, 0.0), vec4(r0.w, r1.w, r2.w, 1.0));\n}\n\nvec3 fa_decode_tint(float enc)\n{\n    if (enc < 0.5)\n    {\n        return vec3(1.0);\n    }\n    int _106 = 16777215 - clamp(int(enc), 0, 16777215);\n    return vec3(float((_106 >> 16) & 255), float((_106 >> 8) & 255), float(_106 & 255)) * vec3(0.0039215688593685626983642578125);\n}\n\nvoid fa_inst_begin()\n{\n    float param = fa_inst_m2.w;\n    fa_inst_tint = fa_decode_tint(param);\n    vertex_uv1 = fa_attr_uv1;\n    vertex_color1 = fa_attr_color1;\n}\n\nint fa_morph_at(int h)\n{\n    if (h == (-2))\n    {\n        return fa_anim_header;\n    }\n    int _543;\n    if (h <= (-3))\n    {\n        _543 = fa_anim_header + ((-3) - h);\n    }\n    else\n    {\n        _543 = h;\n    }\n    return _543;\n}\n\nint fa_morph_header()\n{\n    int param = int(fa_skin[0].y);\n    return fa_morph_at(param);\n}\n\nvec4 fa_morph_texel(int t, int width)\n{\n    return texelFetch(fa_morph_tex_fa_pal_smp, ivec2(t % width, t / width), 0);\n}\n\nvoid fa_morph_blend(inout vec3 position, inout vec3 normal, inout vec4 tangent, bool shading)\n{\n    int _563 = fa_morph_header();\n    if (_563 < 0)\n    {\n        return;\n    }\n    int param = _563;\n    vec4 _572 = fa_pal_texel(param);\n    int _578 = min(int(_572.x), 64);\n    int _582 = int(_572.y);\n    int _587 = max(int(_572.z), 1);\n    int _591 = int(_572.w);\n    int _594 = _591 & 1;\n    int _595 = 1 + _594;\n    int _599 = _595 + ((_591 >> 1) & 1);\n    if (gl_VertexID >= _582)\n    {\n        return;\n    }\n    vec3 dp = vec3(0.0);\n    vec3 dn = vec3(0.0);\n    vec3 dt = vec3(0.0);\n    vec2 _639;\n    for (int i = 0; i < _578; i++)\n    {\n        int param_1 = (_563 + 1) + (i >> 1);\n        vec4 _634 = fa_pal_texel(param_1);\n        if ((i & 1) == 0)\n        {\n            _639 = _634.xy;\n        }\n        else\n        {\n            _639 = _634.zw;\n        }\n        int _657 = ((int(_639.x) * _582) + gl_VertexID) * _599;\n        int param_2 = _657;\n        int param_3 = _587;\n        dp += (fa_morph_texel(param_2, param_3).xyz * _639.y);\n        if (shading)\n        {\n            if (_594 != 0)\n            {\n                int param_4 = _657 + 1;\n                int param_5 = _587;\n                dn += (fa_morph_texel(param_4, param_5).xyz * _639.y);\n            }\n            if ((_591 & 2) != 0)\n            {\n                int param_6 = _657 + _595;\n                int param_7 = _587;\n                dt += (fa_morph_texel(param_6, param_7).xyz * _639.y);\n            }\n        }\n    }\n    position += dp;\n    normal += dn;\n    vec4 _716 = tangent;\n    vec3 _718 = _716.xyz + dt;\n    tangent.x = _718.x;\n    tangent.y = _718.y;\n    tangent.z = _718.z;\n    bool _732;\n    if (shading)\n    {\n        _732 = int(fa_skin[0].y) == (-2);\n    }\n    else\n    {\n        _732 = shading;\n    }\n    if (_732)\n    {\n        normal *= inversesqrt(max(dot(normal, normal), 9.9999996826552253889678874634872e-21));\n        if ((_591 & 2) != 0)\n        {\n            vec4 _748 = tangent;\n            vec4 _750 = tangent;\n            vec4 _755 = tangent;\n            vec3 _757 = _755.xyz * inversesqrt(max(dot(_748.xyz, _750.xyz), 9.9999996826552253889678874634872e-21));\n            tangent.x = _757.x;\n            tangent.y = _757.y;\n            tangent.z = _757.z;\n        }\n    }\n}\n\nvoid fa_morph(inout vec3 position, inout vec3 normal, inout vec4 tangent)\n{\n    vec3 param = position;\n    vec3 param_1 = normal;\n    vec4 param_2 = tangent;\n    bool param_3 = true;\n    fa_morph_blend(param, param_1, param_2, param_3);\n    position = param;\n    normal = param_1;\n    tangent = param_2;\n}\n\nVertexData fa_vertex_data(mat4 model, vec3 position, vec3 normal, vec4 tangent, vec2 texcoord0, vec4 color)\n{\n    vec3 _165 = cross(model[1].xyz, model[2].xyz);\n    float _170 = (dot(model[0].xyz, _165) < 0.0) ? (-1.0) : 1.0;\n    return VertexData((model * vec4(position, 1.0)).xyz, (((_165 * normal.x) + (cross(model[2].xyz, model[0].xyz) * normal.y)) + (cross(model[0].xyz, model[1].xyz) * normal.z)) * _170, vec4(((model[0].xyz * tangent.x) + (model[1].xyz * tangent.y)) + (model[2].xyz * tangent.z), tangent.w * _170), texcoord0 * fa_mesh_vs_params[8].xy, vec4(color.xyz * fa_inst_tint, color.w), position);\n}\n\nvoid vertex(inout VertexData v)\n{\n    v.color = vertex_color1;\n    v.uv = vertex_uv1;\n}\n\nvoid main()\n{\n    fa_inst_tint = vec3(1.0);\n    fa_anim_header = -1;\n    fa_anim_prev = -1;\n    int _791 = int(fa_inst_m0.w);\n    fa_anim_header = _791;\n    uvec4 param = fa_joints;\n    uvec4 param_1 = fa_weights;\n    int param_2 = _791;\n    mat4 _851 = fa_skin_matrix(param, param_1, param_2);\n    vec3 p = fa_position;\n    fa_inst_begin();\n    vec3 param_3 = p;\n    vec3 param_4 = fa_normal;\n    vec4 param_5 = fa_tangent;\n    fa_morph(param_3, param_4, param_5);\n    p = param_3;\n    mat4 param_6 = mat4(vec4(fa_inst_m0.xyz, 0.0), vec4(fa_inst_m1.xyz, 0.0), vec4(fa_inst_m2.xyz, 0.0), vec4(fa_inst_m3.xyz, 1.0)) * _851;\n    vec3 param_7 = param_3;\n    vec3 param_8 = param_4;\n    vec4 param_9 = param_5;\n    vec2 param_10 = fa_texcoord0;\n    vec4 param_11 = fa_color;\n    VertexData param_12 = fa_vertex_data(param_6, param_7, param_8, param_9, param_10, param_11);\n    vertex(param_12);\n    gl_Position = mat4(fa_mesh_vs_params[4], fa_mesh_vs_params[5], fa_mesh_vs_params[6], fa_mesh_vs_params[7]) * vec4(param_12.world_pos, 1.0);\n}\n\n",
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
            "type": "vec2",
            "base_type": "Float",
            "glsl_name": "fa_attr_uv1"
          },
          {
            "slot": 12,
            "type": "vec4",
            "base_type": "Float",
            "glsl_name": "fa_attr_color1"
          }
        ],
        "uniform_blocks": [
          {
            "slot": 0,
            "stage": "vertex",
            "size": 336,
            "struct_name": "fa_mesh_vs_params",
            "inst_name": "_224",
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
            "inst_name": "_310",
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
